# Courier Integration Plan: Steadfast + Pathao

> Target repo: `offline-ultimatepos` (Laravel 9, UltimatePOS). Audience: GitHub Copilot / Claude Code.
> **Before coding:** read existing patterns in `app/Utils/`, `SellController`, `BusinessController` (settings), and `resources/views/business/settings.blade.php`. Follow them. Verify every external API detail below against the official docs; endpoints and field names here are from memory and may be stale.

---

## 1. Goals

1. Send a sale (invoice) to Steadfast or Pathao as a courier consignment from the POS admin.
2. Store courier credentials in the admin panel settings (not `.env`), encrypted at rest.
3. Track delivery status (webhook + polling fallback) and show it on the sell list/detail.
4. Design so a third courier (RedX, Paperfly, etc.) is a single new class.

**Non-goals (v1):** COD payment reconciliation, return/exchange flows, label printing, courier rate comparison UI.

## 2. Assumptions (change if wrong, see Open Questions)

- Credentials are **per business** (`business_id`), matching UltimatePOS tenancy. In a single-tenant deployment this is simply one row.
- Currency BDT, Bangladeshi phone numbers.
- Queue driver available (`database` is fine). Scheduler (`schedule:run`) is running.
- Existing `transactions.shipping_status`, `shipping_address`, `shipping_charges` fields are reused (verify they exist in this fork's migrations).

## 3. Architecture

Strategy/adapter pattern. Controllers stay thin; all courier logic lives in `app/Utils/Courier/`.

```
app/
├── Utils/Courier/
│   ├── CourierProviderInterface.php
│   ├── CourierManager.php            # resolves provider by key + business
│   ├── Providers/
│   │   ├── SteadfastProvider.php
│   │   └── PathaoProvider.php
│   ├── DTO/
│   │   ├── ShipmentRequest.php       # normalized input
│   │   ├── ShipmentResult.php        # consignment_id, tracking_code, raw
│   │   └── ShipmentStatus.php        # normalized enum + raw status
│   ├── Exceptions/CourierException.php
│   └── CourierUtil.php               # builds ShipmentRequest from Transaction, phone normalize, COD calc
├── Models/
│   ├── CourierSetting.php
│   ├── CourierShipment.php
│   └── CourierShipmentEvent.php
├── Http/Controllers/
│   ├── CourierSettingController.php  # save/test credentials
│   ├── CourierShipmentController.php # send, bulk send, refresh status, location lookups (Pathao)
│   └── CourierWebhookController.php  # public endpoints
├── Jobs/
│   ├── SendCourierShipment.php
│   └── SyncCourierStatus.php
├── Console/Commands/SyncCourierStatuses.php
└── Policies or permission checks via spatie
```

### Provider interface

```php
interface CourierProviderInterface
{
    public function key(): string;                                   // 'steadfast' | 'pathao'
    public function testConnection(): bool;                          // validate credentials
    public function createShipment(ShipmentRequest $req): ShipmentResult;
    public function getStatus(CourierShipment $shipment): ShipmentStatus;
    public function mapStatus(string $rawStatus): string;            // -> normalized status
    public function parseWebhook(Request $request): ?ShipmentStatus; // null if invalid
    public function requiresLocation(): bool;                        // Pathao: true
}
```

`CourierManager::for(string $provider, int $businessId)` loads the `CourierSetting`, decrypts, returns a configured provider. Providers use Laravel `Http` client (timeout 15s, retry 2 on 5xx/connection errors only, never retry order creation blindly, see Idempotency).

### Normalized status enum

`pending` → `in_review` → `picked_up` → `in_transit` → `delivered` | `partial_delivered` | `cancelled` | `returned` | `hold` | `unknown`. Each provider maps raw statuses into this; always store the raw status too.

## 4. Database

All tables include `business_id` and follow the repo's migration style.

**`courier_settings`**
| col | notes |
|---|---|
| id, business_id | unique (business_id, provider) |
| provider | `steadfast` / `pathao` |
| is_active | bool |
| credentials | `text`, encrypted JSON (Eloquent `encrypted:array` cast) |
| config | JSON, non-secret (sandbox bool, default Pathao store_id, delivery_type, item_type, default weight, webhook secret) |
| token_data | encrypted JSON, Pathao access/refresh token + expiry |
| last_tested_at, timestamps | |

Credentials shape:
- Steadfast: `api_key`, `secret_key`
- Pathao: `client_id`, `client_secret`, `username` (email), `password`

**`courier_shipments`**
| col | notes |
|---|---|
| id, business_id, transaction_id (FK) | |
| provider | |
| merchant_order_id | use invoice_no; also the idempotency key |
| consignment_id, tracking_code | from courier |
| status | normalized; raw_status stored too |
| cod_amount, delivery_charge | decimal |
| recipient_name, recipient_phone, recipient_address | snapshot at send time |
| location | JSON (Pathao city/zone/area ids) |
| request_payload, response_payload | JSON, **secrets never included** |
| error_message | last failure |
| created_by, timestamps | |

Unique: (`transaction_id`, `provider`) where status not in (`cancelled`, `returned`, failed), so a sale can't be double-sent. Enforce in code and with a DB-level guard.

**`courier_shipment_events`**: shipment_id, status, raw_status, payload JSON, source (`webhook`/`poll`/`manual`), created_at. Append-only history.

Permissions (seeded, spatie): `courier.settings`, `courier.send`, `courier.view`.

## 5. Admin settings UI

- New **"Courier"** tab in the existing business settings page (or Superadmin/system settings if global; see Open Questions).
- One card per provider: enable toggle, credential fields, sandbox toggle, defaults, **"Test connection"** button (AJAX → `testConnection()`).
- Secret fields: render masked placeholder; only overwrite stored value when the field is non-empty. Never echo secrets back into HTML.
- Pathao: after successful test, fetch and let admin pick default **store** (from Pathao stores API), delivery type, item type.
- Show the webhook URL(s) to copy: `/webhooks/courier/steadfast/{business_token}` and `/webhooks/courier/pathao/{business_token}`.
- Gate by `courier.settings` permission.

## 6. Send-to-courier flow

**UI entry points**
- Sell list action dropdown + sell detail page: "Send to courier" (hidden if no active provider or already sent).
- Modal: provider select, recipient name/phone/address (prefilled from contact/shipping fields, editable), COD amount (prefilled), note, plus for Pathao: cascading City → Zone → Area selects, delivery type, weight.
- Bulk send from sell list (checkbox selection). Pathao bulk requires location per order, so v1 bulk supports Steadfast only unless locations are already saved on the contact.
- Sell list: "Courier" column showing provider, tracking code, status badge. Sell detail: shipment history timeline.

**Backend**
1. Validate; confirm sale is final (not draft/quotation), belongs to business, user has `courier.send`.
2. `CourierUtil::buildRequest()`: normalize phone (`+8801XXXXXXXXX` / `8801...` → `01XXXXXXXXX`, validate 11 digits), `cod = max(0, final_total - total_paid)`.
3. Create `courier_shipments` row (`status=pending`) **first**, then dispatch `SendCourierShipment` job (or run sync for single send with a clear error response). On success store consignment/tracking, set `transactions.shipping_status = 'shipped'`.
4. On failure keep row with `error_message` so user can edit and retry.

**Idempotency:** `merchant_order_id = invoice_no`. Before calling the courier, if the shipment row already has a `consignment_id`, do nothing. Do not auto-retry create-order after an ambiguous timeout; mark `unknown` and let the user press "Check status/Retry" (which first queries the courier by invoice/merchant order id where supported).

## 7. Provider notes (VERIFY against official docs)

### Steadfast
- Base URL (verify): `https://portal.packzy.com/api/v1`
- Auth headers: `Api-Key`, `Secret-Key`, `Content-Type: application/json`
- Create order: `POST /create_order` with `invoice`, `recipient_name`, `recipient_phone`, `recipient_address`, `cod_amount`, `note`. Response includes `consignment_id` and `tracking_code`.
- Status: `GET /status_by_cid/{id}`, `/status_by_invoice/{invoice}`, `/status_by_trackingcode/{code}`.
- Balance (use for `testConnection`): `GET /get_balance`.
- No location lookup needed (free-text address). Webhooks configured from Steadfast panel; verify auth mechanism (bearer token in header) and validate it.

### Pathao (Merchant API)
- Base URL: production vs sandbox differ; make base URL a config value (verify both).
- Auth: OAuth password grant. `POST /aladdin/api/v1/issue-token` with `client_id`, `client_secret`, `username`, `password`, `grant_type=password`; refresh with `grant_type=refresh_token`. Cache token in `token_data`, refresh before expiry, re-issue on 401 once.
- Location: `GET /aladdin/api/v1/city-list`, `/cities/{id}/zone-list`, `/zones/{id}/area-list`. Cache responses (Cache::remember, 24h) per business.
- Stores: `GET /aladdin/api/v1/stores`.
- Create order: `POST /aladdin/api/v1/orders` with `store_id`, `merchant_order_id`, `recipient_name`, `recipient_phone`, `recipient_address`, `recipient_city`, `recipient_zone`, `recipient_area`, `delivery_type` (48 normal / 12 on-demand), `item_type` (1 document / 2 parcel), `item_quantity`, `item_weight`, `amount_to_collect`, `special_instruction`, `item_description`.
- Optional price estimate: `POST /aladdin/api/v1/merchant/price-plan`.
- Status: `GET /aladdin/api/v1/orders/{consignment_id}/info`. Webhooks available; verify signature/secret header scheme and the integration handshake requirements.

## 8. Status sync

- **Webhook** (primary): public routes, excluded from CSRF and `auth`, resolved via a per-business random `webhook_token` in `config`. Provider `parseWebhook()` verifies the courier's secret/header; reject with 401 otherwise. Respond 200 fast; do the update in a queued job. Be idempotent (ignore same status repeats).
- **Polling** (fallback): `courier:sync-statuses` scheduled every 15 minutes; picks non-final shipments (not delivered/cancelled/returned) younger than 30 days, chunked, with per-provider rate-limit sleep.
- On each change: update shipment, append event, map to `transactions.shipping_status` (delivered → `delivered`, cancelled/returned → `cancelled`), fire `CourierStatusChanged` event (hook for notifications later).

## 9. Security

- Credentials encrypted with `encrypted` casts (APP_KEY). Never log, never include in payload snapshots, never return in API/HTML.
- Permission checks on every endpoint; always scope queries by `business_id`.
- Webhook token + courier secret verification; rate-limit webhook routes.
- Validate and sanitize recipient fields; length limits per courier.
- HTTPS only for outbound calls; timeouts set.

## 10. Offline fork considerations

- Sending needs internet. If offline, queue (`SendCourierShipment` with backoff) and show status "queued" instead of failing.
- Webhooks need a public URL; offline/local installs should rely on polling. Make webhook optional.
- Sync-related field names (`merchant_order_id`, `consignment_id`) must be stable so replays don't create duplicates.

## 11. Implementation order

1. Migrations + models + permissions seeder.
2. DTOs, interface, `CourierManager`, `CourierException`.
3. `SteadfastProvider` + `CourierSettingController` + settings tab (credentials, test connection).
4. Send flow (modal, controller, job), sell list column, detail timeline.
5. Status sync: webhook controller, polling command, scheduler entry.
6. `PathaoProvider` (token handling, location endpoints, cascading selects, store/defaults).
7. Bulk send (Steadfast), polish, i18n strings in `resources/lang/en/`.
8. Tests + docs.

## 12. Testing

- Unit: phone normalization, COD calculation, status mapping tables, credential encryption round-trip.
- Provider tests with `Http::fake()` for success, validation error, 401/token refresh, timeout.
- Feature: settings save masks secrets; permission denial; duplicate send blocked; webhook with bad secret rejected; webhook updates status and `shipping_status`.
- No tests hit real courier APIs. Add an optional manual sandbox checklist.

## 13. Acceptance criteria

- [ ] Admin can save/test Steadfast and Pathao credentials; secrets never visible after save.
- [ ] A final sale can be sent to either courier; consignment/tracking saved and shown.
- [ ] Same sale cannot be sent twice to the same courier.
- [ ] Status updates arrive by webhook and by polling; history timeline visible.
- [ ] Failures show readable errors and are retryable.
- [ ] Everything scoped per business; permissions enforced.
- [ ] Adding a new courier requires only a new provider class + settings fields.

## 14. Open questions (answer before or during implementation)

1. Per-business credentials or one global set (Superadmin/system level)?
2. Is this fork single-tenant (Superadmin module removed)?
3. Where do customer addresses and Pathao city/zone/area live today? Should they be saved on the contact?
4. Should COD collection auto-create a payment (`transaction_payments`) on delivery, or stay manual (v1: manual)?
5. Is a public URL available for webhooks, or polling only?
6. Do you need return/cancel handling or label printing in v1?

---

## Instructions for the coding agent

- Work phase by phase (section 11); commit per phase.
- Match existing code style, Blade/jQuery patterns, and migration naming. Do not introduce new frontend frameworks.
- Keep controllers thin; put logic in `app/Utils/Courier/`.
- Ask before changing existing `transactions` schema or core sell flow beyond what is listed.
- If an API detail here conflicts with official docs, trust the docs and note the difference in the PR.
