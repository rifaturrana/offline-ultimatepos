# Offline POS Architecture

## Goal

Provide a reliable, event-driven offline POS MVP with no 30-second API polling.

## Connectivity

- Browser `offline` event switches the POS to local mode.
- Browser `online` event triggers one snapshot/sync pass.
- In-app notices report loss and restoration of connectivity.
- POS status bar provides manual `Sync now` and sync-details controls.
- Service Worker Background Sync retries queued POSTs where supported.
- Periodic Sync retries pending POS transactions every 15 minutes where supported, with a client-side interval fallback.
- Client exponential retry is a fallback: 30s, 2m, 5m, 15m, 1h, capped at five attempts.
- No heartbeat polling under normal operation.

## Server Snapshot

`GET /offline-sync/snapshot` returns one coherent payload:

- business settings and POS settings
- location
- products and variation stock
- customers
- tax rates
- payment types
- selling price groups
- invoice layouts/schemes
- server timestamp

The snapshot is fetched once on POS load and again after reconnect. The response is stored in IndexedDB with its server timestamp.

## Offline State

IndexedDB stores:

- `offline_transactions`: immutable queued sale payloads
- `offline_drafts`: resumable POS drafts
- `offline_cart`: current cart snapshot
- `products`, `customers`, `business_settings`, `tax_rates`, `payment_types`, `selling_price_groups`, `receipts`, `product_rows`
- `sync_metadata`: snapshot and sync timestamps

## Sale Flow

1. Cashier adds/searches products using the existing POS DOM and cached product rows.
2. Cart changes are snapshotted to IndexedDB with a mutation debounce.
3. Pay is intercepted only when offline.
4. The form is serialized into the existing server-compatible payload.
5. A UUID is stored as the idempotency key and transaction ID.
6. The sale is printed locally and removed from neither the queue nor the snapshot until sync succeeds.

## Sync Flow

1. `online` or manual retry triggers sync.
2. Web Locks serializes sync across tabs; a short localStorage lease is the fallback.
3. Transactions are processed FIFO.
4. `POST /offline-sync/sell` receives the client UUID.
5. Server checks idempotency first.
6. Server creates the sale through `SellPosController` and returns the transaction ID and receipt.
7. Success marks `synced`; duplicate marks `synced` with server transaction ID.
8. 409 marks `conflict`; 422 marks `failed` for manual repair; 5xx/network marks `failed` for retry.

## Sync Monitoring

- `GET /offline-sync/metrics?days=N` returns queue totals, success rate, status counts, average sync latency, and daily status history for the current business.
- Metrics use the `offline_sync_records` idempotency/status table, so no additional client reporting table is required.

## PWA

- Full navigation response is cached after the first online POS visit.
- POS assets are precached.
- Offline navigation to `/pos` restores the latest POS shell.
- Login and superadmin routes are never cached.
- The manifest references the existing app icon asset.

## Product Row Parity

- Online POS row HTML is cached when a variation is added. Specialized product search results also warm their server-rendered rows in the background without adding them to the cart.
- Offline adds reuse the full cached server row when available, preserving POS controls and product-specific fields.
- A basic row is generated from snapshot data for simple products when no server row has been cached.
- Combo, serial, modifier, and lot/expiry rows require their full server-rendered row to be cached online first; searching for them online is sufficient. Unseen specialized products are blocked offline with an explanation instead of creating incomplete sale payloads.

## Testing

Manual tests cover offline search/add/cart/sale, cold reload, reconnect sync, duplicate retry, 422 repair, 409 conflict, multi-tab, print, and stock refresh.
