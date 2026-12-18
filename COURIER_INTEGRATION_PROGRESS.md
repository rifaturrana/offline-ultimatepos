# Courier Integration Progress

Updated: 2026-12-18

## Phase 1: Foundation

Status: Complete; migrations applied to the connected database.

### Done

- Added migrations for `courier_settings`, `courier_shipments`, and append-only `courier_shipment_events`.
- Added Eloquent models and relationships for courier settings, shipments, and shipment events.
- Encrypted credential and token arrays with Laravel's `encrypted:array` cast. Non-secret configuration and request/status payloads use array casts.
- Added the provider interface and normalized shipment request, result, and status DTOs, plus `CourierException`.
- Registered `courier.settings`, `courier.send`, and `courier.view` permissions.
- Added a unit test covering encryption and decryption of credentials and token data.

### Validation

- `php artisan test tests/Unit/CourierSettingTest.php`: passed (1 test).
- Editor diagnostics on all changed PHP files: no errors found.
- Courier table migration dry-run passed; the user subsequently ran `php artisan migrate` successfully.

## Phase 2: Steadfast Settings and Provider

Status: Implemented and checked against the official Postman API reference; the user confirmed live credentials pass the connection test.

### Done

- Added the Courier settings tab with Steadfast enable, masked credential entry, save, and connection-test controls.
- Added per-business settings endpoints. Credentials are only sent to the dedicated AJAX endpoint, stored using the encrypted model cast, and never rendered back into the page. AJAX endpoints use relative same-origin URLs so local HTTP/HTTPS differences cannot drop the login cookie.
- Added an idempotent `CourierManager` resolver and configurable HTTPS Steadfast base URL (`STEADFAST_BASE_URL`, with `STEADFAST_API_BASE_URL` retained as a fallback).
- Implemented Steadfast balance check, order creation, status lookup, and normalized status mapping. Reads retry only on connection failures and 5xx responses; writes are never automatically retried.
- Moved courier permission creation into the courier migration so existing installations receive the permissions when they run migrations.
- Added HTTP-fake provider tests for headers/endpoint, order payload and no retry, status lookup/mapping, GET retries, and API errors.

### Validation

- `php artisan test tests/Unit/SteadfastProviderTest.php`: passed (8 tests).
- `php artisan view:cache`: passed.
- `php artisan view:cache` after changing courier AJAX endpoints to relative URLs: passed.
- Courier table migration dry-run passed and was later applied by the user.
- Editor diagnostics on changed PHP and Blade files: no errors found.
- The [Steadfast package Quick Start](https://github.com/steadfast-it/SteadFast-Laravel-Package#quick-start) and its linked [official Postman API reference](https://documenter.getpostman.com/view/26211192/2sAYJ1mhpk) confirm the base URL, auth headers, create-order payload/response, balance endpoint, and status response used here.
- `php artisan route:list --path=business/courier` could not list routes because Laravel encounters an unrelated legacy reference to missing `PaymentAccountController` before filtering routes.

## Phase 3: Send Sale to Steadfast

Status: Implemented; no live order has been submitted.

### Done

- Added a send action to the sale detail modal for finalized sales when Steadfast is active and the user has `courier.send`.
- Added an editable recipient/name/phone/address/COD/note modal, with COD prefilled from remaining balance and phone normalization for Bangladesh numbers.
- Added a business-scoped send endpoint that rejects non-final sales and existing active shipments.
- Added a unique nullable active-send key so concurrent requests cannot create duplicate active bookings.
- Persisted a sanitized request snapshot before calling Steadfast. Successful responses store consignment/tracking identifiers and set the existing transaction shipping status to `shipped`.
- Marked connection/ambiguous failures as `unknown` and blocked blind retry; definite provider 4xx failures are recorded as failed and can be corrected/retried.
- Added latest shipment status/tracking/error display on the sale detail modal.
- Applied migration `2026_12_18_000001_add_active_send_key_to_courier_shipments` to enable the unique guard.

### Validation

- `php artisan test tests/Unit/CourierSettingTest.php`: passed (1 test).
- `php artisan test tests/Unit/SteadfastProviderTest.php`: passed (8 tests).
- `php artisan test tests/Unit/CourierUtilTest.php`: passed (5 tests).
- `php artisan view:cache`: passed.
- `node --check public/js/app.js`: passed.
- Editor diagnostics on changed PHP and Blade files: no errors found.
- `php artisan migrate:status --path=database/migrations/2026_12_18_000001_add_active_send_key_to_courier_shipments.php`: reports the migration as applied.
- No live `create_order` request was made.

## Remaining Work

1. Add a send action and courier column to the sell list, and a complete shipment event timeline on sale detail.
2. Add database-backed feature tests for permissions, tenancy, duplicate sends, and shipment persistence without using any production data.
3. Implement webhook handling, polling, scheduling, idempotent event updates, and transaction shipping-status synchronization.
4. Implement Pathao authentication, store/location lookups, order creation, and status mapping.
5. Confirm Steadfast's safe test-order/cancellation process before submitting any real consignment; connection verification only tested the read-only balance endpoint.
6. Complete translations and user-facing documentation.

## Notes

- Existing transaction shipping fields are reused; no transaction schema changes were made.
- Shipment rows are indexed by transaction/provider/status. A unique active-send key now enforces duplicate protection while allowing a new record after a definite failed/cancelled/returned shipment.
- The user confirmed the live Steadfast balance connection succeeds. No live order has been placed; provider tests use Laravel's HTTP fake.
- The referenced Composer package requires PHP 8.2+ and Laravel 12+, while this project is on PHP 8 and Laravel 9; it was used as a documentation/source reference, not installed as a dependency.
