# UltimatePOS - Offline POS Feature Plan

> **Comprehensive system design for offline-capable POS with auto-sync**

---

## 🎯 Executive Summary

**Goal**: Enable the POS (Point of Sale) screen to work fully offline — cashiers can scan products, add to cart, apply discounts, accept payments (cash/card), complete sales, and print receipts — without internet. When connectivity returns, all offline transactions sync automatically to the server.

**Scope**: Core POS selling flow only. Other pages (reports, purchases, inventory management, settings) show "Currently Offline" banner.

---

## 📋 Pages Identification

### ✅ **Pages Requiring Full Offline Support**

| Page / Route | Controller | Purpose | Offline Priority |
|-------------|------------|---------|------------------|
| `/sell-pos` (GET) | `SellPosController@create` | Main POS screen - product selection, cart, payment | **CRITICAL** |
| `/sell-pos` (POST) | `SellPosController@store` | Submit sale (final/draft/suspend) | **CRITICAL** |
| `/sell-pos/{id}/edit` (GET) | `SellPosController@edit` | Edit suspended/draft sales | **HIGH** |
| `/sell-pos/{id}` (PUT) | `SellPosController@update` | Update suspended/draft sales | **HIGH** |
| `/products/list` (AJAX) | `ProductController@getProducts` | Product search/autocomplete | **CRITICAL** |
| `/products/list-no-variation` | `ProductController@getProductsWithoutVariations` | Quick product lookup | **HIGH** |
| `/pos/get-product-row` | `SellPosController@getProductRow` | Add product to cart (AJAX) | **CRITICAL** |
| `/contacts/customers` (AJAX) | `ContactController@getCustomers` | Customer search dropdown | **HIGH** |
| `/sell-pos/recent-transactions` | `SellPosController@getRecentTransactions` | Recent sales history | **MEDIUM** |
| `/sell-pos/print-invoice/{id}` | `SellPosController@printInvoice` | Receipt printing | **HIGH** |
| `/sell-pos/payment-row` | `SellPosController@getPaymentRow` | Add payment method row | **MEDIUM** |

### 🔄 **Pages Requiring "Offline Mode" Banner (Read-Only/Disabled)**

| Page | Behavior When Offline |
|------|----------------------|
| `/sell` (Sales list) | Show banner, disable create/edit, allow view cached data |
| `/purchase/*` | Show banner, completely disabled |
| `/report/*` | Show banner, completely disabled |
| `/product/*` | Show banner, completely disabled |
| `/contact/*` | Show banner, completely disabled |
| `/stock-transfer/*` | Show banner, completely disabled |
| `/account/*` | Show banner, completely disabled |
| `/business/*` | Show banner, completely disabled |
| `/user/*` | Show banner, completely disabled |
| `/role/*` | Show banner, completely disabled |
| `/expense/*` | Show banner, completely disabled |
| `/tax-rate/*` | Show banner, completely disabled |

### 🔒 **Pages That Must Remain Online (Security/Critical)**

| Page | Reason |
|------|--------|
| `/login`, `/logout` | Auth requires server |
| `/superadmin/*` | Multi-tenant management |
| `/install/*` | System installation |
| `/backup` | Backup requires server |
| API token endpoints | OAuth2/Passport |

---

## 🏗️ System Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         BROWSER (POS Terminal)                      │
├─────────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐              │
│  │  Service     │  │  IndexedDB   │  │  Background  │              │
│  │  Worker      │◄─┤  (Offline    │◄─┤  Sync        │              │
│  │  (Cache +    │  │   Store)    │  │  (Queue +    │              │
│  │   Intercept) │  │              │  │   Retry)     │              │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘              │
│         │                 │                 │                      │
│         ▼                 ▼                 ▼                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │                    POS Application (React/Vue/Vanilla JS)    │   │
│  │  • Product Cache    • Cart State    • Offline Queue         │   │
│  │  • Customer Cache   • Settings      • Sync Status UI        │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │   Network Status  │
                    │   (Online/Offline)│
                    └─────────┬─────────┘
                              │
              ┌───────────────┼───────────────┐
              ▼               ▼               ▼
       ┌──────────┐    ┌──────────┐    ┌──────────┐
       │  Online  │    │ Offline  │    │  Syncing │
       │   Mode   │    │   Mode   │    │  Mode    │
       └──────────┘    └──────────┘    └──────────┘
```

### Technology Stack

| Layer | Technology | Purpose |
|-------|------------|---------|
| **Caching** | Service Worker (Workbox) | Cache static assets, API responses |
| **Storage** | IndexedDB (idb library) | Offline transaction queue, product/customer cache |
| **Sync** | Background Sync API + Custom Queue | Reliable retry with exponential backoff |
| **Detection** | `navigator.onLine` + Heartbeat API | Real-time connectivity detection |
| **Conflict** | Last-Write-Wins + Server Authority | Server wins on conflicts, client merges |

---

## 📦 Data Models (IndexedDB Schema)

### Database: `ultimatepos_offline`

```javascript
// Object Stores
const STORES = {
  // Cached reference data (products, customers, settings)
  products: {
    keyPath: 'id',
    indexes: ['business_id', 'location_id', 'sku', 'sub_sku', 'name', 'category_id', 'brand_id'],
    ttl: 24 * 60 * 60 * 1000 // 24 hours
  },
  customers: {
    keyPath: 'id',
    indexes: ['business_id', 'name', 'mobile', 'email', 'customer_group_id'],
    ttl: 24 * 60 * 60 * 1000
  },
  business_settings: {
    keyPath: 'business_id',
    indexes: ['business_id'],
    ttl: 7 * 24 * 60 * 60 * 1000 // 7 days
  },
  tax_rates: {
    keyPath: 'id',
    indexes: ['business_id'],
    ttl: 7 * 24 * 60 * 60 * 1000
  },
  payment_types: {
    keyPath: 'id',
    indexes: ['business_id', 'location_id'],
    ttl: 7 * 24 * 60 * 60 * 1000
  },
  selling_price_groups: {
    keyPath: 'id',
    indexes: ['business_id'],
    ttl: 7 * 24 * 60 * 60 * 1000
  },

  // Offline transaction queue (THE CORE)
  offline_transactions: {
    keyPath: 'id', // UUID generated client-side
    indexes: ['business_id', 'location_id', 'status', 'created_at', 'sync_attempts'],
    // status: 'pending' | 'syncing' | 'synced' | 'failed' | 'conflict'
  },

  // Suspended/draft sales being edited offline
  offline_drafts: {
    keyPath: 'id',
    indexes: ['business_id', 'location_id', 'server_id', 'updated_at'],
    // server_id: null for new drafts, set for existing suspended sales
  },

  // Sync metadata
  sync_metadata: {
    keyPath: 'key',
    // last_sync_timestamp, last_full_sync, pending_count, failed_count
  },

  // Receipt cache for offline printing
  receipts: {
    keyPath: 'transaction_id',
    indexes: ['business_id', 'created_at'],
    ttl: 30 * 24 * 60 * 60 * 1000 // 30 days
  }
};
```

### Offline Transaction Record Structure

```javascript
{
  id: "uuid-v4",                    // Client-generated unique ID
  server_id: null,                  // Set after successful sync
  business_id: 1,
  location_id: 2,
  user_id: 5,
  register_id: 3,                   // Cash register ID
  
  // Transaction data (mirrors server structure)
  transaction: {
    type: 'sell',
    sub_type: null,
    status: 'final',                // 'final' | 'draft' | 'suspend' | 'quotation'
    sub_status: null,
    contact_id: 12,                 // Customer ID (walk-in = default)
    customer_group_id: null,
    location_id: 2,
    transaction_date: "2026-12-14 14:30:00",
    total_before_tax: 100.00,
    tax_amount: 18.00,
    discount_amount: 5.00,
    discount_type: 'percentage',
    shipping_charges: 0,
    final_total: 113.00,
    invoice_scheme_id: 1,
    selling_price_group_id: 2,
    is_suspend: 0,
    is_direct_sale: 0,
    sale_note: "Offline sale",
    rp_redeemed: 0,
    rp_earned: 10,
    // ... all other transaction fields
  },
  
  // Line items
  sell_lines: [
    {
      product_id: 45,
      variation_id: 78,
      quantity: 2,
      unit_price: 50.00,
      unit_price_before_discount: 50.00,
      unit_price_inc_tax: 59.00,
      line_discount_amount: 0,
      line_discount_type: 'fixed',
      tax_id: 3,
      tax_amount: 9.00,
      sell_line_note: "",
      // For combo/modifier items
      parent_sell_line_id: null,
      children_type: null,
      res_service_staff_id: null,
      lot_no_line_id: null,
      sub_unit_id: null,
      secondary_unit_quantity: null
    }
  ],

  // Payments
  payments: [
    {
      method: 'cash',
      amount: 120.00,
      note: '',
      card_transaction_number: '',
      card_number: '',
      card_type: '',
      card_holder_name: '',
      card_month: '',
      card_year: '',
      card_security: '',
      cheque_number: '',
      bank_account_number: '',
      is_return: 0,
      transaction_no: '',
      change_return: 7.00,
      // For card payments - store encrypted locally if needed
      payment_account_id: null
    }
  ],

  // Sync metadata
  status: 'pending',                // 'pending' | 'syncing' | 'synced' | 'failed' | 'conflict'
  created_at: "2026-12-14T14:30:00Z",
  updated_at: "2026-12-14T14:30:00Z",
  sync_attempts: 0,
  last_sync_error: null,
  // Conflict resolution
  server_version: null,             // For optimistic locking
  conflict_data: null               // Server response if conflict
}
```

---

## 🔄 Sync Flow Design

### 1. Initial Load (Online)

```
User opens POS → Service Worker checks cache
    │
    ├─► Cache hit + fresh (< 24h) → Load from IndexedDB instantly
    │
    └─► Cache miss/stale → Fetch from API, populate IndexedDB
         │
         ├─► /products/list?location_id=X → Cache products
         ├─► /contacts/customers → Cache customers  
         ├─► /business/settings → Cache settings, tax, payment types
         └─► /sell-pos/recent-transactions → Cache recent sales
```

### 2. Offline Sale Creation

```
User adds products → Cart updates in memory + localStorage backup
    │
    ├─► Product search → Query IndexedDB (instant, no network)
    ├─► Customer search → Query IndexedDB
    ├─► Price calculation → Local (JS) using cached tax rates, price groups
    ├─► Stock check → Local using cached variation_location_details.qty_available
    │       └─► Decrement local qty_available optimistically
    └─► User clicks "Pay" → 
         │
         ├─► Validate locally (required fields, payment >= total)
         ├─► Generate UUID for transaction
         ├─► Save to offline_transactions store (status: 'pending')
         ├─► Generate receipt HTML locally (using cached invoice layout)
         ├─► Print receipt (browser print / thermal printer via cached config)
         ├─► Show success: "Sale saved offline. Will sync when online."
         └─► Clear cart, reset form
```

### 3. Background Sync (When Online)

```
Network restored → Service Worker 'sync' event / Custom heartbeat detects online
    │
    ├─► Get all offline_transactions where status IN ('pending', 'failed')
    ├─► Sort by created_at (FIFO)
    ├─► For each transaction:
    │       │
    │       ├─► Set status = 'syncing'
    │       ├─► POST /api/v1/offline-sync/sell (custom endpoint)
    │       │       │
    │       │       ├─► Server validates, creates transaction
    │       │       ├─► Server returns { success: true, transaction_id: 123, receipt_url: ... }
    │       │       │
    │       │       └─► On success:
    │       │               ├─► Update offline_transactions: status='synced', server_id=123
    │       │               ├─► Cache receipt in receipts store
    │       │               └─► Update local stock cache (decrement qty_available)
    │       │
    │       └─► On failure (4xx/5xx/network):
    │               ├─► Increment sync_attempts
    │               ├─► If sync_attempts < 5: status='failed', schedule retry (exp backoff)
    │               ├─► If 409 Conflict: status='conflict', store server response
    │               └─► If validation error: status='failed', show user action needed
    │
    └─► Update sync_metadata.last_sync_timestamp
```

### 4. Conflict Resolution Strategy

| Conflict Type | Detection | Resolution |
|---------------|-----------|------------|
| **Duplicate sale** (same items, same time) | Server returns 409 with existing transaction | Client marks 'synced', uses server ID, shows "Already synced" |
| **Stock mismatch** (oversold offline) | Server returns 400 "Insufficient stock" | Status='failed', notify user: "Stock changed. Review sale." |
| **Customer deleted** | Server returns 404 contact_id | Auto-assign walk-in customer, re-sync |
| **Price changed** | Server returns different totals | Server wins - update local with server totals, notify |
| **Invoice scheme exhausted** | Server returns 400 | Status='failed', user must select new scheme online |

### 5. Retry Strategy (Exponential Backoff)

```javascript
const RETRY_DELAYS = [
  30 * 1000,      // 30 seconds
  2 * 60 * 1000,  // 2 minutes
  5 * 60 * 1000,  // 5 minutes
  15 * 60 * 1000, // 15 minutes
  60 * 60 * 1000  // 1 hour (then daily)
];

// Max 5 attempts, then requires manual intervention
MAX_SYNC_ATTEMPTS = 5;
```

---

## 🎨 UI/UX Design

### Offline Indicator (Persistent)

```
┌─────────────────────────────────────────────────────────────┐
│  🟢 ONLINE                              ☁️ 3 pending sync   │
│  🔴 OFFLINE    (Last sync: 2h ago)      ⚠️ 1 failed        │
│  🟡 SYNCING...   (2/5 complete)                         ▼   │
└─────────────────────────────────────────────────────────────┘
```

### POS Screen States

| State | Visual | Actions Allowed |
|-------|--------|-----------------|
| **Online** | Green dot, "Online" badge | Full functionality |
| **Offline** | Red dot, "Offline" banner | Full POS, show "Saved offline" on submit |
| **Syncing** | Yellow spinner, progress | Read-only cart, show progress |
| **Conflict** | Orange warning, action button | Review conflicts, retry/resolve |

### Offline Banner Component

```blade
<!-- resources/views/components/offline-banner.blade.php -->
@if (config('pos.offline_mode_enabled'))
<div class="offline-banner" id="offline-banner" 
     data-status="{{ $offlineStatus }}" 
     data-pending-count="{{ $pendingCount }}">
    <div class="banner-content">
        <span class="status-indicator {{ $offlineStatus }}"></span>
        <span class="status-text">
            @if ($offlineStatus === 'offline')
                🔴 Offline Mode - Sales saved locally
            @elseif ($offlineStatus === 'syncing')
                🟡 Syncing {{ $syncedCount }}/{{ $pendingCount }}...
            @elseif ($offlineStatus === 'online')
                🟢 Online - All synced
            @endif
        </span>
        @if ($pendingCount > 0)
            <button class="btn btn-sm" onclick="showSyncDetails()">
                {{ $pendingCount }} Pending
            </button>
        @endif
    </div>
</div>
@endif
```

### Sync Details Modal

```
┌────────────────────────────────────────┐
│  Sync Status                    ✕      │
├────────────────────────────────────────┤
│  Last sync: 2 minutes ago              │
│                                        │
│  ✅ Synced: 12                         │
│  ⏳ Pending: 3                         │
│  ❌ Failed: 1                          │
├────────────────────────────────────────┤
│  Failed Items:                         │
│  ┌──────────────────────────────────┐  │
│  │ #TXN-789  |  ₹1,250  |  14:32   │  │
│  │ Error: Insufficient stock        │  │
│  │ [Retry]  [Edit]  [Discard]       │  │
│  └──────────────────────────────────┘  │
│                                        │
│  [Retry All]  [Clear Synced]           │
└────────────────────────────────────────┘
```

---

## 🛠️ Implementation Plan

### Phase 1: Foundation (Week 1-2)

#### 1.1 Service Worker Setup
- [ ] Add Workbox via npm: `npm install workbox-window workbox-precaching workbox-strategies`
- [ ] Create `public/sw.js` with:
  - Precaching of static assets (JS, CSS, fonts, images)
  - Runtime caching for API GET requests (products, customers, settings)
  - Network-first for POST requests (with offline queue fallback)
  - Background sync registration
- [ ] Register SW in `resources/views/layouts/app.blade.php`
- [ ] Add `manifest.json` for PWA support

#### 1.2 IndexedDB Layer
- [ ] Add `idb` library: `npm install idb`
- [ ] Create `resources/js/offline/db.js` - IndexedDB wrapper
- [ ] Define all object stores (see Data Models)
- [ ] Implement CRUD + TTL cleanup + migration logic

#### 1.3 Network Detection
- [ ] Create `resources/js/offline/network.js`
- [ ] Heartbeat endpoint: `GET /api/v1/offline-sync/heartbeat` (returns `{ online: true, server_time: ... }`)
- [ ] Listen to `online`/`offline` events + heartbeat polling (30s)
- [ ] Emit custom events: `pos:online`, `pos:offline`, `pos:syncing`

### Phase 2: Data Caching (Week 2-3)

#### 2.1 Product Cache
- [ ] Modify `ProductController@getProducts` to support `If-None-Match` / ETag
- [ ] Create `ProductCacheService`:
  - `preloadProducts(locationId)` - full sync on POS load
  - `searchProducts(term, locationId)` - query IndexedDB
  - `getProductRow(variationId, locationId)` - local row generation
- [ ] Cache `variation_location_details.qty_available` for stock checks
- [ ] Invalidate cache on: product update, stock adjustment, purchase receive

#### 2.2 Customer Cache
- [ ] Cache customer list from `/contacts/customers`
- [ ] Support search by name, mobile, email locally
- [ ] Cache customer groups, reward points balance

#### 2.3 Settings Cache
- [ ] Cache business settings, POS settings, tax rates, payment types
- [ ] Cache selling price groups, invoice schemes, layouts
- [ ] Cache user permissions (what they can do on POS)

### Phase 3: Offline Transaction Engine (Week 3-4)

#### 3.1 Local Cart & Calculation
- [ ] Move price calculation to client-side (JS)
  - Replicate `ProductUtil::calculateInvoiceTotal()` in JS
  - Tax calculation (inclusive/exclusive, group taxes)
  - Discount (percentage/fixed, line-level + invoice-level)
  - Rounding methods
- [ ] Local stock validation (warn but allow oversell if configured)

#### 3.2 Offline Save Flow
- [ ] On form submit (Pay button):
  - Validate locally
  - Generate client UUID
  - Build transaction object matching server structure
  - Save to `offline_transactions` (status: 'pending')
  - Generate receipt HTML locally (using cached invoice layout Blade → JS template)
  - Print via browser/thermal printer
  - Clear cart, show success toast

#### 3.3 Suspended/Draft Sales Offline
- [ ] Save suspended sales to `offline_drafts`
- [ ] Load suspended sales from IndexedDB when offline
- [ ] Allow editing suspended sales offline
- [ ] On resume + online: sync as update

### Phase 4: Sync Engine (Week 4-5)

#### 4.1 Server Sync Endpoint
- [ ] Create `OfflineSyncController` with:
  - `POST /api/v1/offline-sync/sell` - Accept batch of offline transactions
  - `GET /api/v1/offline-sync/heartbeat` - Health check
  - `GET /api/v1/offline-sync/status` - Get sync status for UI
- [ ] Server-side validation (reuse `TransactionUtil::createSellTransaction`)
- [ ] Idempotency key support (client UUID)
- [ ] Return: `{ success, transaction_id, receipt_url, conflicts[] }`

#### 4.2 Client Sync Logic
- [ ] Create `resources/js/offline/sync.js`
- [ ] Background Sync API registration (fallback: setInterval)
- [ ] Process queue FIFO, update UI progress
- [ ] Handle responses: success, conflict, validation error, server error
- [ ] Exponential backoff retry
- [ ] Update local caches after successful sync (stock, customer due, reward points)

#### 4.3 Conflict Resolution UI
- [ ] Sync details modal (see UI section)
- [ ] Actions: Retry, Edit (reopen POS with data), Discard
- [ ] Auto-resolve simple conflicts (duplicate, customer deleted)

### Phase 5: Receipt Printing Offline (Week 5)

#### 5.1 Local Receipt Generation
- [ ] Convert Blade receipt templates to JS templates (Handlebars/JSRender)
- [ ] Cache invoice layouts in IndexedDB
- [ ] Generate receipt HTML fully client-side
- [ ] Support: Classic, Thermal, Custom designs

#### 5.2 Printer Integration
- [ ] Browser Print API for receipt printers
- [ ] Thermal printer via Web USB / Network (if configured)
- [ ] Print queue for multiple receipts

### Phase 6: Offline Banner & UX (Week 5-6)

#### 6.1 Persistent Offline Banner
- [ ] Create Blade component `offline-banner`
- [ ] Include in `layouts/app.blade.php` (POS pages only)
- [ ] Real-time status updates via JS events

#### 6.2 Page-Level Offline Handling
- [ ] Middleware `OfflineModeMiddleware`:
  - Detect offline via header / session
  - For non-POS routes: return view with offline banner, disable forms
  - For POS routes: allow full access
- [ ] JavaScript: Disable navigation to non-POS pages when offline

#### 6.3 Settings & Configuration
- [ ] Add POS offline settings to `business.pos_settings`:
  ```json
  {
    "offline_mode_enabled": true,
    "allow_overselling_offline": true,
    "max_offline_days": 7,
    "auto_sync_on_online": true,
    "receipt_print_offline": true
  }
  ```

### Phase 7: Testing & Polish (Week 6-7)

#### 7.1 Test Scenarios
- [ ] Fresh POS load → go offline → complete 10 sales → go online → verify all synced
- [ ] Offline suspended sale → edit offline → online → sync
- [ ] Stock conflict: sell last item offline, another terminal sells online → sync conflict
- [ ] Network flapping: online → offline → online → offline during sync
- [ ] Large batch: 100 offline sales → sync performance
- [ ] Thermal printer offline printing
- [ ] Multi-location, multi-register offline

#### 7.2 Edge Cases
- [ ] Clock skew between client/server
- [ ] IndexedDB quota exceeded (clear old synced transactions)
- [ ] Service Worker update while POS open
- [ ] Multiple tabs (shared worker for sync coordination)
- [ ] Browser close during offline sale (localStorage backup)

---

## 🔧 Backend Changes Required

### New Files

```
app/
├── Http/
│   ├── Controllers/
│   │   └── OfflineSyncController.php          # NEW - Sync endpoint
│   └── Middleware/
│       └── OfflineModeMiddleware.php          # NEW - Offline detection
├── Models/
│   └── OfflineTransaction.php                 # NEW - Optional, for server-side tracking
├── Services/
│   └── OfflineSyncService.php                 # NEW - Business logic for sync
├── Events/
│   └── OfflineTransactionSynced.php           # NEW - Event for post-sync actions
└── Utils/
    └── OfflineUtil.php                        # NEW - Helper functions
```

### Modified Files

| File | Changes |
|------|---------|
| `routes/api.php` | Add offline sync routes |
| `routes/web.php` | Add offline middleware to POS routes |
| `app/Http/Controllers/SellPosController.php` | Reuse TransactionUtil for sync validation |
| `app/Utils/TransactionUtil.php` | Add `createSellTransactionFromArray()` for sync |
| `app/Utils/ProductUtil.php` | Add `calculateInvoiceTotalJS()` - JS-compatible version |
| `config/pos.php` | NEW - Offline configuration |
| `database/migrations/xxxx_add_offline_fields.php` | Track sync status on transactions |

### API Endpoints

```php
// routes/api.php
Route::prefix('v1/offline-sync')->group(function () {
    Route::post('/sell', [OfflineSyncController::class, 'syncSell']);
    Route::get('/heartbeat', [OfflineSyncController::class, 'heartbeat']);
    Route::get('/status', [OfflineSyncController::class, 'status']);
    Route::post('/bulk', [OfflineSyncController::class, 'syncBulk']); // Future
});

// Web routes - POS pages get offline middleware
Route::middleware(['web', 'auth', 'offline.mode'])->group(function () {
    Route::get('/sell-pos', [SellPosController::class, 'create']);
    Route::post('/sell-pos', [SellPosController::class, 'store']);
    Route::get('/sell-pos/{id}/edit', [SellPosController::class, 'edit']);
    Route::put('/sell-pos/{id}', [SellPosController::class, 'update']);
    // ... other POS AJAX routes
});
```

---

## 📱 Frontend Changes Required

### New Files

```
resources/js/
├── offline/
│   ├── db.js                 # IndexedDB wrapper (idb)
│   ├── network.js            # Network detection + heartbeat
│   ├── sync.js               # Sync engine
│   ├── cache/
│   │   ├── products.js       # Product cache & search
│   │   ├── customers.js      # Customer cache & search
│   │   └── settings.js       # Business settings cache
│   ├── pos/
│   │   ├── cart.js           # Local cart management
│   │   ├── calculator.js     # JS price/tax/discount calc
│   │   ├── receipt.js        # Local receipt generation
│   │   └── drafts.js         # Offline drafts/suspended sales
│   └── ui/
│       ├── banner.js         # Offline banner component
│       └── sync-modal.js     # Sync details modal
├── pos-offline.js            # Main entry point (compiled to public/js)
```

### Modified Files

| File | Changes |
|------|---------|
| `resources/views/layouts/app.blade.php` | Register Service Worker, include offline banner |
| `resources/views/sale_pos/create.blade.php` | Load offline modules, initialize POS offline |
| `resources/views/sale_pos/edit.blade.php` | Support offline draft loading |
| `public/js/pos.js` | Refactor to use offline cache, local calculation |
| `public/js/product.js` | Use offline product search |
| `webpack.mix.js` | Add offline JS entry point, Workbox plugin |

### Build Configuration

```javascript
// webpack.mix.js additions
const WorkboxPlugin = require('workbox-webpack-plugin');

mix.js('resources/js/pos-offline.js', 'public/js')
   .webpackConfig({
       plugins: [
           new WorkboxPlugin.GenerateSW({
               clientsClaim: true,
               skipWaiting: true,
               runtimeCaching: [
                   {
                       urlPattern: /\/api\/v1\/products/,
                       handler: 'StaleWhileRevalidate',
                       options: { cacheName: 'products-cache', expiration: { maxEntries: 100, maxAgeSeconds: 86400 } }
                   },
                   {
                       urlPattern: /\/api\/v1\/contacts/,
                       handler: 'StaleWhileRevalidate',
                       options: { cacheName: 'contacts-cache', expiration: { maxEntries: 50, maxAgeSeconds: 86400 } }
                   }
               ]
           })
       ]
   });
```

---

## ⚙️ Configuration

### config/pos.php (NEW)

```php
<?php

return [
    'offline_mode' => [
        'enabled' => env('POS_OFFLINE_ENABLED', true),
        'max_offline_days' => env('POS_MAX_OFFLINE_DAYS', 7),
        'allow_overselling' => env('POS_OFFLINE_OVERSELLING', true),
        'auto_sync' => env('POS_AUTO_SYNC', true),
        'receipt_print' => env('POS_OFFLINE_RECEIPT_PRINT', true),
    ],

    'cache' => [
        'products_ttl' => 86400,        // 24 hours
        'customers_ttl' => 86400,
        'settings_ttl' => 604800,       // 7 days
        'receipts_ttl' => 2592000,      // 30 days
    ],

    'sync' => [
        'batch_size' => 10,
        'max_retries' => 5,
        'retry_delays' => [30, 120, 300, 900, 3600], // seconds
        'heartbeat_interval' => 30,     // seconds
        'conflict_resolution' => 'server_wins', // server_wins | client_wins | manual
    ],

    'receipt' => [
        'template_engine' => 'handlebars', // or 'blade_compiled'
        'thermal_printer_support' => true,
    ],

    'storage' => [
        'max_transactions' => 10000,    // Max offline transactions before warning
        'quota_warning_mb' => 50,       // Warn when IndexedDB > 50MB
    ],
];
```

### .env Additions

```env
# Offline POS
POS_OFFLINE_ENABLED=true
POS_MAX_OFFLINE_DAYS=7
POS_OFFLINE_OVERSELLING=true
POS_AUTO_SYNC=true
POS_OFFLINE_RECEIPT_PRINT=true
```

---

## 🔒 Security Considerations

| Risk | Mitigation |
|------|------------|
| **Offline data theft** | IndexedDB is origin-bound; encrypt sensitive fields (card numbers) with Web Crypto API |
| **Receipt fraud** | Receipts include "OFFLINE" watermark; server validates on sync |
| **Stock manipulation** | Server validates stock on sync; rejects oversold items |
| **Price tampering** | Server recalculates totals; client prices are advisory only |
| **Duplicate transactions** | Idempotency keys (client UUID) prevent double-charge |
| **Auth bypass** | Service Worker only caches authenticated responses; offline auth uses cached session |

---

## 📊 Monitoring & Analytics

### Server-Side Metrics

```php
// Track in OfflineSyncController
Metrics::increment('pos.offline.sync.attempted');
Metrics::increment('pos.offline.sync.success');
Metrics::increment('pos.offline.sync.failed');
Metrics::histogram('pos.offline.sync.duration_ms', $duration);
Metrics::histogram('pos.offline.pending_count', $pendingCount);
Metrics::histogram('pos.offline.conflict_rate', $conflictRate);
```

### Client-Side Events (for analytics)

```javascript
// Emit events for tracking
analytics.track('pos_offline_sale_created', { items: 3, total: 1250 });
analytics.track('pos_offline_sync_started', { pending: 5 });
analytics.track('pos_offline_sync_completed', { synced: 5, failed: 0, duration: 2300 });
analytics.track('pos_offline_conflict', { type: 'stock_mismatch', action: 'retry' });
```

---

## 🧪 Testing Checklist

### Unit Tests
- [ ] IndexedDB CRUD operations
- [ ] Price calculator JS matches PHP output exactly
- [ ] Tax calculation (inclusive/exclusive/group)
- [ ] Discount calculation (line + invoice, percent + fixed)
- [ ] Rounding methods
- [ ] Sync queue ordering (FIFO, priority)
- [ ] Retry logic with exponential backoff
- [ ] Conflict detection & resolution

### Integration Tests
- [ ] Full offline sale flow (create → save → print → sync)
- [ ] Offline suspended sale edit → sync as update
- [ ] Stock conflict resolution
- [ ] Network flapping during sync
- [ ] Large batch sync (100+ transactions)
- [ ] Service Worker update mid-session
- [ ] Multi-tab sync coordination

### E2E Tests (Cypress/Playwright)
- [ ] Open POS → disconnect WiFi → sell 5 items → reconnect → verify sync
- [ ] Thermal printer prints correctly offline
- [ ] Offline banner shows correct status
- [ ] Non-POS pages show offline banner, forms disabled

---

## 📅 Timeline Summary

| Phase | Duration | Deliverable |
|-------|----------|-------------|
| 1. Foundation | 2 weeks | SW, IndexedDB, Network detection |
| 2. Data Caching | 2 weeks | Product/Customer/Settings cache |
| 3. Transaction Engine | 2 weeks | Local cart, calculation, offline save |
| 4. Sync Engine | 2 weeks | Server endpoint, client sync, conflicts |
| 5. Receipt Printing | 1 week | Local receipt generation, printing |
| 6. UX & Banner | 2 weeks | Offline banner, page middleware, settings |
| 7. Testing | 2 weeks | Unit, integration, E2E, load testing |
| **Total** | **~13 weeks** | **Production-ready Offline POS** |

---

## 🎯 MVP vs Full Feature

### MVP (8 weeks) - Core Offline Selling
- [x] Service Worker caching
- [x] Product/Customer cache
- [x] Local cart + calculation
- [x] Offline save to IndexedDB
- [x] Basic sync endpoint
- [x] Background sync
- [x] Receipt printing (browser)
- [x] Offline banner

### Full Feature (13 weeks) - Production Hardened
- [ ] Thermal printer support
- [ ] Suspended sales offline
- [ ] Advanced conflict resolution UI
- [ ] Multi-tab coordination
- [ ] Encrypted sensitive data
- [ ] Analytics & monitoring
- [ ] Comprehensive test coverage
- [ ] Documentation & training

---

## 🤝 Team Responsibilities

| Role | Responsibilities |
|------|-----------------|
| **Backend Lead** | Sync endpoint, TransactionUtil reuse, conflict resolution server-side |
| **Frontend Lead** | Service Worker, IndexedDB, JS calculator, Sync engine, UI components |
| **DevOps** | PWA deployment, HTTPS enforcement, SW caching headers |
| **QA** | Offline test scenarios, network simulation, thermal printer testing |
| **Product** | UX decisions, conflict resolution policies, settings design |

---

## 📚 References & Resources

- [Workbox Documentation](https://developers.google.com/web/tools/workbox)
- [IndexedDB API](https://developer.mozilla.org/en-US/docs/Web/API/IndexedDB_API)
- [Background Sync API](https://developer.mozilla.org/en-US/docs/Web/API/Background_Synchronization_API)
- [Web Crypto API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Crypto_API)
- [PWA Checklist](https://web.dev/pwa-checklist/)
- Laravel Queue/Job patterns for async sync processing

---

*Document Version: 1.0 | Created: 2026-12-14 | Author: Claude Code Assistant*