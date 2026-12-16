# Offline POS Manual Test Guide

## Test Setup

Use Chrome or Edge over HTTPS or `localhost`.

1. Start Laravel:

```bash
php artisan serve
```

2. Log in and open `/pos/create`.
3. Open **DevTools → Application**.
4. Confirm:
   - Manifest: `UltimatePOS Offline POS`
   - Service Worker: `/sw.js` is activated
   - IndexedDB database: `ultimatepos_offline`
   - Stores include `offline_transactions`, `offline_cart`, `products`, `receipts`, and `offline_drafts`

## 1. Initial Snapshot

**Action**

- Open POS while online.
- Reload the POS once.
- Open **DevTools → Network**.
- Find `/offline-sync/snapshot`.

**Pass conditions**

- Snapshot returns `success: true`.
- Products and customers are stored in IndexedDB.
- Business settings, location, tax, payment, invoice, and price-group data are stored.
- The POS does not make separate polling requests for snapshot data.

## 2. Network Detection

**Action**

- Open **DevTools → Network**.
- Select **Offline**, then **Online**.

**Pass conditions**

- Offline banner appears immediately.
- Online status appears after reconnection.
- No heartbeat request is repeated every 30 seconds.
- Sync begins after the `online` event.

## 3. Offline Product Search

**Action**

- Load and cache the POS while online.
- Switch to Offline.
- Search for a known product by name or SKU.

**Pass conditions**

- Search results come from IndexedDB.
- Selecting a product adds it to `#pos_table`.
- No server product request is required.
- Stock-tracking products reduce their cached quantity locally.

## 4. Offline Cart and Quantity Changes

**Action**

- Add multiple products offline.
- Change quantity, price, discount, or tax fields.
- Reload while offline.

**Pass conditions**

- `offline_cart` contains the current HTML, row count, and form payload.
- The cart is restored after reload.
- Existing POS JavaScript recalculates totals correctly.
- No server request is required to change cart quantities.

Cold reload is supported only after the POS shell was opened and cached online once.

## 5. Offline Sale and Receipt

**Action**

- Build a valid offline cart.
- Enter payment details.
- Submit the sale while offline.

**Pass conditions**

- Normal online submission is prevented.
- `offline_transactions` contains a UUID record with status `pending`.
- `receipts` contains a local offline receipt.
- A success message indicates the sale was saved offline.
- The cart is cleared or reset without deleting the queue record.

## 6. Automatic Sync

**Action**

- Submit one or more offline sales.
- Reconnect to the network.

**Pass conditions**

- Sync starts immediately on reconnect.
- Queue records are sent using `POST /offline-sync/sell`.
- Requests contain `X-Client-UUID`.
- Records change from `pending` to `synced`.
- The response includes `transaction_id`.
- Sales appear server-side.
- Cached stock is refreshed from the snapshot after sync.

## 7. Duplicate Sync Protection

**Action**

- Sync an offline sale successfully.
- Retry the same UUID manually or through DevTools.

**Pass conditions**

- Server returns `duplicate: true`.
- A second transaction is not created.
- The local record remains or becomes `synced`.

## 8. Validation Failure

**Action**

- Create a missing-field or otherwise invalid offline payload.
- Reconnect and sync.

**Pass conditions**

- Server returns HTTP 422.
- Local status becomes `failed`.
- Sync Details shows the error.
- **Edit** and **Discard** actions are available.
- The item does not retry continuously.

## 9. Network Failure Retry

**Action**

- Create a valid pending sale.
- Stop Laravel or disconnect the network after reconnecting.

**Pass conditions**

- HTTP/network failure changes status to `failed`.
- Retry delays are approximately 30 seconds, 2 minutes, 5 minutes, 15 minutes, and 1 hour.
- The app does not poll `/offline-sync/heartbeat` every 30 seconds.
- Restoring connectivity or restarting Laravel processes the queue.

## 10. Conflict Handling

**Action**

- Create a server conflict such as stock mismatch or another rejected sale condition.
- Reconnect and sync.

**Pass conditions**

- Server returns HTTP 409 or the conflict response is marked `conflict`.
- Local status becomes `conflict`.
- Sync Details shows the conflict.
- **Edit** and **Discard** actions are available.
- Conflict items are not retried automatically.

## 11. Multi-Tab Sync

**Action**

- Open `/pos/create` in two tabs.
- Add pending offline sales.
- Reconnect both tabs.

**Pass conditions**

- Only one tab owns the sync queue.
- The BroadcastChannel election prevents duplicate submissions.
- Closing the leader tab does not leave the queue permanently stuck.

## 12. Receipt Printing

**Action**

- Save an offline sale.
- Open Sync Details.
- Select **Print Receipt**.

**Pass conditions**

- A browser print window opens.
- Receipt contains client UUID and item details.
- It is marked or clearly identified as an offline sale.
- After sync, a server receipt is cached when available.

## 13. PWA Cold Reload

**Action**

- Open POS online once.
- Confirm the Service Worker is active.
- Close the POS browser tab.
- Disable network access.
- Reopen `/pos/create`.

**Pass conditions**

- The cached POS shell is available.
- No authentication, server, or blank-page failure occurs unexpectedly.
- The offline banner appears.
- IndexedDB cart and queue data remain accessible.

If this test fails, the POS has not previously been cached correctly or HTTPS/PWA requirements are unmet.

## Database Verification

Check migration status:

```bash
php artisan migrate:status | grep offline_sync
```

Inspect idempotency records:

```bash
php artisan tinker --execute='dump(DB::table("offline_sync_records")->get()->toArray());'
```

Inspect recent transactions:

```bash
php artisan tinker --execute='dump(DB::table("transactions")->latest("id")->take(10)->get()->toArray());'
```

## Browser Console Checks

```javascript
window.POSOffline.syncPending();
```

```javascript
indexedDB.databases();
```

```javascript
navigator.serviceWorker.ready;
```

## Stop Conditions

Report a defect if:

- Offline search sends a server request.
- One UUID creates more than one transaction.
- 422 or 409 responses enter an automatic retry loop.
- Cached stock is reduced twice.
- The POS does not restore after an already-cached cold reload.
- Two tabs submit the same pending UUID simultaneously.
- A sale prints a receipt but is not recoverable from the sync queue.
