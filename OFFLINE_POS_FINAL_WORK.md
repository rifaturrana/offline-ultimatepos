# Offline POS Final Work

## Implemented

- Added an in-flow POS status bar with `Sync now` and `Details` controls. It does not cover the POS cart or payment controls.
- Status bar shows online/offline state, pending count, failed/conflict count, and sync progress.
- Browser `offline` and `online` events show in-app notices. Reconnect refreshes the POS snapshot and starts queue sync.
- Manual `Sync now` refreshes the snapshot and processes queued transactions. While offline, the control explains that sales will sync after reconnect.
- Sync requests are serialized across tabs with Web Locks and a localStorage lease fallback.
- Network/server failures retry with exponential delay up to five attempts. HTTP 422 validation failures are held for edit/discard instead of automatic resubmission.
- Offline hooks load after POS and module scripts, allowing full server-rendered rows to be cached when items are added online.
- Cart input/change events persist quantity/payment edits; stock is recomputed from server snapshot stock minus the current cart and pending sales.
- Cached customer search, payment-row addition, duplicate product behavior, offline sale queueing, and cached-row reuse are connected to the existing POS behavior.
- Manifest now declares valid 192px and 512px PNG install icons.
- Periodic Sync is registered by the Service Worker, with a 15-minute client fallback for unsupported browsers.
- Offline metrics are available through `/offline-sync/metrics` with queue depth, success rate, latency, and daily history.
- Specialized-product search results warn when an uncached server row is required for offline sale fidelity.
- Online searches for specialized products now cache their full server-rendered POS rows in the background, without adding them to the cart. Rows are scoped to the current customer, price group, and POS mode.

## Validation

- `node --check public/js/pos-offline.js`
- `node --check public/sw.js`
- PHP syntax checks for the sync controller
- Laravel route registration check
- Unit tests: 2 passed
- Blade compiler check passed for the edited layout

The full `php artisan view:cache` command is blocked in this checkout because `custom_views` is missing. The updated layout compiled directly with Laravel's Blade compiler.

## Manual Checks

1. Reload POS online once so the updated Service Worker and scripts activate.
2. Confirm the status bar and both controls appear on POS without covering cart/payment controls.
3. Switch DevTools Network to Offline. Confirm an offline notice appears and product search/add still works for cached products.
4. Change quantity, then reload offline. Confirm the cart is restored and stock reflects the changed quantity.
5. Submit a cash sale offline. Confirm a pending transaction is stored and the normal POS success/reset flow runs.
6. Click `Sync now` while online or reconnect. Confirm progress appears and the queue record becomes synced.
7. Open two POS tabs and confirm only one processes the queue at a time.

## Remaining Limitations

- Products with modifiers, lot selection, serial tracking, or other specialized fields need their full server-rendered row cached while online before they can be used offline with full fidelity. Searching for the product online now triggers this cache in the background.
- Specialized products that have not appeared in an online search are blocked from the basic fallback row with a product-specific message, avoiding an incomplete sale.
- A basic fallback row does not reproduce every specialized product editor.
- Manual browser/E2E testing is still required; syntax and unit tests cannot validate physical payment devices, receipt printers, or browser Service Worker lifecycle behavior.
