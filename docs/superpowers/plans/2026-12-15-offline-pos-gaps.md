# Offline POS Remaining Gaps Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Close remaining gaps in offline POS: testing coverage, complex product offline support, CI/build fix, SW periodic sync, UX indicators, and sync monitoring.

**Architecture:** Six independent workstreams that can be executed in parallel. Each produces testable, verifiable changes. Shared foundation: existing `pos-offline.js`, `OfflineSyncController.php`, `sw.js`.

**Tech Stack:** PHP (Laravel), JavaScript (ES6 modules), IndexedDB, Service Worker, PHPUnit/Vitest for testing.

**Spec:** 
- `OFFLINE_POS_ARCHITECTURE.md` (current architecture)
- `OFFLINE_POS_FINAL_WORK.md` (implemented + limitations)

## Global Constraints

- PHP 8.1+, Laravel 10+, no new dependencies
- JavaScript ES6, no build step (served as-is)
- Service Worker must remain compatible with Workbox patterns in `sw.js`
- Existing offline flow (snapshot → IndexedDB → queue → sync) must not regress
- All new code follows existing patterns in `pos-offline.js` and `OfflineSyncController.php`
- Tests run in existing CI (GitHub Actions assumed)

## Review Focus

| Input / Failure Mode | Expected Behavior | Owning Task |
|---------------------|-------------------|-------------|
| Complex product (combo/serial/modifiers/lot) added offline without prior online cache | Clear error shown, product not added to cart, user told to cache online first | Task 2 |
| Sync conflict (409 stock/credit limit) during retry | Transaction marked `conflict`, user can Edit/Discard in modal, not auto-retried | Task 1 |
| Network failure during sync (5xx, timeout) | Exponential backoff up to 5 attempts, then `failed` + retryable=true | Task 1 |
| Service Worker background sync fires but no client window open | Request queued in IndexedDB via client message, processed on next open | Task 4 |
| `php artisan view:cache` fails due to missing `custom_views` | Command completes without error | Task 3 |

---

### Task 1: Unit & Integration Tests for Sync Logic

**Files:**
- Create: `tests/Feature/OfflineSyncTest.php`
- Create: `tests/Unit/OfflineSyncControllerTest.php`
- Modify: `phpunit.xml` (if needed for test bootstrap)

**Interfaces:**
- Consumes: `OfflineSyncController::syncSell()`, `OfflineSyncController::snapshot()`
- Produces: Test coverage for sync flow, idempotency, conflict detection, retry logic

- [ ] **Step 1: Write failing tests for syncSell happy path**

```php
// tests/Feature/OfflineSyncTest.php
public function test_sync_sell_creates_transaction_and_marks_synced()
public function test_sync_sell_idempotent_on_duplicate_uuid()
public function test_sync_sell_returns_422_on_invalid_payload()
public function test_sync_sell_marks_conflict_on_stock_error()
public function test_sync_sell_marks_failed_on_server_error()
public function test_sync_sell_retries_exponential_backoff()
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `php artisan test tests/Feature/OfflineSyncTest.php`
Expected: FAIL (tests not implemented)

- [ ] **Step 3: Implement test cases in `tests/Feature/OfflineSyncTest.php`**

Use Laravel's `RefreshDatabase`, mock `SellPosController`, test idempotency via `offline_sync_records` table, verify status transitions: `pending` → `syncing` → `synced`/`conflict`/`failed`.

- [ ] **Step 4: Write unit tests for controller helpers**

```php
// tests/Unit/OfflineSyncControllerTest.php
public function test_snapshot_returns_all_required_collections()
public function test_heartbeat_returns_online_true()
public function test_status_returns_business_id_and_time()
```

- [ ] **Step 5: Run all tests to verify pass**

Run: `php artisan test --filter=OfflineSync`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add tests/Feature/OfflineSyncTest.php tests/Unit/OfflineSyncControllerTest.php
git commit -m "test: add offline sync feature and unit tests"
```

---

### Task 2: Complex Product Offline Support Strategy

**Files:**
- Modify: `public/js/pos-offline.js` (addOfflineProductRow, buildOfflineRow)
- Modify: `resources/views/pos/create.blade.php` (or wherever product search renders)

**Interfaces:**
- Consumes: `product_rows` IndexedDB store, `products` snapshot data
- Produces: Clear UX for uncached complex products, optional basic fallback

- [ ] **Step 1: Write failing test for complex product detection**

```javascript
// tests/js/offline-complex-product.test.js (Vitest)
test('detects combo product requires server row', () => { ... })
test('detects serial-tracked product requires server row', () => { ... })
test('detects modifier product requires server row', () => { ... })
test('detects lot/expiry product requires server row', () => { ... })
test('allows simple product with basic fallback row', () => { ... })
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `npm test -- tests/js/offline-complex-product.test.js`
Expected: FAIL

- [ ] **Step 3: Add visual indicator in product search results**

In `pos-offline.js` → `initOfflineCartHooks()` → `$.getJSON` hook for `/products/list`: 
- Add `data-offline-complex="true"` to result items that need server row
- Show badge/icon in search dropdown: "⚠ Online first"

- [ ] **Step 4: Improve error message in `addOfflineProductRow`**

Current throws generic error. Enhance to:
- Include product name and type
- Link to "Cache this product" action (opens product online)
- Show in toastr/alert with action button

- [ ] **Step 5: Optional - Basic fallback row for simple variants of complex products**

If product has variations, allow adding parent simple variation offline with warning.

- [ ] **Step 6: Run tests to verify pass**

Run: `npm test -- tests/js/offline-complex-product.test.js`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add public/js/pos-offline.js resources/views/pos/create.blade.php
git commit -m "feat: complex product offline indicators and improved errors"
```

---

### Task 3: Fix CI Build - custom_views Missing

**Files:**
- Create: `resources/views/vendor/custom_views.blade.php` (or fix whatever loads it)
- Modify: `composer.json` / `webpack.mix.js` if needed

**Interfaces:**
- Consumes: Laravel view compilation
- Produces: Working `php artisan view:cache`

- [ ] **Step 1: Find what references `custom_views`**

Search codebase for `@include('vendor.custom_views')` or similar.

- [ ] **Step 2: Create minimal stub or fix reference**

If unused: remove the include. If needed: create empty blade file.

- [ ] **Step 3: Verify view:cache works**

Run: `php artisan view:cache`
Expected: Success (no error)

- [ ] **Step 4: Commit**

```bash
git add resources/views/vendor/custom_views.blade.php
git commit -m "fix: add missing custom_views for view:cache"
```

---

### Task 4: Service Worker Periodic Sync Fallback

**Files:**
- Modify: `public/sw.js`
- Modify: `public/js/pos-offline.js` (listen for periodic sync)

**Interfaces:**
- Consumes: `navigator.serviceWorker`, `periodicSync` API (where supported)
- Produces: Background sync attempt on interval for non-Chrome browsers

- [ ] **Step 1: Write test for periodic sync registration**

```javascript
// tests/js/sw-periodic-sync.test.js
test('registers periodic sync on SW install', () => { ... })
test('falls back to client-side interval if periodic sync unsupported', () => { ... })
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `npm test -- tests/js/sw-periodic-sync.test.js`
Expected: FAIL

- [ ] **Step 3: Add periodic sync registration in SW install**

```javascript
// In sw.js install event
if ('periodicSync' in registration) {
  await registration.periodicSync.register('pos-periodic-sync', {
    minInterval: 15 * 60 * 1000 // 15 min
  });
}
```

- [ ] **Step 4: Add periodic sync handler in SW**

```javascript
self.addEventListener('periodicsync', event => {
  if (event.tag === 'pos-periodic-sync') {
    event.waitUntil(triggerClientSync());
  }
});
```

- [ ] **Step 5: Add client-side fallback interval in `pos-offline.js`**

If `periodicSync` not supported: `setInterval(syncPending, 15 * 60 * 1000)` when online.

- [ ] **Step 6: Run tests to verify pass**

Run: `npm test -- tests/js/sw-periodic-sync.test.js`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add public/sw.js public/js/pos-offline.js
git commit -m "feat: SW periodic sync with client fallback"
```

---

### Task 5: Sync Monitoring / Metrics

**Files:**
- Create: `app/Http/Controllers/OfflineSyncMetricsController.php`
- Create: `routes/api.php` (add metrics endpoint)
- Modify: `public/js/pos-offline.js` (send metrics on sync complete)

**Interfaces:**
- Consumes: `offline_sync_records` table
- Produces: JSON endpoint `/offline-sync/metrics` with success rate, latency, queue depth

- [ ] **Step 1: Write failing test for metrics endpoint**

```php
// tests/Feature/OfflineSyncMetricsTest.php
public function test_metrics_returns_success_rate_and_avg_latency()
public function test_metrics_returns_queue_depth_by_status()
public function test_metrics_filters_by_date_range()
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `php artisan test tests/Feature/OfflineSyncMetricsTest.php`
Expected: FAIL

- [ ] **Step 3: Implement `OfflineSyncMetricsController`**

```php
public function index(Request $request) {
  $days = $request->integer('days', 7);
  $from = now()->subDays($days);
  
  $records = DB::table('offline_sync_records')
    ->where('created_at', '>=', $from)
    ->get();
  
  return response()->json([
    'total' => $records->count(),
    'synced' => $records->where('status', 'synced')->count(),
    'failed' => $records->where('status', 'failed')->count(),
    'conflict' => $records->where('status', 'conflict')->count(),
    'pending' => $records->where('status', 'pending')->count(),
    'success_rate' => $records->count() ? round($records->where('status', 'synced')->count() / $records->count() * 100, 2) : 0,
    'avg_sync_latency_ms' => $records->where('status', 'synced')->avg(DB::raw('TIMESTAMPDIFF(MICROSECOND, created_at, updated_at) / 1000')),
    'by_day' => $records->groupBy(fn($r) => $r->created_at->format('Y-m-d'))->map(fn($g) => [
      'synced' => $g->where('status', 'synced')->count(),
      'failed' => $g->where('status', 'failed')->count(),
      'conflict' => $g->where('status', 'conflict')->count(),
    ]),
  ]);
}
```

- [ ] **Step 4: Add route in `routes/api.php`**

```php
Route::get('/offline-sync/metrics', [OfflineSyncMetricsController::class, 'index']);
```

- [ ] **Step 5: Add client-side metric push in `pos-offline.js` → `markSynced`**

After successful sync: `fetch('/offline-sync/metrics/ping', { method: 'POST', body: JSON.stringify({ latency_ms: Date.now() - transaction.created_at }) })`

- [ ] **Step 6: Run tests to verify pass**

Run: `php artisan test tests/Feature/OfflineSyncMetricsTest.php`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add app/Http/Controllers/OfflineSyncMetricsController.php routes/api.php public/js/pos-offline.js
git commit -m "feat: offline sync metrics endpoint and client reporting"
```

---

### Task 6: UX - Sync Status in POS Header (Optional Enhancement)

**Files:**
- Modify: `resources/views/layouts/partials/header-pos.blade.php`
- Modify: `public/js/pos-offline.js` (updateBanner enhancement)

**Interfaces:**
- Consumes: `POSOffline` global, sync status
- Produces: Persistent sync indicator in POS header

- [ ] **Step 1: Add sync indicator element in header-pos.blade.php**

```blade
<div id="pos-sync-indicator" class="flex items-center gap-2" style="display:none">
  <span id="pos-sync-status" class="text-xs"></span>
  <button id="pos-sync-manual" class="btn btn-xs btn-primary hidden">Sync</button>
</div>
```

- [ ] **Step 2: Connect `updateBanner` to also update header indicator**

In `pos-offline.js`: mirror banner status to `#pos-sync-status`, show `#pos-sync-manual` when pending > 0.

- [ ] **Step 3: Test manually in browser**

- [ ] **Step 4: Commit**

```bash
git add resources/views/layouts/partials/header-pos.blade.php public/js/pos-offline.js
git commit -m "feat: POS header sync status indicator"
```

---

## Execution Order Recommendation

**Parallelizable (no deps):**
- Task 1 (tests) ✓
- Task 3 (CI fix) ✓
- Task 5 (metrics) ✓

**Depends on Task 1 patterns:**
- Task 2 (complex products)
- Task 4 (SW periodic sync)
- Task 6 (UX header)

**Recommended sequence:**
1. Task 3 (quick CI unblock)
2. Task 1 (test foundation)
3. Task 5 (metrics)
4. Task 2, 4, 6 (parallel after 1)

## Plan Complete

Saved to `docs/superpowers/plans/2026-12-15-offline-pos-gaps.md`. 

**Recommended execution: Native** — tasks are independent, codebase is familiar, single session can complete all. Subagent-driven adds overhead for low-risk changes.

Does the plan capture what you want?