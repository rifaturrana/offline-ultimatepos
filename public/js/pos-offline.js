(function () {
  'use strict';

  const DB_NAME = 'ultimatepos_offline';
  const DB_VERSION = 5;
  let retryTimer = null;
  let retryDelayIndex = 0;
  let syncChannel = null;
  let syncInProgress = false;
  const productRowWarmups = new Set();
  const syncOwnerId = uuid();
  const STORE = 'offline_transactions';
const PRODUCT_STORE = 'offline_products';

  function openDB() {
    return new Promise((resolve, reject) => {
      const request = indexedDB.open(DB_NAME, DB_VERSION);
      request.onupgradeneeded = function () {
        const db = request.result;
        const stores = [
          'offline_transactions', 'products', 'customers', 'business_settings',
          'tax_rates', 'payment_types', 'selling_price_groups', 'offline_drafts',
          'sync_metadata', 'receipts', 'offline_cart', 'product_rows', 'recent_transactions',
          'offline_contacts', 'offline_products'
        ];
        stores.forEach(function (storeName) {
          if (!db.objectStoreNames.contains(storeName)) {
            const keyPath = storeName === 'offline_transactions' || storeName === 'offline_drafts' || storeName === 'products' || storeName === 'customers'
              ? 'id'
              : storeName === 'sync_metadata'
                ? 'key'
                : storeName === 'receipts'
                  ? 'transaction_id'
                  : storeName === 'business_settings'
                    ? 'business_id'
                    : 'id';
            const store = db.createObjectStore(storeName, { keyPath: keyPath });
            store.createIndex('business_id', 'business_id', { unique: false });
            store.createIndex('status', 'status', { unique: false });
            store.createIndex('updated_at', 'updated_at', { unique: false });
          }
        });

        const transactionStore = db.transaction ? null : null;
      };
      request.onsuccess = function () { resolve(request.result); };
      request.onerror = function () { reject(request.error); };
    });
  }

  async function putTransaction(transaction) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readwrite');
      tx.objectStore(STORE).put(transaction);
      tx.oncomplete = function () { resolve(transaction); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function getPendingTransactions() {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readonly');
      const index = tx.objectStore(STORE).index('status');
      const pending = index.getAll('pending');
      pending.onsuccess = function () {
        const failed = index.getAll('failed');
        failed.onsuccess = function () {
          const retryableFailures = failed.result.filter(function (transaction) { return transaction.retryable === true; });
          resolve(pending.result.concat(retryableFailures).sort((a, b) =>
            new Date(a.created_at) - new Date(b.created_at)));
        };
        failed.onerror = function () { reject(failed.error); };
      };
      pending.onerror = function () { reject(pending.error); };
    });
  }

  function uuid() {
    if (window.crypto && crypto.randomUUID) return crypto.randomUUID();
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (char) {
      const rand = Math.random() * 16;
      const value = char === 'x' ? rand : (rand & 3 | 8);
      return value.toString(16);
    });
  }

  function setNested(target, path, value) {
    const parts = path.replace(/\]/g, '').split('[').filter(function (part) {
      return part !== '';
    });
    let cursor = target;
    parts.forEach(function (part, index) {
      const key = parts[index];
      const isLast = index === parts.length - 1;
      if (isLast) {
        if (cursor[key] !== undefined && Array.isArray(cursor[key])) cursor[key].push(value);
        else if (cursor[key] !== undefined) cursor[key] = [cursor[key], value];
        else cursor[key] = value;
      } else {
        if (!cursor[key]) cursor[key] = /^\d+$/.test(parts[index + 1]) ? [] : {};
        cursor = cursor[key];
      }
    });
  }

  function normalizeOfflinePayload(payload) {
    const normalized = payload && typeof payload === 'object' ? payload : {};
    if (Array.isArray(normalized.products)) {
      const expanded = [];
      normalized.products.forEach(function (product) {
        if (!product || typeof product !== 'object' || Array.isArray(product)) return;

        const arrayFields = Object.entries(product).filter(function (entry) {
          return Array.isArray(entry[1]);
        });
        if (!arrayFields.length) {
          expanded.push(product);
          return;
        }

        const rowCount = Math.max.apply(null, arrayFields.map(function (entry) {
          return entry[1].length;
        }));
        for (let index = 0; index < rowCount; index++) {
          const row = {};
          Object.entries(product).forEach(function (entry) {
            const field = entry[0];
            const value = entry[1];
            row[field] = Array.isArray(value) ? (value[index] ?? value[0] ?? '') : value;
          });
          if (row.product_id || row.variation_id) expanded.push(row);
        }
      });
      normalized.products = expanded;
    }
    return normalized;
  }

  function formToObject(form) {
    const target = {};
    Array.from(new FormData(form).entries()).forEach(function (entry) {
      setNested(target, entry[0], entry[1]);
    });
    return normalizeOfflinePayload(target);
  }

  function isOffline() {
    return !navigator.onLine;
  }

  async function getRecord(storeName, key) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, 'readonly');
      const request = tx.objectStore(storeName).get(key);
      request.onsuccess = function () { resolve(request.result || null); };
      request.onerror = function () { reject(request.error); };
    });
  }

  async function getAllRecords(storeName) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, 'readonly');
      const request = tx.objectStore(storeName).getAll();
      request.onsuccess = function () { resolve(request.result || []); };
      request.onerror = function () { reject(request.error); };
    });
  }

  async function getAllTransactions() {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readonly');
      const request = tx.objectStore(STORE).getAll();
      request.onsuccess = function () { resolve(request.result || []); };
      request.onerror = function () { reject(request.error); };
    });
  }

  async function putRecord(storeName, record) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, 'readwrite');
      tx.objectStore(storeName).put(record);
      tx.oncomplete = function () { resolve(record); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function deleteRecord(storeName, key) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, 'readwrite');
      tx.objectStore(storeName).delete(key);
      tx.oncomplete = function () { resolve(); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  let cachedDefaultPaymentAccounts = null;

  function parseDefaultPaymentAccounts(raw) {
    if (!raw) return null;
    if (typeof raw === 'object') return raw;
    if (typeof raw === 'string') {
      try {
        const parsed = JSON.parse(raw);
        return parsed && typeof parsed === 'object' ? parsed : null;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  function getDefaultPaymentAccounts() {
    if (window.jQuery) {
      const $ = window.jQuery;
      const selectLoc = $('select#select_location_id');
      if (selectLoc.length) {
        const fromSelect = parseDefaultPaymentAccounts(selectLoc.find(':selected').data('default_payment_accounts'))
          || parseDefaultPaymentAccounts(selectLoc.find(':selected').attr('data-default_payment_accounts'));
        if (fromSelect) return fromSelect;
      }
      const locInput = $('#location_id');
      if (locInput.length) {
        const fromInput = parseDefaultPaymentAccounts(locInput.data('default_payment_accounts'))
          || parseDefaultPaymentAccounts(locInput.attr('data-default_payment_accounts'));
        if (fromInput) return fromInput;
      }
    }
    const locEl = document.getElementById('location_id');
    const fromAttr = parseDefaultPaymentAccounts(locEl?.getAttribute('data-default_payment_accounts'));
    if (fromAttr) return fromAttr;
    return cachedDefaultPaymentAccounts;
  }

  function syncPaymentAccountForMethod(methodSelect, onlyIfEmpty) {
    if (!methodSelect) return;
    const paymentType = String(methodSelect.value || '').trim();
    if (!paymentType || paymentType === 'advance') return;

    const paymentRow = methodSelect.closest('.payment_row');
    if (!paymentRow) return;

    const accountDropdown = methodSelect.id === 'change_return_method'
      ? document.getElementById('change_return_account')
      : (paymentRow.querySelector('select.account-dropdown')
        || paymentRow.querySelector('select[name$="[account_id]"]'));
    if (!accountDropdown) return;

    if (onlyIfEmpty && String(accountDropdown.value || '').trim() !== '') return;

    const defaultAccounts = getDefaultPaymentAccounts();
    if (!defaultAccounts) return;

    const methodConfig = defaultAccounts[paymentType];
    const targetAccount = methodConfig && methodConfig.account != null
      ? String(methodConfig.account)
      : '';

    if (targetAccount !== '' && !Array.from(accountDropdown.options).some(function (opt) { return String(opt.value) === targetAccount; })) {
      return;
    }

    if (String(accountDropdown.value || '') !== targetAccount) {
      accountDropdown.value = targetAccount;
      if (window.jQuery) {
        window.jQuery(accountDropdown).val(targetAccount).trigger('change');
      } else {
        accountDropdown.dispatchEvent(new Event('change', { bubbles: true }));
      }
    }
  }

  async function loadCachedPaymentAccounts() {
    try {
      const settings = (await getAllRecords('business_settings'))[0];
      const parsed = parseDefaultPaymentAccounts(settings?.location?.default_payment_accounts);
      if (parsed) {
        cachedDefaultPaymentAccounts = parsed;
        const locEl = document.getElementById('location_id');
        if (locEl && !locEl.getAttribute('data-default_payment_accounts')) {
          locEl.setAttribute('data-default_payment_accounts', JSON.stringify(parsed));
        }
        if (window.jQuery && locEl && !parseDefaultPaymentAccounts(window.jQuery(locEl).data('default_payment_accounts'))) {
          window.jQuery(locEl).data('default_payment_accounts', parsed);
        }
      }
    } catch (error) {
      console.warn('Offline POS: Could not load cached payment accounts', error);
    }
  }

  async function preloadReferenceData() {
    if (isOffline()) return;
    const locationId = document.getElementById('location_id')?.value || null;

    try {
      const response = await fetch('/offline-sync/snapshot?location_id=' + encodeURIComponent(locationId || ''), {
        headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });
      if (!response.ok) return;

      const snapshot = await response.json();
      const updatedAt = snapshot.server_time || new Date().toISOString();

      await putRecord('business_settings', {
        business_id: snapshot.business_id,
        id: snapshot.business_id,
        business: snapshot.business,
        location: snapshot.location,
        tax_rates: snapshot.tax_rates,
        selling_price_groups: snapshot.selling_price_groups,
        invoice_layouts: snapshot.invoice_layouts,
        invoice_layout_details: snapshot.invoice_layout_details,
        invoice_schemes: snapshot.invoice_schemes,
        payment_types: snapshot.payment_types,
        updated_at: updatedAt
      });

      const parsedDefaultAccounts = parseDefaultPaymentAccounts(snapshot.location?.default_payment_accounts);
      if (parsedDefaultAccounts) {
        cachedDefaultPaymentAccounts = parsedDefaultAccounts;
      }

      for (const product of snapshot.products || []) {
        await putRecord('products', {
          ...product,
          id: product.variation_id || product.product_id,
          server_qty_available: Number(product.qty_available || 0),
          updated_at: updatedAt
        });
      }
      for (const customer of snapshot.customers || []) {
        await putRecord('customers', { ...customer, id: customer.id, updated_at: updatedAt });
      }
      await putRecord('sync_metadata', { key: 'last_snapshot', value: updatedAt, updated_at: updatedAt });
      await reconcileLocalStock();
    } catch (error) {
      console.warn('Offline POS: Snapshot preload failed', error);
    }
  }

  async function saveOfflineCartSnapshot() {
    const form = document.getElementById('add_pos_sell_form');
    if (!form) return;

    await putRecord('offline_cart', {
      id: 'current',
      payload: formToObject(form),
      html: document.querySelector('#pos_table tbody')?.innerHTML || '',
      row_count: document.getElementById('product_row_count')?.value || '0',
      updated_at: new Date().toISOString()
    });
    await reconcileLocalStock();
  }

  function getProductLines(payload) {
    if (!payload?.products) return [];
    return Array.isArray(payload.products) ? payload.products : Object.values(payload.products);
  }

  async function reconcileLocalStock() {
    const cachedProducts = await getAllRecords('products');
    const quantities = new Map();
    const addLines = function (payload) {
      getProductLines(payload).forEach(function (line) {
        if (!line?.variation_id) return;
        const variationId = String(line.variation_id);
        quantities.set(variationId, (quantities.get(variationId) || 0) + Number(line.quantity || 0));
      });
    };

    const form = document.getElementById('add_pos_sell_form');
    if (form) addLines(formToObject(form));

    const transactions = await getAllTransactions();
    transactions.filter(function (transaction) {
      return ['pending', 'failed', 'syncing', 'conflict'].includes(transaction.status);
    }).forEach(function (transaction) { addLines(transaction.payload); });

    for (const product of cachedProducts) {
      if (product.enable_stock != 1) continue;
      if (product.server_qty_available === undefined) {
        product.server_qty_available = Number(product.qty_available || 0);
      }
      const variationId = String(product.variation_id || product.id);
      product.qty_available = Math.max(0, Number(product.server_qty_available) - (quantities.get(variationId) || 0));
      await putRecord('products', product);
    }
  }

  function flattenPayload(payload, prefix, result) {
    result = result || {};
    Object.entries(payload || {}).forEach(function ([key, value]) {
      const name = prefix ? prefix + '[' + key + ']' : key;
      if (value && typeof value === 'object' && !Array.isArray(value)) {
        flattenPayload(value, name, result);
      } else if (Array.isArray(value)) {
        value.forEach(function (item, index) {
          flattenPayload(item, name + '[' + index + ']', result);
        });
      } else {
        result[name] = value;
      }
    });
    return result;
  }

  async function restoreOfflineDraft(draft) {
    if (!draft?.payload) return;
    const form = document.getElementById('add_pos_sell_form');
    if (!form) return;

    const values = flattenPayload(draft.payload);
    Array.from(form.elements).forEach(function (element) {
      if (!element.name || !(element.name in values)) return;
      if (element.type === 'checkbox' || element.type === 'radio') {
        element.checked = String(values[element.name]) === '1' || String(values[element.name]) === String(element.value);
      } else {
        element.value = values[element.name];
      }
    });

    await restoreOfflineCart();
  }

  async function restoreOfflineCart() {
    if (!navigator.onLine) {
      const cart = await getRecord('offline_cart', 'current').catch(function () { return null; });
      if (cart && cart.html) {
        const tbody = document.querySelector('#pos_table tbody');
        if (tbody) tbody.innerHTML = cart.html;
        const rowCount = document.getElementById('product_row_count');
        if (rowCount) rowCount.value = cart.row_count || String(tbody?.querySelectorAll('tr.product_row').length || 0);
        if (typeof pos_total_row === 'function') pos_total_row();
      }
    }
  }

  function injectOfflineUIStyles() {
    if (document.getElementById('offline-pos-ui-styles')) return;
    const style = document.createElement('style');
    style.id = 'offline-pos-ui-styles';
    style.textContent = ''
      + '#offline-pos-banner{position:relative;z-index:20;width:100%;padding:8px 16px;display:none;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;border-bottom:1px solid #e2e8f0;font-size:13px;box-shadow:0 1px 3px rgba(15,23,42,.05);transition:background .2s,border-color .2s;}'
      + '#offline-pos-banner.is-online{background:linear-gradient(90deg,#f0fdf4 0%,#f8fafc 45%,#f8fafc 100%);border-bottom-color:#bbf7d0;color:#1e293b;}'
      + '#offline-pos-banner.is-offline{background:linear-gradient(90deg,#fff1f2 0%,#fef2f2 60%,#fff7ed 100%);border-bottom-color:#fecdd3;color:#881337;}'
      + '#offline-pos-banner.is-syncing{background:linear-gradient(90deg,#eff6ff 0%,#f8fafc 60%,#eff6ff 100%);border-bottom-color:#bfdbfe;color:#1e3a8a;}'
      + '.opb-left{display:flex;align-items:center;gap:10px;flex-wrap:wrap;min-width:0;}'
      + '.opb-conn-badge{display:inline-flex;align-items:center;gap:6px;padding:4px 11px;border-radius:999px;font-size:12px;font-weight:700;letter-spacing:.01em;white-space:nowrap;}'
      + '.opb-conn-badge.is-online{background:#dcfce7;color:#166534;border:1px solid #86efac;}'
      + '.opb-conn-badge.is-offline{background:#fee2e2;color:#991b1b;border:1px solid #fca5a5;}'
      + '.opb-conn-badge.is-syncing{background:#dbeafe;color:#1e40af;border:1px solid #93c5fd;}'
      + '.opb-dot{width:8px;height:8px;border-radius:999px;flex-shrink:0;}'
      + '.opb-dot.is-online{background:#16a34a;box-shadow:0 0 0 3px rgba(22,163,74,.2);}'
      + '.opb-dot.is-offline{background:#dc2626;box-shadow:0 0 0 3px rgba(220,38,38,.2);animation:opb-pulse 1.8s ease-in-out infinite;}'
      + '.opb-dot.is-syncing{background:#2563eb;box-shadow:0 0 0 3px rgba(37,99,235,.2);animation:opb-pulse 1s ease-in-out infinite;}'
      + '@keyframes opb-pulse{0%,100%{transform:scale(1);opacity:1;}50%{transform:scale(1.25);opacity:.7;}}'
      + '.opb-status-text{font-size:12.5px;font-weight:500;color:inherit;}'
      + '.opb-counters{display:inline-flex;align-items:center;gap:6px;flex-wrap:wrap;}'
      + '.opb-pill{display:inline-flex;align-items:center;gap:5px;padding:2px 9px;border-radius:999px;font-size:11.5px;font-weight:700;white-space:nowrap;}'
      + '.opb-pill-pending{background:#e2e8f0;color:#334155;border:1px solid #cbd5e1;}'
      + '.opb-pill-failed{background:#fef3c7;color:#92400e;border:1px solid #fcd34d;}'
      + '.opb-actions{display:flex;align-items:center;gap:8px;flex-shrink:0;flex-wrap:wrap;}'
      + '.opb-btn{display:inline-flex;align-items:center;gap:6px;font-size:12px;font-weight:600;padding:6px 13px;border-radius:8px;border:1px solid transparent;cursor:pointer;line-height:1.2;transition:transform .1s,background .15s,box-shadow .15s,opacity .15s;white-space:nowrap;}'
      + '.opb-btn:active:not(:disabled){transform:translateY(1px);}'
      + '.opb-btn:disabled{opacity:.6;cursor:not-allowed;}'
      + '.opb-btn-primary{background:linear-gradient(135deg,#2563eb 0%,#1d4ed8 100%);color:#fff;box-shadow:0 1px 2px rgba(29,78,216,.3);}'
      + '.opb-btn-primary:hover:not(:disabled){background:linear-gradient(135deg,#1d4ed8 0%,#1e40af 100%);box-shadow:0 2px 6px rgba(29,78,216,.35);}'
      + '.opb-btn-secondary{background:#fff;color:#1e293b;border-color:#cbd5e1;box-shadow:0 1px 2px rgba(15,23,42,.05);}'
      + '.opb-btn-secondary:hover:not(:disabled){background:#f8fafc;border-color:#94a3b8;}'
      + '.opb-btn-alert-dot{width:7px;height:7px;border-radius:999px;background:#ef4444;display:none;}'
      + '.opb-btn-alert-dot.is-visible{display:inline-block;}'
      + '#offline-sale-saved-dialog{position:fixed;z-index:10001;inset:0;background:rgba(15,23,42,.52);backdrop-filter:blur(3px);display:none;align-items:center;justify-content:center;padding:16px;}'
      + '#offline-sale-saved-dialog .oss-card{width:min(450px,100%);background:#fff;border-radius:16px;overflow:hidden;box-shadow:0 24px 60px rgba(15,23,42,.3);border:1px solid #e2e8f0;animation:oss-pop .18s ease-out;}'
      + '@keyframes oss-pop{from{opacity:0;transform:scale(.96) translateY(6px);}to{opacity:1;transform:scale(1) translateY(0);}}'
      + '#offline-sale-saved-dialog .oss-hero{padding:22px 24px 16px;text-align:center;background:linear-gradient(180deg,#f0fdf4 0%,#ffffff 100%);}'
      + '#offline-sale-saved-dialog .oss-icon{width:56px;height:56px;border-radius:999px;margin:0 auto 12px;background:linear-gradient(135deg,#22c55e 0%,#16a34a 100%);color:#fff;display:flex;align-items:center;justify-content:center;font-size:24px;box-shadow:0 8px 20px rgba(22,163,74,.28);}'
      + '#offline-sale-saved-dialog .oss-title{margin:0;font-size:18px;font-weight:700;color:#0f172a;}'
      + '#offline-sale-saved-dialog .oss-sub{margin:6px 0 0;font-size:13px;color:#64748b;line-height:1.4;}'
      + '#offline-sale-saved-dialog .oss-meta{margin:4px 20px 18px;padding:12px 14px;border-radius:10px;background:#f8fafc;border:1px solid #e2e8f0;display:flex;flex-direction:column;gap:8px;}'
      + '#offline-sale-saved-dialog .oss-row{display:flex;justify-content:space-between;align-items:center;gap:10px;font-size:12.5px;}'
      + '#offline-sale-saved-dialog .oss-lbl{color:#64748b;font-weight:600;}'
      + '#offline-sale-saved-dialog .oss-val{color:#0f172a;font-weight:700;text-align:right;word-break:break-all;}'
      + '#offline-sale-saved-dialog .oss-id{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:11.5px;background:#e2e8f0;padding:2px 8px;border-radius:6px;color:#1e293b;}'
      + '#offline-sale-saved-dialog .oss-footer{display:flex;justify-content:flex-end;align-items:center;gap:8px;flex-wrap:wrap;padding:14px 20px;border-top:1px solid #e2e8f0;background:#f8fafc;}'
      + '@media (max-width:600px){#offline-pos-banner{padding:8px 12px;}.opb-actions{width:100%;justify-content:flex-end;}}';
    document.head.appendChild(style);
  }

  function ensureBanner() {
    injectOfflineUIStyles();
    if (document.getElementById('offline-pos-banner')) return;
    const banner = document.createElement('div');
    banner.id = 'offline-pos-banner';
    banner.setAttribute('role', 'region');
    banner.setAttribute('aria-label', 'Offline POS status');
    banner.innerHTML = ''
      + '<div class="opb-left">'
      + '  <span id="offline-pos-badge" class="opb-conn-badge is-online"><span id="offline-pos-dot" class="opb-dot is-online"></span><span id="offline-pos-badge-label">Online</span></span>'
      + '  <span id="offline-pos-status" class="opb-status-text" role="status" aria-live="polite">POS is connected</span>'
      + '  <span id="offline-pos-counters" class="opb-counters"></span>'
      + '</div>'
      + '<div class="opb-actions">'
      + '  <button type="button" id="offline-pos-continue" class="opb-btn opb-btn-secondary" style="display:none"><i class="fa fa-arrow-right"></i> POS Create</button>'
      + '  <button type="button" id="offline-pos-sync" class="opb-btn opb-btn-primary"><i class="fa fa-refresh"></i> <span>Sync now</span></button>'
      + '  <button type="button" id="offline-pos-details" class="opb-btn opb-btn-secondary" aria-label="Open sync details"><i class="fa fa-list-ul"></i> <span>Details</span><span id="offline-pos-details-dot" class="opb-btn-alert-dot"></span></button>'
      + '</div>';

    const form = document.getElementById('add_pos_sell_form');
    const scrollContainer = document.getElementById('scrollable-container');
    if (form?.parentNode) form.parentNode.insertBefore(banner, form);
    else if (scrollContainer?.parentNode) scrollContainer.parentNode.insertBefore(banner, scrollContainer);
    else document.body.insertBefore(banner, document.body.firstChild);

    document.getElementById('offline-pos-sync').addEventListener('click', function () {
      if (isOffline()) {
        notifyConnectivity(false, true);
        return;
      }
      const button = this;
      button.disabled = true;
      button.innerHTML = '<i class="fa fa-spinner fa-spin"></i> <span>Syncing...</span>';
      preloadReferenceData().finally(function () {
        syncPending().finally(function () {
          button.disabled = false;
          button.innerHTML = '<i class="fa fa-refresh"></i> <span>Sync now</span>';
          updateBanner();
        });
      });
    });
    document.getElementById('offline-pos-details').addEventListener('click', function () {
      showSyncModal();
    });
    document.getElementById('offline-pos-continue').addEventListener('click', function () {
      window.location.href = '/pos/create';
    });
  }

  async function resetTransactionForRetry(id) {
    const db = await openDB();
    return new Promise(function (resolve, reject) {
      const tx = db.transaction(STORE, 'readwrite');
      const store = tx.objectStore(STORE);
      const request = store.get(id);
      request.onsuccess = function () {
        if (!request.result) {
          resolve(false);
          return;
        }
        request.result.status = 'pending';
        request.result.retryable = true;
        request.result.last_sync_error = null;
        request.result.updated_at = new Date().toISOString();
        store.put(request.result);
      };
      tx.oncomplete = function () { resolve(true); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function resetFailedTransactionsForRetry() {
    const db = await openDB();
    return new Promise(function (resolve, reject) {
      const tx = db.transaction(STORE, 'readwrite');
      const store = tx.objectStore(STORE);
      const index = store.index('status');
      const request = index.openCursor();
      let resetCount = 0;

      request.onsuccess = function () {
        const cursor = request.result;
        if (!cursor) return;
        const transaction = cursor.value;
        if (transaction.status === 'failed' || transaction.status === 'syncing') {
          transaction.status = 'pending';
          transaction.retryable = true;
          transaction.last_sync_error = null;
          transaction.updated_at = new Date().toISOString();
          cursor.update(transaction);
          resetCount++;
        }
        cursor.continue();
      };
      tx.oncomplete = function () { resolve(resetCount); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function resetProductForRetry(id) {
    const mutation = await getRecord(PRODUCT_STORE, id);
    if (!mutation) return false;
    mutation.status = 'pending';
    mutation.retryable = true;
    mutation.last_sync_error = null;
    mutation.updated_at = new Date().toISOString();
    await putRecord(PRODUCT_STORE, mutation);
    return true;
  }

  async function resetFailedContactsForRetry() {
    const mutations = await getAllRecords('offline_contacts');
    let resetCount = 0;
    for (const mutation of mutations) {
      if (mutation.status === 'failed' || mutation.status === 'syncing') {
        mutation.status = 'pending';
        mutation.retryable = true;
        mutation.last_sync_error = null;
        mutation.updated_at = new Date().toISOString();
        await putRecord('offline_contacts', mutation);
        resetCount++;
      }
    }
    return resetCount;
  }

  async function resetFailedProductsForRetry() {
    const mutations = await getAllRecords(PRODUCT_STORE);
    let resetCount = 0;
    for (const mutation of mutations) {
      if (mutation.status === 'failed' || mutation.status === 'syncing') {
        mutation.status = 'pending';
        mutation.retryable = true;
        mutation.last_sync_error = null;
        mutation.updated_at = new Date().toISOString();
        await putRecord(PRODUCT_STORE, mutation);
        resetCount++;
      }
    }
    return resetCount;
  }

  function getContactDisplayName(contact, fallback) {
    if (!contact) return fallback || 'Unknown customer';
    return [contact.prefix, contact.first_name, contact.middle_name, contact.last_name]
      .filter(Boolean).join(' ').trim()
      || contact.name
      || contact.supplier_business_name
      || fallback
      || 'Unknown customer';
  }

  async function getUnsyncedSaleDependencies(transaction, preloaded) {
    const payload = transaction?.payload || {};
    const contactMutations = preloaded?.contactMutations || await getAllRecords('offline_contacts');
    const productMutations = preloaded?.productMutations || await getAllRecords(PRODUCT_STORE);
    const cachedCustomers = preloaded?.customers || await getAllRecords('customers');
    const cachedProducts = preloaded?.cachedProducts || await getAllRecords('products');

    let missingCustomer = null;
    const contactId = String(payload.contact_id || '');
    if (contactId.startsWith('local-')) {
      const mutation = contactMutations.find(function (m) {
        return String(m.local_contact_id) === contactId && m.action === 'create';
      });
      if (!mutation || mutation.status !== 'synced' || !mutation.server_contact_id) {
        const cached = cachedCustomers.find(function (c) { return String(c.id) === contactId; });
        const name = getContactDisplayName(mutation?.contact || cached, 'Offline Customer');
        missingCustomer = {
          name: name,
          status: mutation?.status || 'pending',
          error: mutation?.last_sync_error || null
        };
      }
    }

    const lines = getProductLines(payload);
    const missingProducts = [];
    const seen = new Set();
    lines.forEach(function (line) {
      const varId = String(line?.variation_id || '');
      const prodId = String(line?.product_id || '');
      if (!varId.startsWith('local-') && !prodId.startsWith('local-')) return;
      const key = varId || prodId;
      if (seen.has(key)) return;
      seen.add(key);

      const mutation = productMutations.find(function (m) {
        return (varId && String(m.local_variation_id) === varId)
          || (prodId && String(m.local_product_id) === prodId);
      });
      if (!mutation || mutation.status !== 'synced' || !mutation.server_variation_id) {
        const cached = cachedProducts.find(function (p) {
          return (varId && String(p.variation_id || p.id) === varId)
            || (prodId && String(p.product_id || '') === prodId);
        });
        missingProducts.push({
          name: mutation?.product?.name || cached?.name || line.product_name || line.name || 'Offline Product',
          status: mutation?.status || 'pending',
          error: mutation?.last_sync_error || null
        });
      }
    });

    const parts = [];
    if (missingCustomer) parts.push('customer "' + missingCustomer.name + '"');
    if (missingProducts.length) {
      const productList = missingProducts.map(function (p) { return '"' + p.name + '"'; }).join(', ');
      parts.push((missingProducts.length > 1 ? 'products ' : 'product ') + productList);
    }

    return {
      customer: missingCustomer,
      products: missingProducts,
      hasMissing: Boolean(missingCustomer || missingProducts.length),
      message: parts.length
        ? 'Please sync ' + parts.join(' and ') + ' first before retrying this sale.'
        : null
    };
  }

  let activeSyncTab = 'customers';

  function injectSyncModalStyles() {
    if (document.getElementById('offline-sync-modal-styles')) return;
    const style = document.createElement('style');
    style.id = 'offline-sync-modal-styles';
    style.textContent = ''
      + '#offline-sync-modal{display:none;position:fixed;z-index:10000;inset:0;background:rgba(15,23,42,.52);backdrop-filter:blur(3px);align-items:center;justify-content:center;padding:16px;font-family:inherit;}'
      + '#offline-sync-modal .osm-dialog{width:min(820px,100%);max-height:88vh;display:flex;flex-direction:column;background:#fff;border-radius:14px;box-shadow:0 24px 60px rgba(15,23,42,.28);overflow:hidden;border:1px solid #e2e8f0;}'
      + '#offline-sync-modal .osm-header{display:flex;justify-content:space-between;align-items:center;gap:12px;padding:16px 20px;background:linear-gradient(135deg,#0f172a 0%,#1e3a8a 100%);color:#fff;}'
      + '#offline-sync-modal .osm-header-left{display:flex;align-items:center;gap:12px;}'
      + '#offline-sync-modal .osm-header-icon{width:38px;height:38px;border-radius:10px;background:rgba(255,255,255,.16);display:flex;align-items:center;justify-content:center;font-size:17px;}'
      + '#offline-sync-modal .osm-title{font-size:16px;font-weight:700;line-height:1.2;margin:0;}'
      + '#offline-sync-modal .osm-subtitle{font-size:12px;color:rgba(255,255,255,.78);margin:2px 0 0;}'
      + '#offline-sync-modal .osm-close{width:32px;height:32px;border-radius:999px;border:0;background:rgba(255,255,255,.14);color:#fff;font-size:20px;line-height:1;cursor:pointer;display:flex;align-items:center;justify-content:center;transition:background .15s;}'
      + '#offline-sync-modal .osm-close:hover{background:rgba(255,255,255,.26);}'
      + '#offline-sync-modal .osm-stats{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px;padding:14px 20px;background:#f8fafc;border-bottom:1px solid #e2e8f0;}'
      + '#offline-sync-modal .osm-stat{display:flex;align-items:center;gap:10px;padding:10px 12px;border-radius:10px;background:#fff;border:1px solid #e2e8f0;}'
      + '#offline-sync-modal .osm-stat-dot{width:10px;height:10px;border-radius:999px;flex-shrink:0;}'
      + '#offline-sync-modal .osm-stat-val{font-size:18px;font-weight:700;color:#0f172a;line-height:1.1;}'
      + '#offline-sync-modal .osm-stat-lbl{font-size:11px;color:#64748b;text-transform:uppercase;letter-spacing:.04em;font-weight:600;}'
      + '#offline-sync-modal .osm-tabs{display:flex;gap:8px;padding:12px 20px 0;background:#fff;border-bottom:1px solid #e2e8f0;}'
      + '#offline-sync-modal .osm-tab{display:inline-flex;align-items:center;gap:7px;padding:10px 16px;border:0;border-bottom:2px solid transparent;background:transparent;color:#64748b;font-size:13px;font-weight:600;cursor:pointer;transition:color .15s,border-color .15s,background .15s;border-radius:8px 8px 0 0;}'
      + '#offline-sync-modal .osm-tab:hover{color:#1e3a8a;background:#f1f5f9;}'
      + '#offline-sync-modal .osm-tab.is-active{color:#1d4ed8;border-bottom-color:#2563eb;background:#eff6ff;}'
      + '#offline-sync-modal .osm-tab-count{font-size:11px;font-weight:700;padding:1px 7px;border-radius:999px;background:#e2e8f0;color:#334155;}'
      + '#offline-sync-modal .osm-tab.is-active .osm-tab-count{background:#dbeafe;color:#1d4ed8;}'
      + '#offline-sync-modal .osm-tab-alert{width:8px;height:8px;border-radius:999px;background:#ef4444;display:none;}'
      + '#offline-sync-modal .osm-tab-alert.is-visible{display:inline-block;}'
      + '#offline-sync-modal .osm-body{padding:14px 20px;overflow:auto;flex:1;min-height:220px;background:#f1f5f9;}'
      + '#offline-sync-modal .osm-card{background:#fff;border:1px solid #e2e8f0;border-left:4px solid #cbd5e1;border-radius:10px;padding:14px 16px;margin-bottom:10px;box-shadow:0 1px 2px rgba(15,23,42,.04);}'
      + '#offline-sync-modal .osm-card.status-synced{border-left-color:#16a34a;}'
      + '#offline-sync-modal .osm-card.status-syncing{border-left-color:#2563eb;}'
      + '#offline-sync-modal .osm-card.status-failed{border-left-color:#d97706;}'
      + '#offline-sync-modal .osm-card.status-conflict{border-left-color:#dc2626;}'
      + '#offline-sync-modal .osm-card.status-pending{border-left-color:#64748b;}'
      + '#offline-sync-modal .osm-card-head{display:flex;justify-content:space-between;align-items:flex-start;gap:12px;flex-wrap:wrap;}'
      + '#offline-sync-modal .osm-card-title{font-size:14px;font-weight:700;color:#0f172a;word-break:break-word;}'
      + '#offline-sync-modal .osm-chips{display:flex;flex-wrap:wrap;gap:6px;margin-top:6px;}'
      + '#offline-sync-modal .osm-chip{display:inline-flex;align-items:center;gap:4px;font-size:11px;color:#475569;background:#f1f5f9;border:1px solid #e2e8f0;padding:2px 8px;border-radius:999px;}'
      + '#offline-sync-modal .osm-badge{display:inline-flex;align-items:center;gap:5px;font-size:11px;font-weight:700;padding:3px 10px;border-radius:999px;white-space:nowrap;}'
      + '#offline-sync-modal .osm-callout{margin-top:10px;padding:9px 12px;border-radius:8px;font-size:12px;display:flex;align-items:flex-start;gap:8px;white-space:pre-wrap;word-break:break-word;}'
      + '#offline-sync-modal .osm-callout-error{background:#fef2f2;border:1px solid #fecaca;color:#991b1b;}'
      + '#offline-sync-modal .osm-callout-warn{background:#fffbeb;border:1px solid #fde68a;color:#92400e;}'
      + '#offline-sync-modal .osm-actions{display:flex;flex-wrap:wrap;gap:7px;margin-top:12px;}'
      + '#offline-sync-modal .osm-btn{display:inline-flex;align-items:center;gap:5px;font-size:12px;font-weight:600;padding:5px 11px;border-radius:7px;border:1px solid transparent;cursor:pointer;transition:opacity .15s,background .15s;}'
      + '#offline-sync-modal .osm-btn:disabled{opacity:.55;cursor:not-allowed;}'
      + '#offline-sync-modal .osm-btn-primary{background:#2563eb;color:#fff;}'
      + '#offline-sync-modal .osm-btn-primary:hover:not(:disabled){background:#1d4ed8;}'
      + '#offline-sync-modal .osm-btn-success{background:#16a34a;color:#fff;}'
      + '#offline-sync-modal .osm-btn-success:hover:not(:disabled){background:#15803d;}'
      + '#offline-sync-modal .osm-btn-warning{background:#f59e0b;color:#fff;}'
      + '#offline-sync-modal .osm-btn-warning:hover:not(:disabled){background:#d97706;}'
      + '#offline-sync-modal .osm-btn-danger{background:#fff;color:#dc2626;border-color:#fecaca;}'
      + '#offline-sync-modal .osm-btn-danger:hover:not(:disabled){background:#fef2f2;}'
      + '#offline-sync-modal .osm-btn-ghost{background:#fff;color:#334155;border-color:#cbd5e1;}'
      + '#offline-sync-modal .osm-btn-ghost:hover:not(:disabled){background:#f8fafc;}'
      + '#offline-sync-modal .osm-empty{display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;padding:42px 16px;color:#64748b;}'
      + '#offline-sync-modal .osm-empty-icon{width:52px;height:52px;border-radius:999px;background:#e2e8f0;color:#64748b;display:flex;align-items:center;justify-content:center;font-size:22px;margin-bottom:10px;}'
      + '#offline-sync-modal .osm-footer{display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;padding:12px 20px;border-top:1px solid #e2e8f0;background:#fff;}'
      + '#offline-sync-modal .osm-order-note{font-size:11px;color:#64748b;display:flex;align-items:center;gap:5px;}'
      + '@media (max-width:600px){#offline-sync-modal .osm-stats{grid-template-columns:repeat(2,minmax(0,1fr));}#offline-sync-modal .osm-tabs{padding:10px 12px 0;gap:4px;}#offline-sync-modal .osm-tab{padding:8px 10px;font-size:12px;}}';
    document.head.appendChild(style);
  }

  function statusBadgeStyle(status) {
    if (status === 'synced') return 'background:#dcfce7;color:#166534;';
    if (status === 'syncing') return 'background:#dbeafe;color:#1e40af;';
    if (status === 'conflict') return 'background:#fee2e2;color:#991b1b;';
    if (status === 'failed') return 'background:#fef3c7;color:#92400e;';
    return 'background:#e2e8f0;color:#334155;';
  }

  function statusIcon(status) {
    if (status === 'synced') return 'fa-check-circle';
    if (status === 'syncing') return 'fa-spinner fa-spin';
    if (status === 'conflict') return 'fa-ban';
    if (status === 'failed') return 'fa-exclamation-triangle';
    return 'fa-clock-o';
  }

  function statusLabel(status) {
    if (status === 'synced') return 'Synced';
    if (status === 'syncing') return 'Syncing';
    if (status === 'conflict') return 'Conflict';
    if (status === 'failed') return 'Failed';
    return 'Pending';
  }

  async function clearSyncedRecords() {
    const counts = { contacts: 0, products: 0, sales: 0 };
    const stores = [
      { name: 'offline_contacts', key: 'contacts' },
      { name: PRODUCT_STORE, key: 'products' },
      { name: STORE, key: 'sales' }
    ];
    for (const entry of stores) {
      const records = await getAllRecords(entry.name);
      for (const record of records) {
        if (record.status === 'synced') {
          await deleteRecord(entry.name, record.id);
          counts[entry.key]++;
        }
      }
    }
    return { ...counts, total: counts.contacts + counts.products + counts.sales };
  }

  function ensureSyncModal() {
    injectSyncModalStyles();
    if (document.getElementById('offline-sync-modal')) return;
    const overlay = document.createElement('div');
    overlay.id = 'offline-sync-modal';
    overlay.innerHTML = ''
      + '<div class="osm-dialog" role="dialog" aria-modal="true" aria-label="Offline Sync Details">'
      + '  <div class="osm-header">'
      + '    <div class="osm-header-left">'
      + '      <div class="osm-header-icon"><i class="fa fa-cloud-upload"></i></div>'
      + '      <div>'
      + '        <h3 class="osm-title">Offline Sync Center</h3>'
      + '        <p class="osm-subtitle">Manage queued customers, products, and sales on this device</p>'
      + '      </div>'
      + '    </div>'
      + '    <button type="button" id="offline-sync-close" class="osm-close" aria-label="Close">&times;</button>'
      + '  </div>'
      + '  <div id="offline-sync-summary" class="osm-stats">'
      + '    <div class="osm-stat"><span class="osm-stat-dot" style="background:#64748b"></span><div><div id="osm-count-pending" class="osm-stat-val">0</div><div class="osm-stat-lbl">Pending</div></div></div>'
      + '    <div class="osm-stat"><span class="osm-stat-dot" style="background:#d97706"></span><div><div id="osm-count-failed" class="osm-stat-val">0</div><div class="osm-stat-lbl">Failed</div></div></div>'
      + '    <div class="osm-stat"><span class="osm-stat-dot" style="background:#dc2626"></span><div><div id="osm-count-conflict" class="osm-stat-val">0</div><div class="osm-stat-lbl">Conflict</div></div></div>'
      + '    <div class="osm-stat"><span class="osm-stat-dot" style="background:#16a34a"></span><div><div id="osm-count-synced" class="osm-stat-val">0</div><div class="osm-stat-lbl">Synced</div></div></div>'
      + '  </div>'
      + '  <div id="offline-sync-tabs" class="osm-tabs" role="tablist">'
      + '    <button type="button" role="tab" data-sync-tab="customers" class="osm-tab offline-sync-tab"><i class="fa fa-user"></i> Customers <span id="offline-tab-count-customers" class="osm-tab-count">0</span><span id="offline-tab-alert-customers" class="osm-tab-alert" title="Needs attention"></span></button>'
      + '    <button type="button" role="tab" data-sync-tab="products" class="osm-tab offline-sync-tab"><i class="fa fa-cube"></i> Products <span id="offline-tab-count-products" class="osm-tab-count">0</span><span id="offline-tab-alert-products" class="osm-tab-alert" title="Needs attention"></span></button>'
      + '    <button type="button" role="tab" data-sync-tab="sales" class="osm-tab offline-sync-tab"><i class="fa fa-shopping-cart"></i> Sales <span id="offline-tab-count-sales" class="osm-tab-count">0</span><span id="offline-tab-alert-sales" class="osm-tab-alert" title="Needs attention"></span></button>'
      + '  </div>'
      + '  <div id="offline-sync-list" class="osm-body"></div>'
      + '  <div class="osm-footer">'
      + '    <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap">'
      + '      <button type="button" id="offline-sync-clear-synced" class="osm-btn osm-btn-danger"><i class="fa fa-trash"></i> Clear Synced</button>'
      + '      <span class="osm-order-note"><i class="fa fa-info-circle"></i> Order: Customers &rarr; Products &rarr; Sales</span>'
      + '    </div>'
      + '    <button type="button" id="offline-sync-retry" class="osm-btn osm-btn-primary"><i class="fa fa-refresh"></i> Retry Failed</button>'
      + '  </div>'
      + '</div>';
    document.body.appendChild(overlay);

    overlay.addEventListener('click', function (event) {
      if (event.target === overlay) overlay.style.display = 'none';
    });
    document.getElementById('offline-sync-close').addEventListener('click', function () {
      overlay.style.display = 'none';
    });
    overlay.querySelectorAll('.offline-sync-tab').forEach(function (tabBtn) {
      tabBtn.addEventListener('click', function () {
        activeSyncTab = tabBtn.dataset.syncTab;
        showSyncModal(activeSyncTab);
      });
    });
    document.getElementById('offline-sync-clear-synced').addEventListener('click', async function () {
      const button = this;
      button.disabled = true;
      try {
        const cleared = await clearSyncedRecords();
        if (window.toastr) {
          if (cleared.total > 0) toastr.success('Cleared ' + cleared.total + ' synced record(s) from IndexedDB.');
          else toastr.info('No synced records to clear.');
        }
        await showSyncModal(activeSyncTab);
        updateBanner();
      } catch (error) {
        console.error('Offline POS: Could not clear synced records', error);
        if (window.toastr) toastr.error('Could not clear synced records.');
      } finally {
        button.disabled = false;
      }
    });
    document.getElementById('offline-sync-retry').addEventListener('click', async function () {
      if (isOffline()) {
        notifyConnectivity(false, true);
        return;
      }
      const button = this;
      button.disabled = true;
      button.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Retrying...';
      try {
        await resetFailedContactsForRetry();
        await resetFailedProductsForRetry();
        await resetFailedTransactionsForRetry();
        await syncPending();
        await showSyncModal(activeSyncTab);
        updateBanner();
      } catch (error) {
        console.error('Offline POS: Could not retry sync', error);
        if (window.toastr) toastr.error('Could not retry the offline queue.');
      } finally {
        button.disabled = false;
        button.innerHTML = '<i class="fa fa-refresh"></i> Retry Failed';
      }
    });
  }

  function appendSyncCard(container, config) {
    const status = config.status || 'pending';
    const card = document.createElement('div');
    card.className = 'osm-card status-' + status;

    const header = document.createElement('div');
    header.className = 'osm-card-head';

    const info = document.createElement('div');
    info.style.cssText = 'min-width:0;flex:1;';
    const title = document.createElement('div');
    title.className = 'osm-card-title';
    title.textContent = config.title;
    info.appendChild(title);

    if (config.chips && config.chips.length) {
      const chipsWrap = document.createElement('div');
      chipsWrap.className = 'osm-chips';
      config.chips.forEach(function (chipData) {
        const chip = document.createElement('span');
        chip.className = 'osm-chip';
        if (chipData.icon) {
          const ic = document.createElement('i');
          ic.className = 'fa ' + chipData.icon;
          chip.appendChild(ic);
        }
        chip.appendChild(document.createTextNode(chipData.text));
        chipsWrap.appendChild(chip);
      });
      info.appendChild(chipsWrap);
    }

    const badge = document.createElement('span');
    badge.className = 'osm-badge';
    badge.style.cssText = statusBadgeStyle(status);
    const badgeIcon = document.createElement('i');
    badgeIcon.className = 'fa ' + statusIcon(status);
    badge.appendChild(badgeIcon);
    badge.appendChild(document.createTextNode(' ' + statusLabel(status)));

    header.appendChild(info);
    header.appendChild(badge);
    card.appendChild(header);

    if (config.warning) {
      const warnBox = document.createElement('div');
      warnBox.className = 'osm-callout osm-callout-warn';
      const ic = document.createElement('i');
      ic.className = 'fa fa-link';
      ic.style.marginTop = '2px';
      const text = document.createElement('span');
      text.textContent = config.warning;
      warnBox.appendChild(ic);
      warnBox.appendChild(text);
      card.appendChild(warnBox);
    }

    if (config.error) {
      const errorBox = document.createElement('div');
      errorBox.className = 'osm-callout osm-callout-error';
      const ic = document.createElement('i');
      ic.className = 'fa fa-exclamation-circle';
      ic.style.marginTop = '2px';
      const text = document.createElement('span');
      text.textContent = config.error;
      errorBox.appendChild(ic);
      errorBox.appendChild(text);
      card.appendChild(errorBox);
    }

    if (config.actions && config.actions.length) {
      const actionsRow = document.createElement('div');
      actionsRow.className = 'osm-actions';
      config.actions.forEach(function (action) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'osm-btn ' + (action.variant || 'osm-btn-ghost');
        if (action.icon) {
          const ic = document.createElement('i');
          ic.className = 'fa ' + action.icon;
          btn.appendChild(ic);
        }
        btn.appendChild(document.createTextNode(' ' + action.label));
        btn.addEventListener('click', function () { action.onClick(btn); });
        actionsRow.appendChild(btn);
      });
      card.appendChild(actionsRow);
    }

    container.appendChild(card);
  }

  async function showSyncModal(tab) {
    ensureSyncModal();
    if (tab && ['customers', 'products', 'sales'].includes(tab)) {
      activeSyncTab = tab;
    }

    const results = await Promise.all([
      getAllRecords('offline_contacts'),
      getAllRecords(PRODUCT_STORE),
      getAllTransactions(),
      getAllRecords('customers'),
      getAllRecords('products')
    ]);
    const sortNewest = function (a, b) {
      return new Date(b.updated_at || b.created_at || 0) - new Date(a.updated_at || a.created_at || 0);
    };
    const contactMutations = results[0].sort(sortNewest);
    const productMutations = results[1].sort(sortNewest);
    const transactions = results[2].sort(sortNewest);
    const customers = results[3];
    const cachedProducts = results[4];

    const allItems = contactMutations.concat(productMutations, transactions);
    const pendingTotal = allItems.filter(function (i) { return i.status === 'pending' || i.status === 'syncing'; }).length;
    const failedTotal = allItems.filter(function (i) { return i.status === 'failed'; }).length;
    const conflictTotal = allItems.filter(function (i) { return i.status === 'conflict'; }).length;
    const syncedTotal = allItems.filter(function (i) { return i.status === 'synced'; }).length;

    document.getElementById('osm-count-pending').textContent = String(pendingTotal);
    document.getElementById('osm-count-failed').textContent = String(failedTotal);
    document.getElementById('osm-count-conflict').textContent = String(conflictTotal);
    document.getElementById('osm-count-synced').textContent = String(syncedTotal);

    const clearBtn = document.getElementById('offline-sync-clear-synced');
    if (clearBtn) {
      clearBtn.disabled = syncedTotal === 0;
      clearBtn.innerHTML = '<i class="fa fa-trash"></i> Clear Synced' + (syncedTotal ? ' (' + syncedTotal + ')' : '');
    }

    document.getElementById('offline-tab-count-customers').textContent = String(contactMutations.length);
    document.getElementById('offline-tab-count-products').textContent = String(productMutations.length);
    document.getElementById('offline-tab-count-sales').textContent = String(transactions.length);

    const hasProblem = function (arr) {
      return arr.some(function (item) { return item.status === 'failed' || item.status === 'conflict'; });
    };
    document.getElementById('offline-tab-alert-customers').classList.toggle('is-visible', hasProblem(contactMutations));
    document.getElementById('offline-tab-alert-products').classList.toggle('is-visible', hasProblem(productMutations));
    document.getElementById('offline-tab-alert-sales').classList.toggle('is-visible', hasProblem(transactions));

    document.querySelectorAll('.offline-sync-tab').forEach(function (tabBtn) {
      const isActive = tabBtn.dataset.syncTab === activeSyncTab;
      tabBtn.setAttribute('aria-selected', isActive ? 'true' : 'false');
      tabBtn.classList.toggle('is-active', isActive);
    });

    const list = document.getElementById('offline-sync-list');
    list.innerHTML = '';

    const showEmpty = function (icon, titleText, subText) {
      const empty = document.createElement('div');
      empty.className = 'osm-empty';
      empty.innerHTML = '<div class="osm-empty-icon"><i class="fa ' + icon + '"></i></div>'
        + '<div style="font-weight:700;color:#334155;font-size:14px">' + titleText + '</div>'
        + '<div style="font-size:12px;margin-top:4px">' + subText + '</div>';
      list.appendChild(empty);
    };

    if (activeSyncTab === 'customers') {
      if (!contactMutations.length) {
        showEmpty('fa-user', 'No offline customers', 'Customers added or edited offline will appear here.');
      } else {
        contactMutations.forEach(function (mutation) {
          const contact = mutation.contact || {};
          const name = getContactDisplayName(contact, mutation.local_contact_id);
          const timeStr = mutation.synced_at || mutation.updated_at || mutation.created_at;
          const chips = [{ icon: 'fa-tag', text: mutation.action || 'create' }];
          if (contact.mobile) chips.push({ icon: 'fa-phone', text: contact.mobile });
          if (mutation.server_contact_id) chips.push({ icon: 'fa-hashtag', text: 'Server ID: ' + mutation.server_contact_id });
          if (timeStr) chips.push({ icon: 'fa-clock-o', text: new Date(timeStr).toLocaleString() });

          const actions = [];
          if (mutation.status === 'pending' && !isOffline()) {
            actions.push({
              label: 'Sync',
              icon: 'fa-upload',
              variant: 'osm-btn-primary',
              onClick: async function (btn) {
                btn.disabled = true;
                try {
                  await syncPending();
                  await showSyncModal('customers');
                  updateBanner();
                } finally {
                  btn.disabled = false;
                }
              }
            });
          }
          if (mutation.status === 'failed') {
            actions.push({
              label: 'Retry',
              icon: 'fa-refresh',
              variant: 'osm-btn-success',
              onClick: async function (btn) {
                if (isOffline()) { notifyConnectivity(false, true); return; }
                btn.disabled = true;
                try {
                  mutation.status = 'pending';
                  mutation.retryable = true;
                  mutation.last_sync_error = null;
                  mutation.updated_at = new Date().toISOString();
                  await putRecord('offline_contacts', mutation);
                  await syncPending();
                  await showSyncModal('customers');
                  updateBanner();
                } finally {
                  btn.disabled = false;
                }
              }
            });
            actions.push({
              label: 'Fill & Save Manually',
              icon: 'fa-pencil-square-o',
              variant: 'osm-btn-primary',
              onClick: function () {
                openContactMutationEditor(mutation).then(function () {
                  document.getElementById('offline-sync-modal').style.display = 'none';
                }).catch(function (error) {
                  console.error('Offline POS: Could not open customer editor', error);
                  if (window.toastr) toastr.error(error.message || 'Could not open this customer for manual save.');
                });
              }
            });
          }
          if (mutation.status === 'pending' || mutation.status === 'failed') {
            actions.push({
              label: 'Discard',
              icon: 'fa-trash',
              variant: 'osm-btn-danger',
              onClick: async function () {
                await deleteRecord('offline_contacts', mutation.id);
                if (mutation.action === 'create' && mutation.local_contact_id) {
                  await deleteRecord('customers', mutation.local_contact_id);
                }
                await showSyncModal('customers');
                updateBanner();
              }
            });
          }
          appendSyncCard(list, {
            title: name,
            chips: chips,
            status: mutation.status || 'pending',
            error: mutation.last_sync_error,
            actions: actions
          });
        });
      }
    } else if (activeSyncTab === 'products') {
      if (!productMutations.length) {
        showEmpty('fa-cube', 'No offline products', 'Quick-add products created offline will appear here.');
      } else {
        productMutations.forEach(function (mutation) {
          const prod = mutation.product || {};
          const timeStr = mutation.synced_at || mutation.updated_at || mutation.created_at;
          const chips = [{ icon: 'fa-barcode', text: prod.sku ? 'SKU: ' + prod.sku : 'Auto SKU' }];
          if (prod.single_dsp) chips.push({ icon: 'fa-money', text: 'Price: ' + prod.single_dsp });
          if (mutation.server_product_id) chips.push({ icon: 'fa-hashtag', text: 'Server ID: ' + mutation.server_product_id });
          if (timeStr) chips.push({ icon: 'fa-clock-o', text: new Date(timeStr).toLocaleString() });

          const actions = [];
          if (mutation.status === 'pending' && !isOffline()) {
            actions.push({
              label: 'Sync',
              icon: 'fa-upload',
              variant: 'osm-btn-primary',
              onClick: async function (btn) {
                btn.disabled = true;
                try {
                  await syncPending();
                  await showSyncModal('products');
                  updateBanner();
                } finally {
                  btn.disabled = false;
                }
              }
            });
          }
          if (mutation.status === 'failed') {
            actions.push({
              label: 'Retry',
              icon: 'fa-refresh',
              variant: 'osm-btn-success',
              onClick: async function (btn) {
                if (isOffline()) { notifyConnectivity(false, true); return; }
                btn.disabled = true;
                try {
                  await resetProductForRetry(mutation.id);
                  await syncPending();
                  await showSyncModal('products');
                  updateBanner();
                } catch (error) {
                  console.error('Offline POS: Could not retry product', error);
                  if (window.toastr) toastr.error(error.message || 'Could not retry this offline product.');
                } finally {
                  btn.disabled = false;
                }
              }
            });
            actions.push({
              label: 'Fill & Save Manually',
              icon: 'fa-pencil-square-o',
              variant: 'osm-btn-primary',
              onClick: function () {
                openProductMutationEditor(mutation).then(function () {
                  document.getElementById('offline-sync-modal').style.display = 'none';
                }).catch(function (error) {
                  console.error('Offline POS: Could not open product editor', error);
                  if (window.toastr) toastr.error(error.message || 'Could not open this product for manual save.');
                });
              }
            });
          }
          if (mutation.status === 'pending' || mutation.status === 'failed') {
            actions.push({
              label: 'Discard',
              icon: 'fa-trash',
              variant: 'osm-btn-danger',
              onClick: async function () {
                await deleteRecord(PRODUCT_STORE, mutation.id);
                if (mutation.local_variation_id) await deleteRecord('products', mutation.local_variation_id);
                await showSyncModal('products');
                updateBanner();
              }
            });
          }
          appendSyncCard(list, {
            title: prod.name || mutation.local_product_id,
            chips: chips,
            status: mutation.status || 'pending',
            error: mutation.last_sync_error,
            actions: actions
          });
        });
      }
    } else {
      if (!transactions.length) {
        showEmpty('fa-shopping-cart', 'No offline sales', 'Sales saved while offline will appear here.');
      } else {
        const preloaded = { contactMutations, productMutations, customers, cachedProducts };
        for (const transaction of transactions) {
          const lines = getProductLines(transaction.payload);
          const customer = customers.find(function (item) {
            return String(item.id) === String(transaction.payload?.contact_id);
          });
          const itemNames = lines.map(function (line) {
            const cached = cachedProducts.find(function (product) {
              return String(product.variation_id || product.id) === String(line.variation_id || line.product_id);
            });
            return cached?.name || line.product_name || line.name || ('Product ' + (line.product_id || ''));
          });
          const timeStr = transaction.synced_at || transaction.updated_at || transaction.created_at;
          const chips = [
            { icon: 'fa-user', text: customer?.name || customer?.supplier_business_name || 'Walk-in Customer' },
            { icon: 'fa-cubes', text: lines.length + ' item(s)' + (itemNames.length ? ': ' + itemNames.slice(0, 2).join(', ') + (itemNames.length > 2 ? '…' : '') : '') },
            { icon: 'fa-money', text: 'Total: ' + (transaction.payload?.final_total || '0.00') }
          ];
          if (transaction.server_transaction_id) chips.push({ icon: 'fa-hashtag', text: 'Invoice ID: ' + transaction.server_transaction_id });
          if (timeStr) chips.push({ icon: 'fa-clock-o', text: new Date(timeStr).toLocaleString() });

          const deps = transaction.status === 'synced'
            ? { hasMissing: false, customer: null, products: [], message: null }
            : await getUnsyncedSaleDependencies(transaction, preloaded);

          const actions = [];
          const receipt = await getRecord('receipts', transaction.id).catch(function () { return null; });
          if (receipt?.html) {
            actions.push({
              label: 'Print Receipt',
              icon: 'fa-print',
              variant: 'osm-btn-ghost',
              onClick: function () { printOfflineReceipt(receipt.html); }
            });
          }
          if (deps.customer) {
            actions.push({
              label: 'Go to Customers',
              icon: 'fa-user',
              variant: 'osm-btn-warning',
              onClick: function () { showSyncModal('customers'); }
            });
          }
          if (deps.products.length) {
            actions.push({
              label: 'Go to Products',
              icon: 'fa-cube',
              variant: 'osm-btn-warning',
              onClick: function () { showSyncModal('products'); }
            });
          }
          if (transaction.status === 'pending' && !isOffline()) {
            actions.push({
              label: 'Sync',
              icon: 'fa-upload',
              variant: 'osm-btn-primary',
              onClick: async function (btn) {
                if (deps.hasMissing) {
                  transaction.last_sync_error = deps.message;
                  transaction.updated_at = new Date().toISOString();
                  await putTransaction(transaction);
                  if (window.toastr) toastr.warning(deps.message);
                  await showSyncModal('sales');
                  return;
                }
                btn.disabled = true;
                try {
                  await syncPending(transaction.id);
                  await showSyncModal('sales');
                  updateBanner();
                } catch (error) {
                  console.error('Offline POS: Could not sync transaction', error);
                  if (window.toastr) toastr.error(error.message || 'Could not sync this offline sale.');
                } finally {
                  btn.disabled = false;
                }
              }
            });
          }
          if (transaction.status === 'failed' || transaction.status === 'conflict') {
            actions.push({
              label: 'Retry',
              icon: 'fa-refresh',
              variant: 'osm-btn-success',
              onClick: async function (btn) {
                if (isOffline()) { notifyConnectivity(false, true); return; }
                const liveDeps = await getUnsyncedSaleDependencies(transaction);
                if (liveDeps.hasMissing) {
                  transaction.last_sync_error = liveDeps.message;
                  transaction.updated_at = new Date().toISOString();
                  await putTransaction(transaction);
                  if (window.toastr) toastr.warning(liveDeps.message);
                  await showSyncModal('sales');
                  return;
                }
                btn.disabled = true;
                try {
                  await resetTransactionForRetry(transaction.id);
                  await syncPending(transaction.id);
                  await showSyncModal('sales');
                  updateBanner();
                } catch (error) {
                  console.error('Offline POS: Could not retry transaction', error);
                  if (window.toastr) toastr.error(error.message || 'Could not retry this offline sale.');
                } finally {
                  btn.disabled = false;
                }
              }
            });
            actions.push({
              label: 'Fill & Save Manually',
              icon: 'fa-pencil-square-o',
              variant: 'osm-btn-primary',
              onClick: function () {
                openSaleMutationEditor(transaction).then(function () {
                  document.getElementById('offline-sync-modal').style.display = 'none';
                }).catch(function (error) {
                  console.error('Offline POS: Could not load failed sale into POS', error);
                  if (window.toastr) toastr.error(error.message || 'Could not load this sale into POS.');
                });
              }
            });
          }
          if (transaction.status === 'pending' || transaction.status === 'failed' || transaction.status === 'conflict') {
            actions.push({
              label: 'Discard',
              icon: 'fa-trash',
              variant: 'osm-btn-danger',
              onClick: async function () {
                await deleteOfflineTransaction(transaction.id);
                await showSyncModal('sales');
                updateBanner();
              }
            });
          }

          appendSyncCard(list, {
            title: 'Sale ' + transaction.id.slice(0, 8),
            chips: chips,
            status: transaction.status || 'pending',
            warning: deps.hasMissing ? deps.message : null,
            error: (!deps.hasMissing || (transaction.last_sync_error && transaction.last_sync_error !== deps.message)) ? transaction.last_sync_error : null,
            actions: actions
          });
        }
      }
    }

    document.getElementById('offline-sync-modal').style.display = 'flex';
  }

  async function renderOfflineTransactions(target) {
    const container = typeof target === 'string'
      ? document.getElementById(target)
      : (target || document.getElementById('tab_offline'));
    if (!container) return;

    const transactions = (await getAllTransactions()).sort(function (left, right) {
      return new Date(right.created_at) - new Date(left.created_at);
    });
    const customers = await getAllRecords('customers');
    const productsCache = await getAllRecords('products');
    container.innerHTML = '';
    if (!transactions.length) {
      container.textContent = 'No offline transactions have been saved on this device.';
      return;
    }

    for (const transaction of transactions) {
      const row = document.createElement('div');
      row.style.cssText = 'border-top:1px solid #ddd;padding:12px 0;display:flex;justify-content:space-between;align-items:flex-start;gap:12px;flex-wrap:wrap';
      const details = document.createElement('div');
      const products = Object.values(transaction.payload?.products || {}).filter(function (line) {
        return line && typeof line === 'object';
      });
      const customer = customers.find(function (item) {
        return String(item.id) === String(transaction.payload?.contact_id);
      });
      const itemNames = products.map(function (line) {
        const cached = productsCache.find(function (product) {
          return String(product.variation_id || product.id) === String(line.variation_id || line.product_id);
        });
        return cached?.name || line.product_name || line.name || ('Product ' + (line.product_id || ''));
      });
      const summary = document.createElement('div');
      summary.textContent = 'Offline sale ' + transaction.id.slice(0, 8) + ' | '
        + (customer?.name || customer?.supplier_business_name || 'Walk-in Customer')
        + ' | ' + (transaction.created_at ? new Date(transaction.created_at).toLocaleString() : '');
      details.appendChild(summary);
      const itemSummary = document.createElement('div');
      itemSummary.style.cssText = 'margin-top:4px;color:#555';
      itemSummary.textContent = itemNames.slice(0, 3).join(', ')
        + (itemNames.length > 3 ? ' +' + (itemNames.length - 3) + ' more' : '')
        + ' | ' + products.length + ' item(s) | Total: ' + (transaction.payload?.final_total || '0.00');
      details.appendChild(itemSummary);
      const state = document.createElement('span');
      state.className = 'label ' + (transaction.status === 'synced' ? 'label-success' : transaction.status === 'conflict' ? 'label-danger' : transaction.status === 'failed' ? 'label-warning' : 'label-info');
      state.style.cssText = 'display:inline-block;margin-top:6px';
      state.textContent = transaction.status === 'synced' ? 'Synced' : transaction.status === 'syncing' ? 'Syncing' : transaction.status === 'conflict' ? 'Conflict' : transaction.status === 'failed' ? 'Failed' : 'Pending sync';
      details.appendChild(state);
      if (transaction.last_sync_error) {
        const error = document.createElement('div');
        error.style.cssText = 'color:#a61b1b;margin-top:4px';
        error.textContent = 'Error: ' + transaction.last_sync_error;
        details.appendChild(error);
      }
      row.appendChild(details);

      const actions = document.createElement('div');
      actions.style.cssText = 'display:flex;gap:6px;flex-wrap:wrap';
      const receipt = await getRecord('receipts', transaction.id).catch(function () { return null; });
      if (receipt?.html) {
        const print = document.createElement('button');
        print.type = 'button';
        print.className = 'btn btn-xs btn-default';
        print.innerHTML = '<i class="fa fa-print"></i> Print invoice';
        print.addEventListener('click', function () { printOfflineReceipt(receipt.html); });
        actions.appendChild(print);
      }

      if (transaction.status === 'pending' && navigator.onLine) {
        const sync = document.createElement('button');
        sync.type = 'button';
        sync.className = 'btn btn-xs btn-primary';
        sync.textContent = 'Sync';
        sync.addEventListener('click', async function () {
          sync.disabled = true;
          sync.textContent = 'Syncing...';
          try {
            await syncPending(transaction.id);
            await renderOfflineTransactions(container);
            updateBanner();
          } catch (error) {
            console.error('Offline POS: Could not sync history item', error);
            if (window.toastr) toastr.error('Could not sync this offline transaction.');
          } finally {
            sync.disabled = false;
            sync.textContent = 'Sync';
          }
        });
        actions.appendChild(sync);
      }

      if (transaction.status === 'failed' && navigator.onLine) {
        const retry = document.createElement('button');
        retry.type = 'button';
        retry.className = 'btn btn-xs btn-warning';
        retry.textContent = 'Retry';
        retry.addEventListener('click', async function () {
          retry.disabled = true;
          retry.textContent = 'Retrying...';
          try {
            const deps = await getUnsyncedSaleDependencies(transaction);
            if (deps.hasMissing) {
              transaction.last_sync_error = deps.message;
              transaction.updated_at = new Date().toISOString();
              await putTransaction(transaction);
              if (window.toastr) toastr.warning(deps.message);
              await renderOfflineTransactions(container);
              return;
            }
            await resetTransactionForRetry(transaction.id);
            await syncPending(transaction.id);
            await renderOfflineTransactions(container);
            updateBanner();
          } catch (error) {
            console.error('Offline POS: Could not retry history item', error);
            if (window.toastr) toastr.error('Could not retry this offline transaction.');
          } finally {
            retry.disabled = false;
            retry.textContent = 'Retry';
          }
        });
        actions.appendChild(retry);
      }

      if (transaction.status === 'failed' || transaction.status === 'conflict') {
        const edit = document.createElement('button');
        edit.type = 'button';
        edit.className = 'btn btn-xs btn-primary';
        edit.textContent = 'Edit';
        edit.addEventListener('click', function () {
          restoreOfflineDraft({ payload: transaction.payload }).catch(console.error);
        });
        actions.appendChild(edit);
      }

      if (transaction.status !== 'synced') {
        const discard = document.createElement('button');
        discard.type = 'button';
        discard.className = 'btn btn-xs btn-danger';
        discard.textContent = 'Discard';
        discard.addEventListener('click', async function () {
          try {
            await deleteOfflineTransaction(transaction.id);
            await renderOfflineTransactions(container);
            updateBanner();
          } catch (error) {
            console.error('Offline POS: Could not discard history item', error);
            if (window.toastr) toastr.error('Could not discard this offline transaction.');
          }
        });
        actions.appendChild(discard);
      }
      row.appendChild(actions);
      container.appendChild(row);
    }
  }

  function updateBanner() {
    ensureBanner();
    const banner = document.getElementById('offline-pos-banner');
    const badge = document.getElementById('offline-pos-badge');
    const dot = document.getElementById('offline-pos-dot');
    const badgeLabel = document.getElementById('offline-pos-badge-label');
    const status = document.getElementById('offline-pos-status');
    const counters = document.getElementById('offline-pos-counters');
    const detailsDot = document.getElementById('offline-pos-details-dot');
    const online = navigator.onLine;
    const isPOSPage = /\/pos($|\/)/.test(window.location.pathname) || /sell-pos/.test(window.location.pathname);
    const isCustomerPage = window.location.pathname === '/contacts' && new URLSearchParams(window.location.search).get('type') === 'customer';

    document.querySelectorAll('.offline-transactions-tab').forEach(function (tab) {
      tab.style.display = online ? 'none' : '';
    });
    const activeOfflinePane = document.querySelector('#tab_offline.active, #tab_offline_sidebar.active');
    if (activeOfflinePane) renderOfflineTransactions(activeOfflinePane.id).catch(console.error);

    const applyState = function (state, text) {
      banner.classList.remove('is-online', 'is-offline', 'is-syncing');
      badge.classList.remove('is-online', 'is-offline', 'is-syncing');
      dot.classList.remove('is-online', 'is-offline', 'is-syncing');
      banner.classList.add('is-' + state);
      badge.classList.add('is-' + state);
      dot.classList.add('is-' + state);
      badgeLabel.textContent = state === 'syncing' ? 'Syncing' : state === 'online' ? 'Online' : 'Offline';
      status.textContent = text;
    };

    Promise.all([getAllTransactions(), getAllRecords('offline_contacts'), getAllRecords(PRODUCT_STORE)]).then(function (results) {
      const transactions = results[0];
      const contactMutations = results[1];
      const productMutations = results[2];
      const pending = transactions.filter(function (transaction) { return transaction.status === 'pending' || transaction.status === 'syncing'; }).length
        + contactMutations.filter(function (mutation) { return mutation.status === 'pending' || mutation.status === 'syncing'; }).length
        + productMutations.filter(function (mutation) { return mutation.status === 'pending' || mutation.status === 'syncing'; }).length;
      const failed = transactions.filter(function (transaction) { return transaction.status === 'failed' || transaction.status === 'conflict'; }).length
        + contactMutations.filter(function (mutation) { return mutation.status === 'failed'; }).length
        + productMutations.filter(function (mutation) { return mutation.status === 'failed'; }).length;

      banner.style.display = isPOSPage || !online || pending > 0 || failed > 0 ? 'flex' : 'none';
      const state = syncInProgress ? 'syncing' : online ? 'online' : 'offline';
      const text = syncInProgress
        ? 'Uploading queued offline records...'
        : online
          ? 'POS is connected'
          : 'Saved locally on this device';
      applyState(state, text);

      if (counters) {
        counters.innerHTML = '';
        if (pending > 0) {
          const pill = document.createElement('span');
          pill.className = 'opb-pill opb-pill-pending';
          pill.innerHTML = '<i class="fa fa-clock-o"></i> ' + pending + ' pending';
          counters.appendChild(pill);
        }
        if (failed > 0) {
          const pill = document.createElement('span');
          pill.className = 'opb-pill opb-pill-failed';
          pill.innerHTML = '<i class="fa fa-exclamation-triangle"></i> ' + failed + ' need attention';
          counters.appendChild(pill);
        }
      }
      if (detailsDot) detailsDot.classList.toggle('is-visible', failed > 0);

      const continueButton = document.getElementById('offline-pos-continue');
      if (continueButton) continueButton.style.display = online || isPOSPage ? 'none' : 'inline-flex';

      const button = document.getElementById('offline-pos-sync');
      if (button) {
        button.disabled = syncInProgress;
        button.innerHTML = syncInProgress
          ? '<i class="fa fa-spinner fa-spin"></i> <span>Syncing...</span>'
          : online
            ? '<i class="fa fa-refresh"></i> <span>Sync now</span>'
            : '<i class="fa fa-cloud-upload"></i> <span>Sync when online</span>';
      }
    }).catch(function () {
      banner.style.display = isPOSPage || !online ? 'flex' : 'none';
      applyState(online ? 'online' : 'offline', online ? 'POS is connected' : 'Saved locally on this device');
    });

    if (!isPOSPage && !isCustomerPage) {
      document.querySelectorAll('form input, form button, form select, form textarea').forEach(function (control) {
        control.disabled = !online;
      });
    }
  }

  let lastConnectivityState = navigator.onLine;
  function notifyConnectivity(online, manual) {
    if (!manual && lastConnectivityState === online) return;
    lastConnectivityState = online;
    const message = online
      ? 'Connection restored. Saved offline sales will sync automatically.'
      : 'You are offline. Continue using POS; sales will be saved on this device.';
    if (window.toastr) {
      if (online) toastr.success(message);
      else toastr.warning(message);
    }
  }

  function initSyncLeader() {
    if ('BroadcastChannel' in window) syncChannel = new BroadcastChannel('ultimatepos-offline-sync');

    window.addEventListener('beforeunload', function () {
      syncChannel?.close();
    });
  }

  async function syncPending(transactionId) {
    if (isOffline() || syncInProgress) return;

    if (navigator.locks?.request) {
      await navigator.locks.request('ultimatepos-offline-sync', { mode: 'exclusive', ifAvailable: true }, async function (lock) {
        if (!lock || isOffline()) return;
        syncInProgress = true;
        try {
          await processSyncQueue(transactionId);
        } finally {
          syncInProgress = false;
          updateBanner();
        }
      });
      return;
    }

    const leaseKey = 'ultimatepos-offline-sync-lock';
    const now = Date.now();
    let lease;
    try {
      lease = JSON.parse(localStorage.getItem(leaseKey) || 'null');
      if (lease && lease.expires_at > now && lease.owner !== syncOwnerId) return;
      localStorage.setItem(leaseKey, JSON.stringify({ owner: syncOwnerId, expires_at: now + 120000 }));
      lease = JSON.parse(localStorage.getItem(leaseKey) || 'null');
      if (lease?.owner !== syncOwnerId) return;
    } catch (error) {
      return processSyncQueue(transactionId);
    }

    syncInProgress = true;
    const renewLease = setInterval(function () {
      try {
        const currentLease = JSON.parse(localStorage.getItem(leaseKey) || 'null');
        if (currentLease?.owner === syncOwnerId) {
          localStorage.setItem(leaseKey, JSON.stringify({ owner: syncOwnerId, expires_at: Date.now() + 120000 }));
        }
      } catch (error) {
        clearInterval(renewLease);
      }
    }, 30000);

    try {
      await processSyncQueue(transactionId);
    } finally {
      clearInterval(renewLease);
      syncInProgress = false;
      updateBanner();
      try {
        const currentLease = JSON.parse(localStorage.getItem(leaseKey) || 'null');
        if (currentLease?.owner === syncOwnerId) localStorage.removeItem(leaseKey);
      } catch (error) {
        console.warn('Offline POS: Could not release sync lease', error);
      }
    }
  }

  async function getTransactionById(id) {
    const db = await openDB();
    return new Promise(function (resolve, reject) {
      const tx = db.transaction(STORE, 'readonly');
      const request = tx.objectStore(STORE).get(id);
      request.onsuccess = function () { resolve(request.result || null); };
      request.onerror = function () { reject(request.error); };
    });
  }

  function formatSyncError(result, statusCode, entity) {
    const messages = [];
    const message = result?.message || result?.msg;
    if (message) messages.push(String(message));

    function appendFieldErrors(errors, field) {
      if (Array.isArray(errors)) {
        errors.forEach(function (error) { appendFieldErrors(error, field); });
      } else if (errors && typeof errors === 'object') {
        Object.entries(errors).forEach(function (entry) {
          appendFieldErrors(entry[1], field ? field + '.' + entry[0] : entry[0]);
        });
      } else if (errors != null && String(errors).trim()) {
        const detail = (field ? field + ': ' : '') + String(errors).trim();
        if (!messages.includes(detail)) messages.push(detail);
      }
    }

    if (result?.errors) appendFieldErrors(result.errors, '');
    if (messages.length) return messages.join(' ');

    const statusDetail = statusCode ? ' (HTTP ' + statusCode + ')' : '';
    return entity + ' failed' + statusDetail + '. Check the saved data and try again.';
  }

  async function parseSyncResponse(response) {
    const text = await response.text();
    if (!text) {
      return { success: false, message: 'Empty server response (HTTP ' + response.status + ').' };
    }
    try {
      return JSON.parse(text);
    } catch (e) {
      if (response.status === 419) {
        return { success: false, message: 'Session expired (HTTP 419). Reload the page while online and retry.' };
      }
      if (response.status === 401 || response.status === 403) {
        return { success: false, message: 'Unauthorized or permission denied (HTTP ' + response.status + ').' };
      }
      const stripped = text.replace(/<style[\s\S]*?<\/style>|<script[\s\S]*?<\/script>/gi, '')
        .replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
      return {
        success: false,
        message: 'HTTP ' + response.status + ': ' + (stripped.slice(0, 240) || response.statusText || 'Unexpected non-JSON response')
      };
    }
  }

  async function processSyncQueue(transactionId) {
    if (isOffline()) return;
    // Strict sync order: Customers -> Products -> Sales (automatic, manual, and retry)
    await syncOfflineContacts();
    await syncOfflineProducts();
    let transactions;
    if (transactionId) {
      const transaction = await getTransactionById(transactionId);
      transactions = transaction && ['pending', 'syncing'].includes(transaction.status)
        ? [transaction]
        : [];
    } else {
      transactions = await getPendingTransactions();
    }
    const readyTransactions = [];
    for (const transaction of transactions) {
      const customerReady = await resolveOfflineCustomerId(transaction);
      const productsReady = customerReady ? await resolveOfflineProductIds(transaction) : false;
      if (customerReady && productsReady) readyTransactions.push(transaction);
    }
    transactions = readyTransactions;
    if (!transactions.length) return;

    ensureBanner();
    const banner = document.getElementById('offline-pos-banner');
    const badge = document.getElementById('offline-pos-badge');
    const dot = document.getElementById('offline-pos-dot');
    const badgeLabel = document.getElementById('offline-pos-badge-label');
    const status = document.getElementById('offline-pos-status');
    banner.style.display = 'flex';
    banner.style.background = '';
    banner.style.color = '';
    banner.classList.remove('is-online', 'is-offline');
    banner.classList.add('is-syncing');
    if (badge) { badge.classList.remove('is-online', 'is-offline'); badge.classList.add('is-syncing'); }
    if (dot) { dot.classList.remove('is-online', 'is-offline'); dot.classList.add('is-syncing'); }
    if (badgeLabel) badgeLabel.textContent = 'Syncing';
    const syncButton = document.getElementById('offline-pos-sync');
    if (syncButton) {
      syncButton.disabled = true;
      syncButton.innerHTML = '<i class="fa fa-spinner fa-spin"></i> <span>Syncing...</span>';
    }
    if (status) status.textContent = 'Syncing offline sales...';

    syncChannel?.postMessage({ type: 'sync-started', owner: syncOwnerId });

    for (const transaction of transactions) {
      if (status) status.textContent = 'Syncing offline sale ' + (transactions.indexOf(transaction) + 1) + ' of ' + transactions.length + '...';
      try {
        const response = await fetch('/offline-sync/sell', {
          method: 'POST',
          credentials: 'same-origin',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Requested-With': 'XMLHttpRequest',
            'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.content || '',
            'X-Client-UUID': transaction.id
          },
          body: JSON.stringify({ client_uuid: transaction.id, transaction: transaction.payload })
        });
        const result = await parseSyncResponse(response);
        if (response.ok && result.success) {
          await markSynced(transaction.id, result);
        } else if (response.status === 409 || result.conflict) {
          await markConflict(transaction.id, result);
        } else {
          const retryable = response.status >= 500;
          await markFailed(transaction.id, formatSyncError(result, response.status, 'Sale sync failed'), retryable);
        }
      } catch (error) {
        await markFailed(transaction.id, error.message, true);
      }
    }

    syncChannel?.postMessage({ type: 'sync-finished', owner: syncOwnerId });
    updateBanner();
  }

  async function resolveOfflineCustomerId(transaction) {
    const localContactId = String(transaction.payload?.contact_id || '');
    if (!localContactId.startsWith('local-')) return true;

    const mutations = await getAllRecords('offline_contacts');
    const customerMutation = mutations.find(function (mutation) {
      return String(mutation.local_contact_id) === localContactId && mutation.action === 'create';
    });
    if (customerMutation?.status === 'synced' && customerMutation.server_contact_id) {
      transaction.payload.contact_id = customerMutation.server_contact_id;
      transaction.last_sync_error = null;
      transaction.updated_at = new Date().toISOString();
      await putTransaction(transaction);
      return true;
    }

    const name = getContactDisplayName(customerMutation?.contact, 'Offline Customer');
    transaction.last_sync_error = 'Please sync customer "' + name + '" first before retrying this sale.'
      + (customerMutation?.last_sync_error ? ' (' + customerMutation.last_sync_error + ')' : '');
    transaction.updated_at = new Date().toISOString();
    await putTransaction(transaction);
    return false;
  }

  async function resolveOfflineProductIds(transaction) {
    const deps = await getUnsyncedSaleDependencies(transaction);
    if (!deps.products.length) return true;

    const productNames = deps.products.map(function (p) { return '"' + p.name + '"'; }).join(', ');
    const firstError = deps.products.find(function (p) { return p.error; })?.error;
    transaction.last_sync_error = 'Please sync ' + (deps.products.length > 1 ? 'products ' : 'product ')
      + productNames + ' first before retrying this sale.'
      + (firstError ? ' (' + firstError + ')' : '');
    transaction.updated_at = new Date().toISOString();
    await putTransaction(transaction);
    return false;
  }

  async function syncOfflineContacts() {
    const mutations = (await getAllRecords('offline_contacts')).filter(function (mutation) {
      return mutation.status === 'pending' || (mutation.status === 'failed' && mutation.retryable);
    }).sort(function (left, right) {
      return new Date(left.created_at) - new Date(right.created_at);
    });

    for (const mutation of mutations) {
      if (isOffline()) return;
      mutation.status = 'syncing';
      mutation.sync_attempts = (mutation.sync_attempts || 0) + 1;
      mutation.updated_at = new Date().toISOString();
      await putRecord('offline_contacts', mutation);

      try {
        const response = await fetch('/offline-sync/contact', {
          method: 'POST',
          credentials: 'same-origin',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Requested-With': 'XMLHttpRequest',
            'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.content || ''
          },
          body: JSON.stringify({
            client_uuid: mutation.id,
            action: mutation.action,
            contact_id: mutation.contact_id,
            contact: mutation.contact
          })
        });
        const result = await parseSyncResponse(response);
        if (!response.ok || !result.success) {
          mutation.status = 'failed';
          mutation.retryable = response.status >= 500 && mutation.sync_attempts < 5;
          mutation.last_sync_error = formatSyncError(result, response.status, 'Customer sync failed');
          mutation.updated_at = new Date().toISOString();
          await putRecord('offline_contacts', mutation);
          if (mutation.retryable) scheduleRetry();
          continue;
        }

        await reconcileSyncedContact(mutation, result);
      } catch (error) {
        mutation.status = 'failed';
        mutation.retryable = mutation.sync_attempts < 5;
        mutation.last_sync_error = error.message;
        mutation.updated_at = new Date().toISOString();
        await putRecord('offline_contacts', mutation);
        if (mutation.retryable) scheduleRetry();
      }
    }
  }

  async function syncOfflineProducts() {
    const mutations = (await getAllRecords(PRODUCT_STORE)).filter(function (mutation) {
      return mutation.status === 'pending' || (mutation.status === 'failed' && mutation.retryable);
    }).sort(function (left, right) {
      return new Date(left.created_at) - new Date(right.created_at);
    });

    for (const mutation of mutations) {
      if (isOffline()) return;
      mutation.status = 'syncing';
      mutation.sync_attempts = (mutation.sync_attempts || 0) + 1;
      mutation.updated_at = new Date().toISOString();
      await putRecord(PRODUCT_STORE, mutation);

      try {
        const response = await fetch('/offline-sync/product', {
          method: 'POST',
          credentials: 'same-origin',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Requested-With': 'XMLHttpRequest',
            'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.content || ''
          },
          body: JSON.stringify({
            client_uuid: mutation.id,
            product: mutation.product
          })
        });
        const result = await parseSyncResponse(response);
        if (!response.ok || !result.success) {
          mutation.status = 'failed';
          mutation.retryable = response.status >= 500 && mutation.sync_attempts < 5;
          mutation.last_sync_error = formatSyncError(result, response.status, 'Product sync failed');
          mutation.updated_at = new Date().toISOString();
          await putRecord(PRODUCT_STORE, mutation);
          if (mutation.retryable) scheduleRetry();
          continue;
        }

        await reconcileSyncedProduct(mutation, result);
      } catch (error) {
        mutation.status = 'failed';
        mutation.retryable = mutation.sync_attempts < 5;
        mutation.last_sync_error = error.message;
        mutation.updated_at = new Date().toISOString();
        await putRecord(PRODUCT_STORE, mutation);
        if (mutation.retryable) scheduleRetry();
      }
    }
  }

  async function reconcileSyncedProduct(mutation, result) {
    const product = result.product;
    const variation = result.variation;
    const localProductId = mutation.local_product_id;
    const localVariationId = mutation.local_variation_id;

    if (!product?.id || !variation?.id) {
      mutation.status = 'failed';
      mutation.last_sync_error = 'Invalid product sync response';
      mutation.updated_at = new Date().toISOString();
      await putRecord(PRODUCT_STORE, mutation);
      return;
    }

    const existingLocal = localVariationId ? await getRecord('products', localVariationId) : null;
    if (localVariationId && String(localVariationId) !== String(variation.id)) {
      await deleteRecord('products', localVariationId);
    }

    const sellPriceExc = Number(variation.default_sell_price ?? existingLocal?.sell_price_exc_tax ?? parsePosNumber(mutation.product?.single_dsp));
    const sellPriceInc = Number(variation.sell_price_inc_tax ?? existingLocal?.sell_price_inc_tax ?? parsePosNumber(mutation.product?.single_dsp_inc_tax));

    const productData = {
      ...existingLocal,
      ...mutation.product,
      id: variation.id,
      product_id: product.id,
      variation_id: variation.id,
      name: product.name || mutation.product?.name || existingLocal?.name || '',
      product_name: product.name || mutation.product?.name || existingLocal?.product_name || '',
      sku: product.sku || mutation.product?.sku || existingLocal?.sku || '',
      sub_sku: variation.sub_sku || product.sku || existingLocal?.sub_sku || '',
      sell_price: sellPriceExc,
      sell_price_exc_tax: sellPriceExc,
      default_sell_price: sellPriceExc,
      unit_price: sellPriceExc,
      sell_price_inc_tax: sellPriceInc,
      unit_price_inc_tax: sellPriceInc,
      enable_stock: product.enable_stock != null ? Number(product.enable_stock) : (existingLocal?.enable_stock || 0),
      pending_sync_id: null,
      server_product_id: product.id,
      server_variation_id: variation.id,
      updated_at: new Date().toISOString()
    };

    await putRecord('products', productData);

    await replaceProductId('offline_transactions', localVariationId, localProductId, variation.id, product.id, 'payload');
    await replaceProductId('offline_drafts', localVariationId, localProductId, variation.id, product.id, 'payload');
    const cart = await getRecord('offline_cart', 'current');
    if (cart?.payload) {
      let updated = false;
      const products = getProductLines(cart.payload);
      products.forEach(function (line) {
        if ((localVariationId && String(line.variation_id || '') === String(localVariationId))
          || (localProductId && String(line.product_id || '') === String(localProductId))) {
          line.variation_id = variation.id;
          line.product_id = product.id;
          updated = true;
        }
      });
      if (updated) await putRecord('offline_cart', cart);
    }

    // Keep synced product record in IndexedDB until the user clears synced items
    const syncedAt = new Date().toISOString();
    mutation.status = 'synced';
    mutation.retryable = false;
    mutation.server_product_id = product.id;
    mutation.server_variation_id = variation.id;
    mutation.last_sync_error = null;
    mutation.synced_at = syncedAt;
    mutation.updated_at = syncedAt;
    await putRecord(PRODUCT_STORE, mutation);
  }

  async function replaceProductId(storeName, localVariationId, localProductId, serverVariationId, serverProductId, payloadKey) {
    const records = await getAllRecords(storeName);
    for (const record of records) {
      if (record[payloadKey]) {
        let updated = false;
        const products = getProductLines(record[payloadKey]);
        products.forEach(function (line) {
          if ((localVariationId && String(line.variation_id || '') === String(localVariationId))
            || (localProductId && String(line.product_id || '') === String(localProductId))) {
            line.variation_id = serverVariationId;
            line.product_id = serverProductId;
            updated = true;
          }
        });
        if (updated) {
          record.updated_at = new Date().toISOString();
          await putRecord(storeName, record);
        }
      }
    }
  }

  async function reconcileSyncedContact(mutation, result) {
    const contactId = result.contact_id;
    const contact = result.data || mutation.contact;
    const localId = mutation.local_contact_id;

    if (mutation.action === 'create' && localId !== contactId) {
      await deleteRecord('customers', localId);
    }

    const cachedContact = await getRecord('customers', contactId);
    await putRecord('customers', {
      ...cachedContact,
      ...contact,
      id: contactId,
      pending_sync_id: null,
      updated_at: new Date().toISOString()
    });

    if (mutation.action === 'create' && localId !== contactId) {
      await replaceContactId('offline_transactions', localId, contactId, 'payload');
      await replaceContactId('offline_drafts', localId, contactId, 'payload');
      const cart = await getRecord('offline_cart', 'current');
      if (cart?.payload && String(cart.payload.contact_id) === String(localId)) {
        cart.payload.contact_id = contactId;
        await putRecord('offline_cart', cart);
      }
    }

    // Keep synced contact record in IndexedDB until the user clears synced items
    const syncedAt = new Date().toISOString();
    mutation.status = 'synced';
    mutation.retryable = false;
    mutation.server_contact_id = contactId;
    mutation.last_sync_error = null;
    mutation.synced_at = syncedAt;
    mutation.updated_at = syncedAt;
    await putRecord('offline_contacts', mutation);
  }

  async function replaceContactId(storeName, localId, serverId, payloadKey) {
    const records = await getAllRecords(storeName);
    for (const record of records) {
      if (record[payloadKey] && String(record[payloadKey].contact_id) === String(localId)) {
        record[payloadKey].contact_id = serverId;
        record.updated_at = new Date().toISOString();
        await putRecord(storeName, record);
      }
    }
  }

  function clearRetryTimer() {
    if (retryTimer) {
      clearTimeout(retryTimer);
      retryTimer = null;
    }
  }

  function scheduleRetry() {
    if (isOffline()) return;
    clearRetryTimer();

    const delays = [30000, 120000, 300000, 900000, 3600000];
    const delay = delays[Math.min(retryDelayIndex, delays.length - 1)];
    retryDelayIndex++;

    retryTimer = setTimeout(function () {
      retryTimer = null;
      syncPending();
    }, delay);
  }

  async function deleteOfflineTransaction(id) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readwrite');
      tx.objectStore(STORE).delete(id);
      tx.oncomplete = function () { resolve(); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function buildOfflineReceipt(transaction) {
    const payload = transaction.payload || {};
    const products = Object.values(payload.products || {}).filter(function (line) {
      return line && typeof line === 'object';
    });

    const settings = (await getAllRecords('business_settings'))[0] || {};
    const business = settings.business || {};
    const location = settings.location || {};
    const paymentTypes = settings.payment_types || {};
    const customers = await getAllRecords('customers');
    const customer = customers.find(function (item) {
      return String(item.id) === String(payload.contact_id);
    });
    const cachedProducts = await getAllRecords('products');

    const escapeHtml = function (value) {
      return String(value == null ? '' : value).replace(/[&<>"']/g, function (character) {
        return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[character];
      });
    };
    const numberValue = function (value) {
      return Number(String(value == null ? 0 : value).replace(/,/g, '').trim()) || 0;
    };
    const currencySymbol = business.currency_symbol || business.currency || '';
    const formatAmount = function (value) {
      return escapeHtml(currencySymbol + ' ' + numberValue(value).toFixed(2));
    };

    const rows = products.map(function (line) {
      const cachedProduct = cachedProducts.find(function (item) {
        return String(item.variation_id || item.id) === String(line.variation_id || line.product_id);
      });
      const name = cachedProduct?.name || line.product_name || line.name || ('Variation ' + (line.variation_id || line.product_id || ''));
      const quantity = numberValue(line.quantity || 1);
      const unitPrice = numberValue(line.unit_price_inc_tax || line.unit_price);
      return '<tr><td><strong>' + escapeHtml(name) + '</strong><br><small>' + escapeHtml(line.variation_id || line.product_id || '') + '</small></td><td>' + quantity.toFixed(2) + '</td><td align="right">' + formatAmount(unitPrice) + '</td><td align="right">' + formatAmount(quantity * unitPrice) + '</td></tr>';
    }).join('');

    const payment = Array.isArray(payload.payment) ? payload.payment : Object.values(payload.payment || {});
    const paymentRows = payment.map(function (line) {
      const method = paymentTypes[line.method] || line.method || 'Payment';
      return '<tr><td>' + escapeHtml(method) + '</td><td align="right">' + formatAmount(line.amount) + '</td></tr>';
    }).join('');

    const paid = payment.reduce(function (sum, line) { return sum + numberValue(line.amount); }, 0);
    const invoiceTotal = numberValue(payload.final_total) || products.reduce(function (sum, line) {
      return sum + numberValue(line.quantity) * numberValue(line.unit_price_inc_tax || line.unit_price);
    }, 0);
    const changeReturn = numberValue(payload.change_return);
    const balanceDue = Math.max(0, invoiceTotal - paid + changeReturn);

    const businessName = business.name || 'UltimatePOS';
    const locationName = location.name || location.location_name || '';
    const locationAddress = [location.landmark, location.city, location.state, location.country].filter(Boolean).join(', ');
    const customerName = customer?.name || customer?.supplier_business_name || 'Walk-in Customer';
    const customerMobile = customer?.mobile || '';

    return '<!doctype html><html><head><meta charset="utf-8"><title>Offline Invoice ' + escapeHtml(transaction.id) + '</title><style>@page{margin:10mm;}*{box-sizing:border-box}html,body{width:100%;margin:0;padding:0;font-family:Arial,sans-serif;color:#111}body{padding:16px 20px}.header{text-align:center;border-bottom:2px solid #111;padding-bottom:10px;margin-bottom:12px}.header h1{font-size:20px;margin:0 0 4px}.header p{margin:2px 0;font-size:12px}.meta{display:flex;justify-content:space-between;gap:12px;font-size:12px}.meta div{width:50%}table{width:100%;border-collapse:collapse;font-size:12px;margin-top:12px}th{border-bottom:1px solid #333;padding:6px 4px;text-align:left}td{border-bottom:1px dotted #bbb;padding:6px 4px}tfoot td{border:0}.totals{width:100%;max-width:340px;margin-left:auto}.totals td:first-child{text-align:right}.status{margin-top:14px;border:1px dashed #333;padding:8px;text-align:center;font-weight:bold}.offline-actions{text-align:center;margin:14px 0}@media print{html,body{width:100%!important;max-width:100%!important;margin:0!important;padding:0!important}.offline-actions{display:none}}</style></head><body><div class="offline-actions"><button onclick="window.print()">Print Invoice</button></div><div class="header"><h1>' + escapeHtml(businessName) + '</h1>' + (locationName ? '<p>' + escapeHtml(locationName) + '</p>' : '') + (locationAddress ? '<p>' + escapeHtml(locationAddress) + '</p>' : '') + '</div><div class="meta"><div><strong>Customer</strong><br>' + escapeHtml(customerName) + (customerMobile ? '<br>' + escapeHtml(customerMobile) : '') + '</div><div><strong>Offline Invoice</strong><br>' + escapeHtml(transaction.created_at) + '<br>ID: ' + escapeHtml(transaction.id) + '</div></div><table><thead><tr><th>Item</th><th>Qty</th><th align="right">Price</th><th align="right">Amount</th></tr></thead><tbody>' + rows + '</tbody></table><table class="totals"><tbody><tr><td>Subtotal / Total</td><td align="right"><strong>' + formatAmount(invoiceTotal) + '</strong></td></tr></tbody></table><table><tbody>' + paymentRows + '<tr><td>Change</td><td align="right">' + formatAmount(changeReturn) + '</td></tr><tr><td>Balance due</td><td align="right"><strong>' + formatAmount(balanceDue) + '</strong></td></tr></tbody></table><div class="status">OFFLINE - NOT YET SYNCHRONIZED</div><p style="text-align:center;font-size:11px">Keep this invoice and client ID until synchronization completes.</p></body></html>';
  }

  async function buildConfiguredOfflineReceipt(transaction) {
    const payload = transaction.payload || {};
    const settings = (await getAllRecords('business_settings'))[0] || {};
    const business = settings.business || {};
    const location = settings.location || {};
    const layouts = Array.isArray(settings.invoice_layout_details)
      ? settings.invoice_layout_details
      : Object.values(settings.invoice_layout_details || {});
    const layoutId = payload.invoice_layout_id || location.invoice_layout_id;
    const layout = layouts.find(function (item) { return String(item.id) === String(layoutId); }) || {};
    const products = Object.values(payload.products || {}).filter(function (line) {
      return line && typeof line === 'object';
    });
    const customers = await getAllRecords('customers');
    const customer = customers.find(function (item) { return String(item.id) === String(payload.contact_id); });
    const cachedProducts = await getAllRecords('products');
    const paymentTypes = settings.payment_types || {};
    const escapeHtml = function (value) {
      return String(value == null ? '' : value).replace(/[&<>"']/g, function (character) {
        return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[character];
      });
    };
    const numberValue = function (value) {
      return Number(String(value == null ? 0 : value).replace(/,/g, '').trim()) || 0;
    };
    const formatAmount = function (value) {
      return escapeHtml((business.currency_symbol || '') + ' ' + numberValue(value).toFixed(2));
    };
    const show = function (key, fallback) {
      return layout[key] == null ? fallback : Number(layout[key]) === 1;
    };
    const payments = Array.isArray(payload.payment) ? payload.payment : Object.values(payload.payment || {});
    const total = numberValue(payload.final_total);
    const paid = payments.reduce(function (sum, payment) { return sum + numberValue(payment.amount); }, 0);
    const change = numberValue(payload.change_return);
    const subtotal = products.reduce(function (sum, line) {
      return sum + numberValue(line.quantity || 1) * numberValue(line.unit_price || line.unit_price_inc_tax);
    }, 0);
    const tax = products.reduce(function (sum, line) {
      return sum + numberValue(line.item_tax);
    }, 0);
    const compact = layout.design === 'slim' || layout.design === 'slim2';
    const width = layout.design === 'slim2' ? '260px' : layout.design === 'slim' ? '340px' : '100%';
    const bodyBoxCss = compact
      ? 'max-width:' + width + ';margin:0 auto;padding:10px;'
      : 'width:100%;max-width:100%;margin:0;padding:18px 24px;';
    const printBoxCss = compact
      ? 'html,body{margin:0 auto;padding:6px;max-width:' + width + ';}'
      : 'html,body{width:100%!important;max-width:100%!important;margin:0!important;padding:0!important;}';
    const accent = /^#[0-9a-f]{3,8}$/i.test(layout.highlight_color || '') ? layout.highlight_color : '#222';
    const addressParts = [
      show('show_landmark', true) ? location.landmark : '',
      show('show_city', true) ? location.city : '',
      show('show_state', true) ? location.state : '',
      show('show_country', true) ? location.country : '',
      show('show_zip_code', true) ? location.zip_code : ''
    ].filter(Boolean);
    const businessName = show('show_business_name', true) ? '<h1>' + escapeHtml(business.name || 'UltimatePOS') + '</h1>' : '';
    const locationName = show('show_location_name', true) && location.name ? '<div>' + escapeHtml(location.name) + '</div>' : '';
    const logo = show('show_logo', false) && layout.logo
      ? '<img class="receipt-logo" src="/uploads/invoice_logos/' + encodeURIComponent(layout.logo) + '" alt="">'
      : '';
    const contactDetails = [
      show('show_mobile_number', true) ? location.mobile : '',
      show('show_alternate_number', false) ? location.alternate_number : '',
      show('show_email', false) ? location.email : ''
    ].filter(Boolean).map(function (value) { return '<div>' + escapeHtml(value) + '</div>'; }).join('');
    const customerDetails = show('show_customer', true)
      ? '<section><strong>' + escapeHtml(layout.customer_label || 'Customer') + '</strong><div>' + escapeHtml(customer?.name || customer?.supplier_business_name || 'Walk-in Customer') + '</div>'
        + (customer?.mobile ? '<div>' + escapeHtml(customer.mobile) + '</div>' : '')
        + ([customer?.address_line_1, customer?.address_line_2, customer?.city, customer?.state, customer?.country].filter(Boolean).length
          ? '<div>' + escapeHtml([customer.address_line_1, customer.address_line_2, customer.city, customer.state, customer.country].filter(Boolean).join(', ')) + '</div>' : '')
        + '</section>'
      : '';
    const itemRows = products.map(function (line) {
      const cached = cachedProducts.find(function (item) {
        return String(item.variation_id || item.id) === String(line.variation_id || line.product_id);
      });
      const name = cached?.name || line.product_name || line.name || 'Product';
      const quantity = numberValue(line.quantity || 1);
      const price = numberValue(line.unit_price_inc_tax || line.unit_price);
      return '<tr><td>' + escapeHtml(name) + '</td><td class="number">' + quantity.toFixed(2) + '</td><td class="number">' + formatAmount(price) + '</td><td class="number">' + formatAmount(quantity * price) + '</td></tr>';
    }).join('');
    const paymentRows = payments.map(function (payment) {
      const method = paymentTypes[payment.method] || String(payment.method || 'Payment').replace(/_/g, ' ');
      return '<tr><td>' + escapeHtml(method) + '</td><td class="number">' + formatAmount(payment.amount) + '</td></tr>';
    }).join('');
    const heading = layout.invoice_heading_paid && paid >= total
      ? layout.invoice_heading_paid
      : layout.invoice_heading_not_paid || layout.invoice_heading || 'Invoice';
    const discount = numberValue(payload.discount_amount);
    const shipping = numberValue(payload.shipping_charges);
    const logoOrHeading = logo || businessName || '<h1>' + escapeHtml(business.name || 'UltimatePOS') + '</h1>';
    const paymentSection = '<section class="payments"><h2>Payments</h2><table><tbody>' + (paymentRows || '<tr><td>Payment</td><td class="number">' + formatAmount(0) + '</td></tr>') + '</tbody></table></section>';

    return '<!doctype html><html><head><meta charset="utf-8"><title>' + escapeHtml(heading) + '</title><style>'
      + '@page{margin:' + (compact ? '4mm' : '10mm') + ';}*{box-sizing:border-box}html{width:100%;margin:0;padding:0}'
      + 'body{font-family:Arial,sans-serif;color:#111;' + bodyBoxCss + 'font-size:' + (compact ? '12px' : '14px') + '}'
      + '.receipt-header{text-align:center;border-bottom:2px solid ' + accent + ';padding-bottom:12px;margin-bottom:14px}.receipt-header h1{font-size:20px;margin:6px 0}.receipt-logo{max-width:180px;max-height:80px;object-fit:contain}.receipt-meta{display:flex;justify-content:space-between;gap:16px;margin:14px 0}.receipt-meta section{flex:1}h2{font-size:14px;margin:16px 0 6px;border-bottom:1px solid #bbb;padding-bottom:4px}table{width:100%;border-collapse:collapse;margin:8px 0}th,td{padding:7px 6px;border-bottom:1px solid #ddd;text-align:left}.number{text-align:right;white-space:nowrap}.totals{width:100%;max-width:340px;margin-left:auto}.footer{border-top:1px solid #aaa;margin-top:18px;padding-top:10px;text-align:center}.offline-actions{display:none}@media print{' + printBoxCss + '}'
      + '</style></head><body><header class="receipt-header">' + logoOrHeading + locationName
      + (addressParts.length ? '<div>' + escapeHtml(addressParts.join(', ')) + '</div>' : '') + contactDetails
      + (layout.header_text ? '<div>' + escapeHtml(layout.header_text) + '</div>' : '')
      + '<h2>' + escapeHtml(heading) + '</h2><div>' + escapeHtml(layout.invoice_no_prefix || 'Offline invoice') + ' ' + escapeHtml(transaction.id) + '</div><div>' + escapeHtml(payload.transaction_date || transaction.created_at) + '</div></header>'
      + '<div class="receipt-meta">' + customerDetails + '</div><table><thead><tr><th>' + escapeHtml(layout.table_product_label || 'Product') + '</th><th class="number">' + escapeHtml(layout.table_qty_label || 'Qty') + '</th><th class="number">' + escapeHtml(layout.table_unit_price_label || 'Price') + '</th><th class="number">' + escapeHtml(layout.table_subtotal_label || 'Subtotal') + '</th></tr></thead><tbody>' + itemRows + '</tbody></table>'
      + '<table class="totals"><tbody><tr><td>' + escapeHtml(layout.sub_total_label || 'Subtotal') + '</td><td class="number">' + formatAmount(subtotal) + '</td></tr>'
      + (discount ? '<tr><td>' + escapeHtml(layout.discount_label || 'Discount') + '</td><td class="number">-' + formatAmount(discount) + '</td></tr>' : '')
      + (tax ? '<tr><td>' + escapeHtml(layout.tax_label || 'Tax') + '</td><td class="number">' + formatAmount(tax) + '</td></tr>' : '')
      + (shipping ? '<tr><td>Shipping</td><td class="number">' + formatAmount(shipping) + '</td></tr>' : '')
      + '<tr><th>' + escapeHtml(layout.total_label || 'Total') + '</th><th class="number">' + formatAmount(total || subtotal) + '</th></tr>'
      + '<tr><td>' + escapeHtml(layout.paid_label || 'Paid') + '</td><td class="number">' + formatAmount(paid) + '</td></tr>'
      + '<tr><td>' + escapeHtml(layout.total_due_label || 'Balance due') + '</td><td class="number">' + formatAmount(Math.max(0, (total || subtotal) - paid + change)) + '</td></tr>'
      + (change ? '<tr><td>' + escapeHtml(layout.change_return_label || 'Change') + '</td><td class="number">' + formatAmount(change) + '</td></tr>' : '')
      + '</tbody></table>' + paymentSection
      + (layout.footer_text ? '<footer class="footer">' + escapeHtml(layout.footer_text) + '</footer>' : '')
      + '</body></html>';
  }

  function printOfflineReceipt(html) {
    const parsed = new DOMParser().parseFromString(html, 'text/html');
    const base = parsed.createElement('base');
    base.href = document.baseURI;
    parsed.head.prepend(base);

    const isStandaloneOffline = Boolean(
      parsed.querySelector('.receipt-header') || parsed.querySelector('.offline-actions')
    );
    if (!isStandaloneOffline) {
      document.querySelectorAll('link[rel="stylesheet"], style').forEach(function (asset) {
        parsed.head.appendChild(asset.cloneNode(true));
      });
    } else {
      const isThermal = /body\{[^}]*max-width:\s*(260|340)px/.test(html);
      const fixStyle = parsed.createElement('style');
      fixStyle.textContent = isThermal
        ? '@page{margin:4mm;}html,body{margin:0 auto!important;}'
        : '@page{margin:10mm;}*{box-sizing:border-box}html,body{width:100%!important;max-width:100%!important;margin:0!important;padding:0!important;}body{padding:12px!important;}table{width:100%!important;}.totals{width:100%!important;max-width:340px!important;margin-left:auto!important;}';
      parsed.head.appendChild(fixStyle);
    }

    const printScript = parsed.createElement('script');
    printScript.textContent = 'window.addEventListener("afterprint",function(){window.frameElement.remove()});window.onload=function(){window.focus();window.print()}';
    parsed.body.appendChild(printScript);
    const frame = document.createElement('iframe');
    frame.setAttribute('aria-hidden', 'true');
    frame.style.cssText = 'position:fixed;width:0;height:0;border:0;';
    frame.srcdoc = '<!doctype html>' + parsed.documentElement.outerHTML;
    document.body.appendChild(frame);
  }

  function closePaymentModal() {
    const paymentModal = document.getElementById('modal_payment');
    if (paymentModal && window.jQuery) {
      window.jQuery(paymentModal).modal('hide');
    } else if (paymentModal) {
      paymentModal.classList.remove('in', 'show');
      paymentModal.style.display = 'none';
    }
    if (window.jQuery && !document.querySelector('.modal.in, .modal.show')) {
      document.querySelectorAll('.modal-backdrop').forEach(function (backdrop) { backdrop.remove(); });
      document.body.classList.remove('modal-open');
      document.body.style.paddingRight = '';
    }
  }

  function showOfflineSaleSaved(transactionId, details) {
    injectOfflineUIStyles();
    closePaymentModal();

    let dialog = document.getElementById('offline-sale-saved-dialog');
    if (!dialog) {
      dialog = document.createElement('div');
      dialog.id = 'offline-sale-saved-dialog';
      dialog.setAttribute('role', 'dialog');
      dialog.setAttribute('aria-modal', 'true');
      dialog.setAttribute('aria-label', 'Sale saved offline');
      dialog.innerHTML = ''
        + '<div class="oss-card">'
        + '  <div class="oss-hero">'
        + '    <div class="oss-icon"><i class="fa fa-check"></i></div>'
        + '    <h3 class="oss-title">Sale Saved Offline</h3>'
        + '    <p class="oss-sub">Stored safely on this device and queued to sync automatically when back online.</p>'
        + '  </div>'
        + '  <div class="oss-meta">'
        + '    <div class="oss-row"><span class="oss-lbl">Offline ID</span><span class="oss-val"><span id="offline-sale-saved-id" class="oss-id"></span></span></div>'
        + '    <div class="oss-row" id="offline-sale-saved-customer-row"><span class="oss-lbl">Customer</span><span class="oss-val" id="offline-sale-saved-customer">Walk-in Customer</span></div>'
        + '    <div class="oss-row" id="offline-sale-saved-items-row"><span class="oss-lbl">Items</span><span class="oss-val" id="offline-sale-saved-items">-</span></div>'
        + '    <div class="oss-row" id="offline-sale-saved-total-row"><span class="oss-lbl">Total</span><span class="oss-val" id="offline-sale-saved-total">-</span></div>'
        + '  </div>'
        + '  <div class="oss-footer">'
        + '    <button type="button" class="opb-btn opb-btn-secondary" id="offline-sale-saved-close">Close</button>'
        + '    <button type="button" class="opb-btn opb-btn-secondary" id="offline-sale-saved-details"><i class="fa fa-list-ul"></i> Details</button>'
        + '    <button type="button" class="opb-btn opb-btn-primary" id="offline-sale-saved-print"><i class="fa fa-print"></i> Print Invoice</button>'
        + '  </div>'
        + '</div>';
      document.body.appendChild(dialog);
      dialog.addEventListener('click', function (event) {
        if (event.target === dialog) dialog.style.display = 'none';
      });
      dialog.querySelector('#offline-sale-saved-close').addEventListener('click', function () {
        dialog.style.display = 'none';
      });
      dialog.querySelector('#offline-sale-saved-details').addEventListener('click', function () {
        dialog.style.display = 'none';
        showSyncModal('sales');
      });
      dialog.querySelector('#offline-sale-saved-print').addEventListener('click', async function () {
        const receipt = await getRecord('receipts', dialog.dataset.transactionId);
        if (receipt?.html) printOfflineReceipt(receipt.html);
        else if (window.toastr) toastr.error('The saved invoice could not be found on this device.');
      });
      document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && dialog.style.display === 'flex') {
          dialog.style.display = 'none';
        }
      });
    }

    dialog.dataset.transactionId = transactionId;
    dialog.querySelector('#offline-sale-saved-id').textContent = transactionId;

    const payload = details?.payload || null;
    const totalEl = dialog.querySelector('#offline-sale-saved-total');
    const itemsEl = dialog.querySelector('#offline-sale-saved-items');
    const customerEl = dialog.querySelector('#offline-sale-saved-customer');

    if (payload) {
      const lines = getProductLines(payload);
      itemsEl.textContent = lines.length + ' item(s)';
      totalEl.textContent = String(payload.final_total || '0.00');
      const customerId = String(payload.contact_id || '');
      if (customerId) {
        getRecord('customers', Number(customerId) || customerId).then(function (customer) {
          customerEl.textContent = getContactDisplayName(customer, 'Walk-in Customer');
        }).catch(function () {
          customerEl.textContent = 'Walk-in Customer';
        });
      } else {
        customerEl.textContent = 'Walk-in Customer';
      }
      dialog.querySelector('#offline-sale-saved-items-row').style.display = 'flex';
      dialog.querySelector('#offline-sale-saved-total-row').style.display = 'flex';
      dialog.querySelector('#offline-sale-saved-customer-row').style.display = 'flex';
    } else {
      getTransactionById(transactionId).then(function (tx) {
        if (!tx?.payload) {
          dialog.querySelector('#offline-sale-saved-items-row').style.display = 'none';
          dialog.querySelector('#offline-sale-saved-total-row').style.display = 'none';
          dialog.querySelector('#offline-sale-saved-customer-row').style.display = 'none';
          return;
        }
        const lines = getProductLines(tx.payload);
        itemsEl.textContent = lines.length + ' item(s)';
        totalEl.textContent = String(tx.payload.final_total || '0.00');
        const customerId = String(tx.payload.contact_id || '');
        if (customerId) {
          getRecord('customers', Number(customerId) || customerId).then(function (customer) {
            customerEl.textContent = getContactDisplayName(customer, 'Walk-in Customer');
          }).catch(function () {
            customerEl.textContent = 'Walk-in Customer';
          });
        } else {
          customerEl.textContent = 'Walk-in Customer';
        }
        dialog.querySelector('#offline-sale-saved-items-row').style.display = 'flex';
        dialog.querySelector('#offline-sale-saved-total-row').style.display = 'flex';
        dialog.querySelector('#offline-sale-saved-customer-row').style.display = 'flex';
      }).catch(function () {});
    }

    dialog.style.display = 'flex';
  }

  async function markSynced(id, result) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readwrite');
      const store = tx.objectStore(STORE);
      const request = store.get(id);
      request.onsuccess = function () {
        if (request.result) {
          const receipt = result?.receipt;
          const receiptHtml = typeof receipt === 'string' ? receipt : receipt?.html_content;
          if (receiptHtml) {
            putRecord('receipts', {
              transaction_id: id,
              html: receiptHtml,
              server_transaction_id: result.transaction_id || null,
              exact_server_layout: true,
              created_at: new Date().toISOString()
            }).catch(console.error);
          }

          // Keep synced transaction in IndexedDB until the user clears synced items
          const syncedAt = new Date().toISOString();
          request.result.status = 'synced';
          request.result.retryable = false;
          request.result.server_transaction_id = result.transaction_id || null;
          request.result.last_sync_error = null;
          request.result.synced_at = syncedAt;
          request.result.updated_at = syncedAt;
          store.put(request.result);

          preloadReferenceData().catch(console.error);
        }
      };
      tx.oncomplete = function () {
        clearRetryTimer();
        retryDelayIndex = 0;
        resolve();
      };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function markConflict(id, result) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readwrite');
      const store = tx.objectStore(STORE);
      const request = store.get(id);
      request.onsuccess = function () {
        if (request.result) {
          request.result.status = 'conflict';
          request.result.last_sync_error = result.message || 'Sync conflict';
          request.result.conflict_data = result;
          request.result.updated_at = new Date().toISOString();
          store.put(request.result);
        }
      };
      tx.oncomplete = function () { resolve(); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function markFailed(id, message, retryable) {
    const db = await openDB();
    let shouldRetry = false;
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readwrite');
      const store = tx.objectStore(STORE);
      const request = store.get(id);
      request.onsuccess = function () {
        if (request.result) {
          request.result.status = 'failed';
          request.result.sync_attempts = (request.result.sync_attempts || 0) + 1;
          shouldRetry = Boolean(retryable) && request.result.sync_attempts < 5;
          request.result.retryable = shouldRetry;
          request.result.last_sync_error = message;
          request.result.updated_at = new Date().toISOString();
          store.put(request.result);
        }
      };
      tx.oncomplete = function () {
        if (shouldRetry) scheduleRetry();
        resolve();
      };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function saveOfflineDraft(payload) {
    if (payload.status !== 'draft' && payload.status !== 'suspend' && payload.is_suspend !== '1') return;
    await putRecord('offline_drafts', {
      id: uuid(),
      server_id: payload.transaction_id || null,
      business_id: payload.business_id || null,
      location_id: payload.location_id || null,
      status: payload.status,
      payload: payload,
      updated_at: new Date().toISOString()
    });
  }

  function buildOfflineRow(product, rowCount) {
    const productId = product.product_id || product.id || '';
    const variationId = product.variation_id || product.id || '';
    const name = product.product_name || product.name || product.text || product.full_name || 'Product';
    const unitPrice = Number(product.sell_price_exc_tax || product.default_sell_price || product.sell_price || 0);
    const unitPriceIncTax = Number(product.sell_price_inc_tax || product.unit_price_inc_tax || unitPrice);
    const taxId = product.tax_id || '';
    const enableStock = product.enable_stock == 1 ? 1 : 0;
    const taxRate = Number(product.tax_percent || 0);
    const unitName = product.unit || '';
    const hasInlineStaff = !!document.querySelector('#pos_table thead .pos-th-staff');
    const hiddenTax = document.querySelector('#pos_table thead .pos-th-price')?.classList.contains('hide');
    const productMarkup = '<td><div style="display:flex;align-items:flex-start;gap:6px"><img src="/img/default.png" alt="" style="width:36px;height:36px;flex-shrink:0;border-radius:4px;object-fit:cover"><div style="min-width:0"><span class="tw-font-semibold tw-text-[13px] tw-leading-snug">' + String(name).replace(/[&<>]/g, '') + '</span><div class="tw-text-[11px] tw-text-slate-400">' + String(product.sub_sku || product.sku || '').replace(/[&<>]/g, '') + (enableStock ? ' · ' + Number(product.qty_available || 0) + ' ' + unitName : '') + '</div></div></div>' +
      '<input type="hidden" class="enable_sr_no" value="0"><input type="hidden" class="product_type" name="products[' + rowCount + '][product_type]" value="' + (product.type || product.product_type || 'single') + '">' +
      '<input type="hidden" class="product_id" name="products[' + rowCount + '][product_id]" value="' + productId + '"><input type="hidden" class="row_variation_id" name="products[' + rowCount + '][variation_id]" value="' + variationId + '"><input type="hidden" name="products[' + rowCount + '][enable_stock]" value="' + enableStock + '"><input type="hidden" name="products[' + rowCount + '][product_unit_id]" value="' + (product.unit_id || '') + '"><input type="hidden" class="base_unit_multiplier" name="products[' + rowCount + '][base_unit_multiplier]" value="1">' +
      '<input type="hidden" class="pos_unit_price" name="products[' + rowCount + '][unit_price]" value="' + unitPrice + '"><input type="hidden" class="row_discount_amount" name="products[' + rowCount + '][line_discount_amount]" value="0"><input type="hidden" name="products[' + rowCount + '][line_discount_type]" value="fixed"><input type="hidden" class="item_tax" name="products[' + rowCount + '][item_tax]" value="' + Math.max(0, unitPriceIncTax - unitPrice) + '"><select class="tax_id" name="products[' + rowCount + '][tax_id]" style="display:none"><option value="' + taxId + '" data-rate="' + taxRate + '" selected></option></select></td>';
    const staffCell = hasInlineStaff ? '<td></td>' : '';

    return '<tr class="product_row" data-row_index="' + rowCount + '">' + productMarkup +
      '<td class="v-center"><div class="input-group input-number"><span class="input-group-btn !tw-hidden md:!tw-table-cell"><button type="button" class="btn quantity-down"><i class="fa fa-minus"></i></button></span><input type="text" data-min="1" class="form-control pos_quantity input_number mousetrap input_quantity tw-text-center" name="products[' + rowCount + '][quantity]" value="1" data-allow-overselling="true" data-rule-required="true"><span class="input-group-btn !tw-hidden md:!tw-table-cell"><button type="button" class="btn quantity-up"><i class="fa fa-plus"></i></button></span></div><input type="hidden" name="products[' + rowCount + '][sub_unit_id]" value=""><span class="pos-unit-label">' + String(unitName).replace(/[&<>]/g, '') + '</span></td>' + staffCell +
      '<td class="' + (hiddenTax ? 'hide' : '') + '"><input type="text" name="products[' + rowCount + '][unit_price_inc_tax]" class="form-control pos_unit_price_inc_tax input_number" value="' + (hiddenTax ? unitPrice : unitPriceIncTax) + '"></td>' +
      '<td class="text-center"><input type="hidden" class="form-control pos_line_total" value="' + (hiddenTax ? unitPrice : unitPriceIncTax) + '"><span class="display_currency pos_line_total_text" data-currency_symbol="true">' + (hiddenTax ? unitPrice : unitPriceIncTax) + '</span></td>' +
      '<td class="text-center v-center"><button type="button" class="pos_remove_row tw-w-9 tw-h-9 tw-rounded-full tw-bg-red-100 tw-text-red-600 tw-inline-flex tw-items-center tw-justify-center tw-border-0" aria-label="Remove item"><i class="fa fa-trash"></i></button></td></tr>';
  }

  function requiresCachedServerRow(product, business) {
    return product?.type === 'combo'
      || product?.enable_sr_no == 1
      || product?.has_modifiers == 1
      || business?.enable_lot_number == 1
      || business?.enable_product_expiry == 1;
  }

  function getProductRowContext() {
    const status = document.getElementById('status')?.value || '';
    const directSale = document.querySelector('input[name="is_direct_sale"]')?.value === '1';
    const serialSale = document.querySelector('input[name="is_serial_no"]')?.value === '1';
    let priceGroup = document.getElementById('price_group')?.value || document.getElementById('default_price_group')?.value || '';
    const servicePriceGroup = document.getElementById('types_of_service_price_group')?.value;
    if (servicePriceGroup) priceGroup = servicePriceGroup;

    return {
      locationId: document.getElementById('location_id')?.value || '',
      customerId: document.getElementById('customer_id')?.value || '',
      priceGroup: priceGroup,
      directSale: directSale,
      serialSale: serialSale,
      salesOrder: document.getElementById('sale_type')?.value === 'sales_order',
      draft: status === 'quotation' || status === 'draft',
      disableQtyAlert: Boolean(document.getElementById('disable_qty_alert'))
    };
  }

  function productRowCacheId(variationId, context) {
    const rowContext = context || getProductRowContext();
    return [variationId, rowContext.locationId, rowContext.customerId, rowContext.priceGroup,
      rowContext.directSale ? 1 : 0, rowContext.serialSale ? 1 : 0,
      rowContext.salesOrder ? 1 : 0, rowContext.draft ? 1 : 0,
      rowContext.disableQtyAlert ? 1 : 0].map(function (value) {
      return encodeURIComponent(String(value == null ? '' : value));
    }).join('|');
  }

  async function getCachedProductRow(variationId) {
    const cachedRow = await getRecord('product_rows', productRowCacheId(variationId));
    if (cachedRow) return cachedRow;

    // Keep rows cached by earlier versions usable when no sale context was recorded.
    const legacyRow = await getRecord('product_rows', String(variationId));
    return legacyRow && !legacyRow.context_id ? legacyRow : null;
  }

  async function cacheSpecializedProductRow(product) {
    const variationId = product?.variation_id || product?.id;
    if (!variationId || isOffline()) return;

    const context = getProductRowContext();
    if (!context.locationId) return;
    const cacheId = productRowCacheId(variationId, context);
    if (productRowWarmups.has(cacheId)) return;
    if (await getRecord('product_rows', cacheId)) return;

    productRowWarmups.add(cacheId);
    try {
      const params = new URLSearchParams({
        product_row: '0',
        quantity: '1',
        customer_id: context.customerId,
        is_direct_sell: String(context.directSale),
        is_serial_no: String(context.serialSale),
        is_sales_order: String(context.salesOrder),
        is_draft: String(context.draft),
        disable_qty_alert: String(context.disableQtyAlert),
        price_group: context.priceGroup
      });
      const response = await fetch('/sells/pos/get_product_row/' + encodeURIComponent(variationId) + '/'
        + encodeURIComponent(context.locationId) + '?' + params.toString(), {
        credentials: 'same-origin',
        headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
      });
      if (!response.ok) return;

      const result = await response.json();
      if (!result.success || !result.html_content) return;

      const template = document.createElement('template');
      template.innerHTML = result.html_content;
      const row = template.content.querySelector('tr.product_row');
      const firstCell = row?.querySelector('td:first-child');
      if (result.html_modifier && firstCell) firstCell.insertAdjacentHTML('beforeend', result.html_modifier);

      await putRecord('product_rows', {
        id: cacheId,
        context_id: cacheId,
        variation_id: String(variationId),
        html: template.innerHTML,
        updated_at: new Date().toISOString()
      });
    } catch (error) {
      console.warn('Offline POS: Specialized product row cache failed', error);
    } finally {
      productRowWarmups.delete(cacheId);
    }
  }

  function describeSpecialProduct(product) {
    if (product?.type === 'combo') return 'combo';
    if (product?.enable_sr_no == 1) return 'serial-tracked';
    if (product?.has_modifiers == 1) return 'modifier-enabled';
    if (product?.enable_lot_number == 1 || product?.enable_product_expiry == 1) return 'lot/expiry-tracked';
    return 'specialized';
  }

  async function addOfflineProductRow(variationId, quantity) {
    const rowCount = parseInt(document.getElementById('product_row_count')?.value || '0', 10);
    const cachedRow = await getCachedProductRow(variationId);

    let html;
    const products = await getAllRecords('products');
    const product = products.find(function (item) {
      return String(item.variation_id || item.id) === String(variationId);
    }) || { variation_id: variationId, enable_stock: 0, name: 'Offline Product', sell_price: 0, sell_price_inc_tax: 0 };

    const settings = (await getAllRecords('business_settings'))[0];
    const business = settings?.business || {};
    const requiresServerRow = requiresCachedServerRow(product, business);

    if (!cachedRow?.html && requiresServerRow && !String(variationId).startsWith('local-variation-')) {
      throw new Error(product.name + ' is ' + describeSpecialProduct(product) + ' and needs its full POS row cached online before it can be sold offline. Open this product while online once, then retry.');
    }

    if (cachedRow?.html) {
      html = cachedRow.html.replace(/products\[(\d+)\]/g, 'products[' + rowCount + ']')
        .replace(/row_edit_product_price_modal_(\d+)/g, 'row_edit_product_price_modal_' + rowCount)
        .replace(/row_edit_product_price_modal/g, 'row_edit_product_price_modal');
    } else {
      html = buildOfflineRow(product, rowCount);
    }

    if (typeof pos_insert_product_row === 'function') {
      pos_insert_product_row({ success: true, html_content: html, enable_sr_no: '0' });
    } else {
      document.querySelector('#pos_table tbody')?.insertAdjacentHTML('beforeend', html);
    }
    const insertedRow = document.querySelector('#pos_table tbody tr.product_row:last-child');
    const quantityInput = insertedRow?.querySelector('.pos_quantity');
    if (quantityInput && Number(quantity || 1) !== 1) {
      quantityInput.value = String(quantity);
      quantityInput.dispatchEvent(new Event('change', { bubbles: true }));
    }
    await saveOfflineCartSnapshot();
  }

  async function validateOfflineCreditLimit(payload) {
    if (!payload || payload.is_credit_sale == 1) return;

    const customerId = payload.contact_id;
    if (!customerId) return;

    const customers = await getAllRecords('customers');
    const customer = customers.find(function (item) {
      return String(item.id) === String(customerId);
    });
    if (!customer || customer.credit_limit == null || customer.credit_limit === '') return;

    const finalTotal = Number(String(payload.final_total || 0).replace(/,/g, '').trim());
    const creditLimit = Number(String(customer.credit_limit).replace(/,/g, '').trim());
    const payments = Array.isArray(payload.payment) ? payload.payment : Object.values(payload.payment || {});
    const paid = payments.reduce(function (sum, payment) {
      return sum + Number(String(payment?.amount || 0).replace(/,/g, '').trim());
    }, 0);
    const unpaid = Math.max(0, finalTotal - paid);
    const existingBalance = Number(String(customer.balance || 0).replace(/,/g, '').trim());
    const totalOutstanding = Math.max(0, existingBalance) + unpaid;

    if (totalOutstanding > creditLimit) {
      throw new Error('Customer credit limit exceeded. Maximum allowed credit: ' + creditLimit + '. Current outstanding including this sale: ' + totalOutstanding + '.');
    }
  }

  async function saveOfflineSale(form) {
    const payload = formToObject(form);
    if (!payload.status) payload.status = 'final';
    const result = await queueOfflineSale(payload);
    closePaymentModal();
    if (typeof window.reset_pos_form === 'function') window.reset_pos_form();
    else form.reset();
    if (typeof window.enable_pos_form_actions === 'function') window.enable_pos_form_actions();
    if (window.toastr) toastr.success(result.msg || 'Sale saved offline.');
    updateBanner();
    showOfflineSaleSaved(result.client_uuid, { payload: payload });
    return result;
  }

  async function queueOfflineSale(payload) {
    payload = normalizeOfflinePayload(payload);
    try {
      await validateOfflineCreditLimit(payload);
    } catch (error) {
      throw error;
    }
    const transaction = {
      id: uuid(),
      business_id: document.body.dataset.businessId || null,
      location_id: payload.location_id || null,
      payload: payload,
      status: 'pending',
      sync_attempts: 0,
      last_sync_error: null,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    };
    await putTransaction(transaction);

    const offlineReceipt = await buildConfiguredOfflineReceipt(transaction);
    await putRecord('receipts', {
      transaction_id: transaction.id,
      html: offlineReceipt,
      server_transaction_id: null,
      created_at: transaction.created_at
    });
    await saveOfflineDraft(payload);
    if ('serviceWorker' in navigator && 'SyncManager' in window) {
      navigator.serviceWorker.ready.then(function (registration) {
        registration.sync.register('pos-sync').catch(console.error);
      }).catch(console.error);
    }

    window.dispatchEvent(new CustomEvent('pos:offline:sale-saved', { detail: transaction }));
    return {
      success: 1,
      offline: true,
      msg: 'Sale saved offline. It will sync when the connection returns.',
      receipt: { is_enabled: false },
      client_uuid: transaction.id
    };
  }

  function populateContactForm(form, contact) {
    Array.from(form.elements).forEach(function (field) {
      if (!field.name) return;
      const name = field.name.replace(/\[\]$/, '');
      const value = contact[name];
      if (value == null) return;

      if (field.type === 'radio') {
        field.checked = String(value) === field.value;
      } else if (field.type === 'checkbox') {
        field.checked = Array.isArray(value) ? value.map(String).includes(field.value) : Boolean(value);
      } else if (field instanceof HTMLSelectElement && field.multiple) {
        const selected = (Array.isArray(value) ? value : [value]).map(String);
        Array.from(field.options).forEach(function (option) { option.selected = selected.includes(option.value); });
      } else if (field.type !== 'file') {
        field.value = Array.isArray(value) ? value[0] : value;
      }
    });
  }

  function populateFormFields(form, data) {
    if (!form || !data) return;
    const flat = flattenPayload(data);
    Array.from(form.elements).forEach(function (field) {
      if (!field.name || field.name === '_token' || field.name === '_method' || field.type === 'file') return;
      const baseName = field.name.replace(/\[\]$/, '');
      const rawValue = field.name in data
        ? data[field.name]
        : (baseName in data ? data[baseName] : (field.name in flat ? flat[field.name] : (baseName in flat ? flat[baseName] : undefined)));
      if (rawValue == null) return;

      if (field.type === 'radio') {
        field.checked = String(rawValue) === field.value;
      } else if (field.type === 'checkbox') {
        field.checked = Array.isArray(rawValue)
          ? rawValue.map(String).includes(field.value)
          : (String(rawValue) === '1' || rawValue === true || String(rawValue) === field.value);
      } else if (field instanceof HTMLSelectElement && field.multiple) {
        const selected = (Array.isArray(rawValue) ? rawValue : [rawValue]).map(String);
        Array.from(field.options).forEach(function (option) { option.selected = selected.includes(option.value); });
      } else {
        field.value = Array.isArray(rawValue) ? rawValue[0] : rawValue;
      }
      if (window.jQuery && (field.classList.contains('select2') || field.type === 'checkbox')) {
        if (field.type === 'checkbox' && window.jQuery(field).data('iCheck')) {
          window.jQuery(field).iCheck(field.checked ? 'check' : 'uncheck');
        } else if (field.classList.contains('select2')) {
          window.jQuery(field).trigger('change');
        }
      }
    });
  }

  async function openContactMutationEditor(mutation) {
    const cachedCustomer = await getRecord('customers', mutation.local_contact_id);
    const customer = {
      ...cachedCustomer,
      ...mutation.contact,
      id: mutation.local_contact_id,
      type: mutation.contact?.type || cachedCustomer?.type || 'customer'
    };

    const existingModal = document.querySelector('.contact_modal');
    const liveCreateForm = existingModal?.querySelector('form#quick_add_contact');
    if (mutation.action === 'create' && liveCreateForm) {
      liveCreateForm.reset();
      liveCreateForm.dataset.offlineContactMutationId = mutation.id;
      delete liveCreateForm.dataset.offlineMutationId;
      populateFormFields(liveCreateForm, customer);
      if (window.jQuery) {
        const $modal = window.jQuery(existingModal);
        $modal.one('shown.bs.modal', function () {
          populateFormFields(liveCreateForm, customer);
        });
        $modal.modal('show');
      } else {
        existingModal.style.display = 'block';
      }
      return;
    }

    let templateRecord = await getRecord('sync_metadata', 'offline_customer_create_form');
    if (!templateRecord?.value && !isOffline()) {
      const response = await fetch('/contacts/create?type=customer', { credentials: 'same-origin' });
      if (response.ok) {
        templateRecord = { value: await response.text() };
        await putRecord('sync_metadata', {
          key: 'offline_customer_create_form',
          value: templateRecord.value,
          updated_at: new Date().toISOString()
        });
      }
    }

    const html = buildOfflineEditForm(templateRecord?.value, customer);
    if (!html) throw new Error('The customer form is not cached. Open the customer form online, then try again.');

    let modal = existingModal;
    if (!modal) {
      modal = document.createElement('div');
      modal.className = 'modal fade contact_modal';
      modal.tabIndex = -1;
      document.body.appendChild(modal);
    }
    if (window.jQuery) window.jQuery(modal).html(html);
    else modal.innerHTML = html;
    const form = modal.querySelector('#contact_edit_form');
    if (!form) throw new Error('Could not prepare the customer correction form.');
    form.dataset.offlineContactMutationId = mutation.id;
    form.dataset.offlineMutationId = mutation.id;
    populateContactForm(form, customer);

    if (window.jQuery) window.jQuery(modal).modal('show');
    else modal.style.display = 'block';
  }

  async function openProductMutationEditor(mutation) {
    let templateRecord = await getRecord('sync_metadata', 'offline_product_create_form');
    if (!isOffline()) {
      const response = await fetch('/products/quick_add?product_for=pos', {
        headers: { 'Accept': 'text/html', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });
      if (response.ok) {
        templateRecord = { value: await response.text() };
        await putRecord('sync_metadata', {
          key: 'offline_product_create_form',
          value: templateRecord.value,
          updated_at: new Date().toISOString()
        });
      }
    }
    if (!templateRecord?.value) {
      throw new Error('The product form is not cached. Open the quick-add product modal online once, then try again.');
    }

    let modal = document.querySelector('.quick_add_product_modal');
    if (!modal) {
      modal = document.createElement('div');
      modal.className = 'modal fade quick_add_product_modal';
      modal.tabIndex = -1;
      document.body.appendChild(modal);
    }

    if (window.jQuery) {
      const $modal = window.jQuery(modal);
      $modal.html(templateRecord.value);
      const form = modal.querySelector('#quick_add_product_form');
      if (!form) throw new Error('Could not prepare the product form.');
      form.dataset.offlineProductMutationId = mutation.id;
      populateFormFields(form, mutation.product);
      $modal.one('shown.bs.modal', function () {
        populateFormFields(form, mutation.product);
      });
      $modal.modal('show');
    } else {
      modal.innerHTML = templateRecord.value;
      const form = modal.querySelector('#quick_add_product_form');
      if (!form) throw new Error('Could not prepare the product form.');
      form.dataset.offlineProductMutationId = mutation.id;
      populateFormFields(form, mutation.product);
      modal.style.display = 'block';
    }
  }

  async function openSaleMutationEditor(transaction) {
    const form = document.getElementById('add_pos_sell_form');
    if (!form) throw new Error('Open /pos/create to load and save this sale manually.');

    const payload = transaction.payload || {};
    const cachedProducts = await getAllRecords('products');
    const customers = await getAllRecords('customers');

    if (payload.contact_id) {
      const customerSelect = document.getElementById('customer_id');
      if (customerSelect) {
        let option = Array.from(customerSelect.options).find(function (opt) {
          return String(opt.value) === String(payload.contact_id);
        });
        if (!option) {
          const customer = customers.find(function (c) { return String(c.id) === String(payload.contact_id); });
          option = document.createElement('option');
          option.value = payload.contact_id;
          option.textContent = customer?.name || customer?.supplier_business_name || ('Customer ' + payload.contact_id);
          customerSelect.appendChild(option);
        }
        customerSelect.value = String(payload.contact_id);
        if (window.jQuery) window.jQuery(customerSelect).trigger('change');
      }
    }

    const tbody = document.querySelector('#pos_table tbody');
    const lines = getProductLines(payload);
    if (tbody && lines.length) {
      tbody.innerHTML = '';
      let rowIndex = 0;
      for (const line of lines) {
        const cached = cachedProducts.find(function (p) {
          return String(p.variation_id || p.id) === String(line.variation_id || line.product_id);
        });
        const merged = {
          ...(cached || {}),
          product_id: line.product_id || cached?.product_id || '',
          variation_id: line.variation_id || cached?.variation_id || '',
          name: cached?.name || line.product_name || line.name || ('Product ' + (line.product_id || '')),
          sell_price_exc_tax: line.unit_price ?? cached?.sell_price_exc_tax ?? 0,
          sell_price_inc_tax: line.unit_price_inc_tax ?? cached?.sell_price_inc_tax ?? 0,
          tax_id: line.tax_id ?? cached?.tax_id ?? '',
          enable_stock: line.enable_stock ?? cached?.enable_stock ?? 0,
          type: line.product_type || cached?.type || 'single'
        };
        tbody.insertAdjacentHTML('beforeend', buildOfflineRow(merged, rowIndex));
        const row = tbody.querySelector('tr.product_row:last-child');
        if (row) {
          const qtyInput = row.querySelector('.pos_quantity');
          if (qtyInput && line.quantity != null) qtyInput.value = line.quantity;
          const discountInput = row.querySelector('.row_discount_amount');
          if (discountInput && line.line_discount_amount != null) discountInput.value = line.line_discount_amount;
          const discountType = row.querySelector('[name$="[line_discount_type]"]');
          if (discountType && line.line_discount_type) discountType.value = line.line_discount_type;
          const unitPrice = row.querySelector('.pos_unit_price');
          if (unitPrice && line.unit_price != null) unitPrice.value = line.unit_price;
          const unitPriceInc = row.querySelector('.pos_unit_price_inc_tax');
          if (unitPriceInc && line.unit_price_inc_tax != null) unitPriceInc.value = line.unit_price_inc_tax;
        }
        rowIndex++;
      }
      const rowCount = document.getElementById('product_row_count');
      if (rowCount) rowCount.value = String(rowIndex);
    }

    const scalarFields = [
      'discount_amount', 'discount_type', 'tax_rate_id', 'shipping_charges',
      'shipping_details', 'shipping_address', 'shipping_status', 'delivered_to',
      'sale_note', 'staff_note', 'rp_redeemed', 'rp_redeemed_amount'
    ];
    scalarFields.forEach(function (fieldName) {
      if (payload[fieldName] == null) return;
      const field = form.elements.namedItem(fieldName);
      if (field && typeof field.value !== 'undefined') {
        field.value = payload[fieldName];
        if (window.jQuery && field.classList?.contains('select2')) {
          window.jQuery(field).trigger('change');
        }
      }
    });

    const payments = Array.isArray(payload.payment) ? payload.payment : Object.values(payload.payment || {});
    if (payments.length && payments[0]) {
      const firstRow = document.querySelector('#payment_rows_div .payment_row');
      if (firstRow) {
        const amountInput = firstRow.querySelector('.payment-amount');
        if (amountInput && payments[0].amount != null) amountInput.value = payments[0].amount;
        const methodSelect = firstRow.querySelector('.payment_types_dropdown');
        if (methodSelect && payments[0].method) {
          methodSelect.value = payments[0].method;
          if (window.jQuery) window.jQuery(methodSelect).trigger('change');
        }
        const accountSelect = firstRow.querySelector('select.account-dropdown, select[name$="[account_id]"]');
        if (accountSelect && payments[0].account_id != null && payments[0].account_id !== '') {
          accountSelect.value = String(payments[0].account_id);
          if (window.jQuery) window.jQuery(accountSelect).val(String(payments[0].account_id)).trigger('change');
        } else if (methodSelect) {
          syncPaymentAccountForMethod(methodSelect, false);
        }
      }
    }

    form.dataset.offlineSaleMutationId = transaction.id;
    if (typeof window.pos_sync_empty_state === 'function') window.pos_sync_empty_state();
    if (typeof window.pos_total_row === 'function') window.pos_total_row();
    if (window.toastr) {
      toastr.info('Offline sale loaded into POS. Review the items and save manually.');
    }
  }

  async function queueOfflineContact(form, requestPath, mutationId) {
    const fields = formToObject(form);
    const existingMutation = mutationId ? await getRecord('offline_contacts', mutationId) : null;
    const pathId = String(requestPath || '').match(/^\/contacts\/([^/]+)$/)?.[1];
    const rawContactId = fields.hidden_id || pathId || null;
    const contactId = rawContactId ? (Number(rawContactId) || rawContactId) : null;
    delete fields._token;
    delete fields._method;
    delete fields.hidden_id;

    const action = existingMutation?.action || (contactId && !String(contactId).startsWith('local-') ? 'update' : 'create');
    const localContactId = existingMutation?.local_contact_id || (action === 'update' ? contactId : 'local-' + uuid());
    const existing = await getRecord('customers', localContactId);
    const name = [fields.prefix, fields.first_name, fields.middle_name, fields.last_name]
      .filter(Boolean).join(' ').trim() || fields.name || fields.supplier_business_name || '';
    const contact = {
      ...existing,
      ...fields,
      id: localContactId,
      name: name,
      text: name,
      supplier_business_name: fields.supplier_business_name || existing?.supplier_business_name || '',
      business_id: document.body.dataset.businessId || existing?.business_id || null,
      updated_at: new Date().toISOString()
    };

    const mutations = await getAllRecords('offline_contacts');
    let mutation = existingMutation || mutations.find(function (item) {
      return item.local_contact_id === localContactId && item.status !== 'synced';
    });
    if (!mutation) {
      mutation = {
        id: uuid(),
        local_contact_id: localContactId,
        contact_id: action === 'update' ? contactId : null,
        action: action,
        status: 'pending',
        sync_attempts: 0,
        created_at: new Date().toISOString()
      };
    }
    mutation.action = action === 'update' && mutation.action === 'create' ? 'create' : action;
    mutation.contact_id = mutation.action === 'update' ? contactId : null;
    mutation.contact = fields;
    mutation.status = 'pending';
    mutation.retryable = false;
    mutation.last_sync_error = null;
    mutation.updated_at = new Date().toISOString();
    contact.pending_sync_id = mutation.id;

    await putRecord('customers', contact);
    await putRecord('offline_contacts', mutation);

    return {
      success: true,
      msg: action === 'create' ? 'Customer saved offline and will sync when online.' : 'Customer changes saved offline and will sync when online.',
      data: contact,
      offline: true
    };
  }

  function cacheCustomerRows(response) {
    const rows = Array.isArray(response?.data) ? response.data : [];
    rows.forEach(function (row) {
      const editLink = String(row.action || '').match(/\/contacts\/(\d+)\/edit/);
      const rawId = row.id || editLink?.[1];
      if (!rawId) return;
      const id = Number(rawId) || rawId;
      getRecord('customers', id).then(function (existing) {
        if (existing?.pending_sync_id) return;
        putRecord('customers', {
          ...existing,
          ...row,
          id: id,
          updated_at: new Date().toISOString()
        }).catch(console.error);
      }).catch(console.error);
    });
  }

  function offlineContactAction(contact) {
    const id = encodeURIComponent(contact.id);
    return '<div class="btn-group"><a href="/contacts/' + id + '/edit" class="btn btn-xs btn-primary edit_contact_button" aria-label="Edit customer">Edit</a></div>';
  }

  function toOfflineDataTableResponse(customers, requestData) {
    const data = typeof requestData === 'string'
      ? Object.fromEntries(new URLSearchParams(requestData).entries())
      : (requestData || {});
    const query = String(data.search?.value || '').toLowerCase();
    const filtered = customers.filter(function (customer) {
      return !query || [customer.contact_id, customer.name, customer.supplier_business_name, customer.email, customer.mobile]
        .filter(Boolean).join(' ').toLowerCase().includes(query);
    });
    const start = Math.max(0, Number(data.start || 0));
    const length = Math.max(1, Number(data.length || 25));
    const rows = filtered.slice(start, start + length).map(function (customer) {
      const address = customer.address || [customer.address_line_1, customer.address_line_2, customer.city, customer.state, customer.country, customer.zip_code]
        .filter(Boolean).join(', ');
      return {
        ...customer,
        action: customer.action || offlineContactAction(customer),
        supplier_business_name: customer.supplier_business_name || '',
        name: customer.name || '',
        email: customer.email || '',
        tax_number: customer.tax_number || '',
        credit_limit: customer.credit_limit || '',
        pay_term: customer.pay_term || '',
        opening_balance: customer.opening_balance || '',
        balance: customer.balance || '',
        created_at: customer.created_at || customer.updated_at || '',
        customer_group: customer.customer_group || '',
        address: address,
        mobile: customer.mobile || '',
        due: customer.due || '',
        return_due: customer.return_due || ''
      };
    });
    return {
      draw: Number(data.draw || 1),
      recordsTotal: customers.length,
      recordsFiltered: filtered.length,
      data: rows
    };
  }

  async function cacheCustomerCreateForm() {
    if (isOffline() || !('fetch' in window)) return;
    try {
      const response = await fetch('/contacts/create?type=customer', {
        headers: { 'Accept': 'text/html', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });
      if (response.ok) {
        await putRecord('sync_metadata', {
          key: 'offline_customer_create_form',
          value: await response.text(),
          updated_at: new Date().toISOString()
        });
      }
    } catch (error) {
      console.warn('Offline POS: Could not cache customer form', error);
    }
  }

  function parsePosNumber(value) {
    if (value == null || value === '') return 0;
    if (typeof value === 'number') return Number.isFinite(value) ? value : 0;
    if (typeof window.__num_uf === 'function') {
      const parsed = window.__num_uf(String(value).trim());
      return Number.isFinite(parsed) ? parsed : 0;
    }
    const cleaned = String(value).replace(/,/g, '').trim();
    const parsed = Number(cleaned);
    return Number.isFinite(parsed) ? parsed : 0;
  }

  async function queueOfflineProduct(productForm) {
    const productData = formToObject(productForm);
    delete productData._token;

    const formData = new FormData(productForm);
    const locations = formData.getAll('product_locations[]').filter(Boolean);
    if (locations.length) {
      productData.product_locations = locations;
    } else {
      delete productData.product_locations;
    }
    const subUnits = formData.getAll('sub_unit_ids[]').filter(Boolean);
    if (subUnits.length) {
      productData.sub_unit_ids = subUnits;
    } else {
      delete productData.sub_unit_ids;
    }

    productData.type = productData.type || 'single';
    productData.business_id = document.body.dataset.businessId || null;
    productData.created_by = document.body.dataset.userId || null;
    productData.enable_stock = productForm.querySelector('input[name="enable_stock"]')?.checked ? '1' : '0';
    productData.enable_sr_no = productForm.querySelector('input[name="enable_sr_no"]')?.checked ? '1' : '0';
    if (!productForm.querySelector('input[name="not_for_selling"]')?.checked) {
      delete productData.not_for_selling;
    }

    const name = String(productData.name || '').trim();
    if (!name) {
      throw new Error('Product name is required.');
    }
    productData.name = name;

    const localProductId = 'local-product-' + uuid();
    const localVariationId = 'local-variation-' + uuid();
    const mutationId = uuid();

    const taxSelect = productForm.querySelector('select[name="tax"]');
    const selectedTaxOption = taxSelect && taxSelect.selectedIndex >= 0 ? taxSelect.options[taxSelect.selectedIndex] : null;
    const taxPercent = parsePosNumber(selectedTaxOption?.dataset?.rate || 0);

    const unitSelect = productForm.querySelector('select[name="unit_id"]');
    const selectedUnitOption = unitSelect && unitSelect.selectedIndex >= 0 ? unitSelect.options[unitSelect.selectedIndex] : null;
    const unitLabel = selectedUnitOption && selectedUnitOption.value ? selectedUnitOption.textContent.trim() : '';

    let sellPriceExc = parsePosNumber(productData.single_dsp);
    let sellPriceInc = parsePosNumber(productData.single_dsp_inc_tax);
    if (sellPriceInc <= 0 && sellPriceExc > 0) {
      sellPriceInc = sellPriceExc + (sellPriceExc * taxPercent / 100);
    } else if (sellPriceExc <= 0 && sellPriceInc > 0) {
      sellPriceExc = taxPercent > 0 ? sellPriceInc / (1 + taxPercent / 100) : sellPriceInc;
    }

    const currentLocationId = document.getElementById('location_id')?.value || '';
    const openingStockEntry = productData.opening_stock && currentLocationId
      ? productData.opening_stock[currentLocationId]
      : null;
    const openingQty = openingStockEntry ? parsePosNumber(openingStockEntry.quantity) : 0;

    const cachedProduct = {
      id: localVariationId,
      product_id: localProductId,
      variation_id: localVariationId,
      name: name,
      product_name: name,
      text: name + (productData.sku ? ' (' + productData.sku + ')' : ''),
      sku: String(productData.sku || '').trim(),
      sub_sku: String(productData.sku || '').trim(),
      variation: '',
      type: productData.type,
      category_id: productData.category_id || null,
      sub_category_id: productData.sub_category_id || null,
      brand_id: productData.brand_id || null,
      unit_id: productData.unit_id || '',
      unit: unitLabel,
      tax_id: productData.tax || '',
      tax_percent: taxPercent,
      enable_stock: productData.enable_stock === '1' ? 1 : 0,
      enable_sr_no: productData.enable_sr_no === '1' ? 1 : 0,
      has_modifiers: 0,
      qty_available: productData.enable_stock === '1' ? openingQty : 0,
      server_qty_available: productData.enable_stock === '1' ? openingQty : 0,
      sell_price: sellPriceExc,
      sell_price_exc_tax: sellPriceExc,
      default_sell_price: sellPriceExc,
      unit_price: sellPriceExc,
      sell_price_inc_tax: sellPriceInc,
      unit_price_inc_tax: sellPriceInc,
      pending_sync_id: mutationId,
      updated_at: new Date().toISOString()
    };

    const offlineProduct = {
      id: mutationId,
      local_product_id: localProductId,
      local_variation_id: localVariationId,
      product: productData,
      status: 'pending',
      retryable: false,
      sync_attempts: 0,
      last_sync_error: null,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    };

    await putRecord('products', cachedProduct);
    await putRecord(PRODUCT_STORE, offlineProduct);

    return {
      success: 1,
      offline: true,
      msg: 'Product saved offline. It will sync when the connection returns.',
      product: { ...cachedProduct, id: localProductId },
      variation: { ...cachedProduct, id: localVariationId, product_id: localProductId },
      locations: locations
    };
  }

  async function cacheProductCreateForm() {
    if (isOffline() || !('fetch' in window) || !document.querySelector('.pos_add_quick_product')) return;
    try {
      const response = await fetch('/products/quick_add?product_for=pos', {
        headers: { 'Accept': 'text/html', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });
      if (response.ok) {
        await putRecord('sync_metadata', {
          key: 'offline_product_create_form',
          value: await response.text(),
          updated_at: new Date().toISOString()
        });
      }
    } catch (error) {
      console.warn('Offline POS: Could not cache product form', error);
    }
  }

  function buildOfflineEditForm(template, customer) {
    if (!template || !customer) return null;
    const parsed = new DOMParser().parseFromString(template, 'text/html');
    const form = parsed.querySelector('form#quick_add_contact, form#contact_add_form');
    if (!form) return null;

    form.id = 'contact_edit_form';
    form.action = '/contacts/' + encodeURIComponent(customer.id);
    form.method = 'post';
    let method = form.querySelector('input[name="_method"]');
    if (!method) {
      method = parsed.createElement('input');
      method.type = 'hidden';
      method.name = '_method';
      form.appendChild(method);
    }
    method.value = 'PUT';

    let hiddenId = form.querySelector('#hidden_id');
    if (!hiddenId) {
      hiddenId = parsed.createElement('input');
      hiddenId.type = 'hidden';
      hiddenId.id = 'hidden_id';
      hiddenId.name = 'hidden_id';
      form.appendChild(hiddenId);
    }
    hiddenId.value = customer.id;

    const values = {
      type: customer.type || 'customer',
      contact_id: customer.contact_id,
      customer_group_id: customer.customer_group_id,
      supplier_business_name: customer.supplier_business_name,
      prefix: customer.prefix,
      first_name: customer.first_name || customer.name,
      middle_name: customer.middle_name,
      last_name: customer.last_name,
      mobile: customer.mobile,
      alternate_number: customer.alternate_number,
      landline: customer.landline,
      email: customer.email,
      tax_number: customer.tax_number,
      address_line_1: customer.address_line_1,
      address_line_2: customer.address_line_2,
      city: customer.city,
      state: customer.state,
      country: customer.country,
      zip_code: customer.zip_code,
      shipping_address: customer.shipping_address,
      credit_limit: customer.credit_limit,
      pay_term_number: customer.pay_term_number,
      pay_term_type: customer.pay_term_type
    };
    Object.entries(values).forEach(function (entry) {
      const field = form.elements.namedItem(entry[0]);
      if (!field || entry[1] == null) return;
      if (field instanceof RadioNodeList) {
        Array.from(field).forEach(function (radio) { radio.checked = radio.value === String(entry[1]); });
      } else {
        field.value = entry[1];
      }
    });
    const contactType = customer.contact_type || 'individual';
    const radio = form.querySelector('input[name="contact_type_radio"][value="' + contactType + '"]');
    if (radio) radio.checked = true;

    return form.closest('.modal-dialog')?.outerHTML || form.outerHTML;
  }

  function initOfflineCartHooks() {
    if (!window.jQuery) return;

    const $ = window.jQuery;
    const originalAjax = $.ajax;
    loadCachedPaymentAccounts().catch(console.error);

    $(document).on('change', '.payment_types_dropdown', function () {
      if (!isOffline()) return;
      syncPaymentAccountForMethod(this, false);
    });
    $(document).on('shown.bs.modal', '#modal_payment', function () {
      if (!isOffline()) return;
      this.querySelectorAll('.payment_types_dropdown').forEach(function (select) {
        syncPaymentAccountForMethod(select, true);
      });
    });

    $(document).on('shown.bs.tab', 'a[href="#tab_offline"], a[href="#tab_offline_sidebar"]', function () {
      renderOfflineTransactions(this.getAttribute('href').slice(1));
    });
    $(document).on('show.bs.modal', '#recent_transactions_modal', function () {
      if (isOffline()) {
        $(this).find('a[href="#tab_offline"]').tab('show');
        renderOfflineTransactions();
      }
    });

    $.ajax = function (options) {
      const form = document.getElementById('add_pos_sell_form');
      const method = String(options?.method || options?.type || 'GET').toUpperCase();
      let requestPath = '';
      let formPath = '';
      try {
        requestPath = new URL(options?.url || window.location.href, window.location.href).pathname;
        formPath = form ? new URL(form.action, window.location.href).pathname : '';
      } catch (error) {
        requestPath = '';
      }

      let requestUrl;
      try {
        requestUrl = new URL(options?.url || window.location.href, window.location.href);
      } catch (error) {
        requestUrl = new URL(window.location.href);
      }
      const requestData = typeof options?.data === 'string'
        ? Object.fromEntries(new URLSearchParams(options.data).entries())
        : (options?.data || {});
      const requestType = requestUrl.searchParams.get('type') || requestData.type;

      if (options && typeof options === 'object' && !isOffline() && method === 'GET'
        && requestPath.endsWith('/products/quick_add')) {
        const originalSuccess = options.success;
        options.success = function (html) {
          if (typeof html === 'string' && html.includes('quick_add_product_form')) {
            putRecord('sync_metadata', {
              key: 'offline_product_create_form',
              value: html,
              updated_at: new Date().toISOString()
            }).catch(console.error);
          }
          if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
        };
      }

      if (options && typeof options === 'object' && !isOffline() && method === 'GET'
        && requestPath === '/contacts' && requestType === 'customer') {
        const originalSuccess = options.success;
        options.success = function (result) {
          cacheCustomerRows(result);
          if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
        };
      }

      if (options && typeof options === 'object' && !isOffline() && method === 'POST') {
        const manualContactForm = Array.from(document.querySelectorAll('form#quick_add_contact, form#contact_add_form, form#contact_edit_form'))
          .find(function (candidate) {
            return candidate.dataset.offlineContactMutationId
              && new URL(candidate.action, window.location.href).pathname === requestPath;
          });
        if (manualContactForm) {
          const mutationId = manualContactForm.dataset.offlineContactMutationId;
          const originalSuccess = options.success;
          options.success = function (result) {
            if (result?.success) {
              const contactId = result.data?.id || result.contact_id;
              if (contactId) {
                getRecord('offline_contacts', mutationId).then(function (mutation) {
                  if (!mutation) return;
                  return reconcileSyncedContact(mutation, { contact_id: contactId, data: result.data });
                }).then(function () {
                  delete manualContactForm.dataset.offlineContactMutationId;
                  delete manualContactForm.dataset.offlineMutationId;
                  updateBanner();
                  syncPending();
                }).catch(console.error);
              }
            }
            if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
          };
        }

        const manualProductForm = document.getElementById('quick_add_product_form');
        if (manualProductForm && manualProductForm.dataset.offlineProductMutationId && requestPath.endsWith('/products/save_quick_product')) {
          const mutationId = manualProductForm.dataset.offlineProductMutationId;
          const originalSuccess = options.success;
          const originalError = options.error;
          options.success = function (result) {
            if (result?.success && result.product?.id && result.variation?.id) {
              getRecord(PRODUCT_STORE, mutationId).then(function (mutation) {
                if (!mutation) return;
                return reconcileSyncedProduct(mutation, result);
              }).then(function () {
                delete manualProductForm.dataset.offlineProductMutationId;
                updateBanner();
                syncPending();
              }).catch(console.error);
            } else {
              const submitButton = manualProductForm.querySelector('button[type="submit"]');
              if (submitButton) submitButton.disabled = false;
            }
            if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
          };
          options.error = function (xhr) {
            const submitButton = manualProductForm.querySelector('button[type="submit"]');
            if (submitButton) submitButton.disabled = false;
            const message = xhr?.responseJSON?.msg || xhr?.responseJSON?.message || 'Could not save product. Check the fields and try again.';
            if (window.toastr) toastr.error(message);
            if (typeof originalError === 'function') originalError.apply(this, arguments);
          };
        }

        if (form && form.dataset.offlineSaleMutationId && requestPath === formPath) {
          const saleId = form.dataset.offlineSaleMutationId;
          const originalSuccess = options.success;
          options.success = function (result) {
            if (result?.success == 1) {
              markSynced(saleId, result).then(function () {
                delete form.dataset.offlineSaleMutationId;
                updateBanner();
              }).catch(console.error);
            }
            if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
          };
        }
      }

      const correctionForm = Array.from(document.querySelectorAll('form#quick_add_contact, form#contact_add_form, form#contact_edit_form'))
        .find(function (candidate) {
          return candidate.dataset.offlineMutationId
            && !candidate.dataset.offlineContactMutationId
            && new URL(candidate.action, window.location.href).pathname === requestPath;
        });
      if (options && typeof options === 'object' && method === 'POST' && correctionForm) {
        const deferred = $.Deferred();
        queueOfflineContact(correctionForm, requestPath, correctionForm.dataset.offlineMutationId).then(async function () {
          await syncOfflineContacts();
          const mutation = await getRecord('offline_contacts', correctionForm.dataset.offlineMutationId);
          if (mutation?.status !== 'synced') {
            const message = mutation?.last_sync_error || 'Customer changes are still waiting to sync.';
            if (typeof options.error === 'function') options.error(null, 'error', message);
            await showSyncModal();
            deferred.reject(new Error(message));
            return;
          }

          const serverContactId = mutation.server_contact_id || mutation.contact_id || mutation.local_contact_id;
          const contact = await getRecord('customers', serverContactId);
          const result = { success: true, data: contact };
          if (typeof options.success === 'function') options.success(result, 'success', null);
          if (typeof options.complete === 'function') options.complete(null, 'success');
          await showSyncModal();
          deferred.resolve(result);
        }).catch(function (error) {
          if (typeof options.error === 'function') options.error(null, 'error', error.message);
          if (typeof options.complete === 'function') options.complete(null, 'error');
          deferred.reject(error);
        });
        return deferred.promise();
      }

      if (options && typeof options === 'object' && isOffline()) {
        if (method === 'GET' && requestPath === '/contacts' && requestType === 'customer') {
          const deferred = $.Deferred();
          getAllRecords('customers').then(function (customers) {
            const result = toOfflineDataTableResponse(customers, options.data);
            if (typeof options.success === 'function') options.success(result, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve(result);
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'GET' && requestPath === '/contacts/create' && requestUrl.searchParams.get('type') === 'customer') {
          const deferred = $.Deferred();
          getRecord('sync_metadata', 'offline_customer_create_form').then(function (cached) {
            if (cached?.value) {
              if (typeof options.success === 'function') options.success(cached.value, 'success', null);
              if (typeof options.complete === 'function') options.complete(null, 'success');
              deferred.resolve(cached.value);
            } else {
              const error = new Error('Open the customer form once while online before using it offline.');
              if (typeof options.error === 'function') options.error(null, 'error', error.message);
              deferred.reject(error);
            }
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'GET' && requestPath.endsWith('/products/quick_add')) {
          const deferred = $.Deferred();
          getRecord('sync_metadata', 'offline_product_create_form').then(function (cached) {
            if (cached?.value) {
              let html = cached.value;
              const requestedName = requestUrl.searchParams.get('product_name');
              if (requestedName) {
                const parsed = new DOMParser().parseFromString(html, 'text/html');
                const nameInput = parsed.querySelector('#quick_add_product_form input[name="name"]');
                if (nameInput) nameInput.setAttribute('value', requestedName);
                html = parsed.body.innerHTML;
              }
              if (typeof options.success === 'function') options.success(html, 'success', null);
              if (typeof options.complete === 'function') options.complete(null, 'success');
              deferred.resolve(html);
            } else {
              const error = new Error('Open the product form once while online before using it offline.');
              if (window.toastr) toastr.warning(error.message);
              if (typeof options.error === 'function') options.error(null, 'error', error.message);
              deferred.reject(error);
            }
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        const editMatch = requestPath.match(/^\/contacts\/([^/]+)\/edit$/);
        if (method === 'GET' && editMatch) {
          const rawContactId = decodeURIComponent(editMatch[1]);
          const contactId = Number(rawContactId) || rawContactId;
          const deferred = $.Deferred();
          Promise.all([
            getRecord('customers', contactId),
            getRecord('sync_metadata', 'offline_customer_create_form')
          ]).then(function (records) {
            const html = buildOfflineEditForm(records[1]?.value, records[0]);
            if (html) {
              if (typeof options.success === 'function') options.success(html, 'success', null);
              if (typeof options.complete === 'function') options.complete(null, 'success');
              deferred.resolve(html);
            } else {
              const error = new Error('Customer details or the offline edit form are not cached on this device.');
              if (typeof options.error === 'function') options.error(null, 'error', error.message);
              deferred.reject(error);
            }
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'POST' && requestPath.endsWith('/contacts/check-contacts-id')) {
          const values = typeof options.data === 'string'
            ? Object.fromEntries(new URLSearchParams(options.data).entries())
            : (options.data || {});
          const deferred = $.Deferred();
          getAllRecords('customers').then(function (customers) {
            const duplicate = customers.some(function (customer) {
              return String(customer.contact_id || '') === String(values.contact_id || '')
                && String(customer.id) !== String(values.hidden_id || '');
            });
            const result = duplicate ? 'false' : 'true';
            if (typeof options.success === 'function') options.success(result, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve(result);
          });
          return deferred.promise();
        }

        if (method === 'POST' && (requestPath.endsWith('/check-mobile') || requestPath.endsWith('/contacts/check-tax-number'))) {
          const result = requestPath.endsWith('/check-mobile')
            ? { is_mobile_exists: false, msg: '' }
            : { is_tax_number_exists: false, msg: '' };
          const deferred = $.Deferred();
          if (typeof options.success === 'function') options.success(result, 'success', null);
          if (typeof options.complete === 'function') options.complete(null, 'success');
          deferred.resolve(result);
          return deferred.promise();
        }

        if ((method === 'POST' && requestPath.endsWith('/products/get_sub_categories'))
          || (method === 'GET' && requestPath.endsWith('/products/get_sub_units'))) {
          const deferred = $.Deferred();
          if (typeof options.success === 'function') options.success('', 'success', null);
          if (typeof options.complete === 'function') options.complete(null, 'success');
          deferred.resolve('');
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'POST' && requestPath.endsWith('/products/check_product_sku')) {
          const values = typeof options.data === 'string'
            ? Object.fromEntries(new URLSearchParams(options.data).entries())
            : (options.data || {});
          const sku = String(values.sku || '').trim().toLowerCase();
          const deferred = $.Deferred();
          if (!sku) {
            if (typeof options.success === 'function') options.success('true', 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve('true');
            return deferred.promise();
          }
          Promise.all([getAllRecords('products'), getAllRecords(PRODUCT_STORE)]).then(function (results) {
            const products = results[0];
            const pendingProducts = results[1];
            const excludeProductId = String(values.product_id || '');
            const duplicate = products.some(function (product) {
              if (excludeProductId && String(product.product_id || '') === excludeProductId) return false;
              return String(product.sku || '').trim().toLowerCase() === sku
                || String(product.sub_sku || '').trim().toLowerCase() === sku;
            }) || pendingProducts.some(function (mutation) {
              return String(mutation.product?.sku || '').trim().toLowerCase() === sku;
            });
            const result = duplicate ? 'false' : 'true';
            if (typeof options.success === 'function') options.success(result, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve(result);
          }).catch(function () {
            if (typeof options.success === 'function') options.success('true', 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve('true');
          });
          return deferred.promise();
        }

        if (method === 'POST' && requestPath.endsWith('/products/save_quick_product')) {
          const productForm = document.getElementById('quick_add_product_form');
          if (productForm) {
            const deferred = $.Deferred();
            queueOfflineProduct(productForm).then(function (result) {
              if (typeof options.success === 'function') options.success(result, 'success', null);
              if (typeof options.complete === 'function') options.complete(null, 'success');
              deferred.resolve(result);
            }).catch(function (error) {
              const submitButton = productForm.querySelector('button[type="submit"]');
              if (submitButton) submitButton.disabled = false;
              if (window.toastr) toastr.error(error?.message || 'Could not save product offline.');
              if (typeof options.error === 'function') options.error(null, 'error', error.message);
              if (typeof options.complete === 'function') options.complete(null, 'error');
              deferred.reject(error);
            });
            return deferred.promise();
          }
        }

        if (method === 'POST' && (requestPath === '/contacts' || /^\/contacts\/[^/]+$/.test(requestPath))) {
          const contactForm = Array.from(document.querySelectorAll('form#quick_add_contact, form#contact_add_form, form#contact_edit_form'))
            .find(function (candidate) {
              return new URL(candidate.action, window.location.href).pathname === requestPath;
            });
          if (contactForm) {
            const deferred = $.Deferred();
            queueOfflineContact(contactForm, requestPath).then(function (result) {
              const option = document.createElement('option');
              option.value = result.data.id;
              option.textContent = result.data.text || result.data.name;
              const customerSelect = document.querySelector('select#customer_id');
              if (customerSelect && contactForm.id !== 'quick_add_contact') {
                const oldOption = Array.from(customerSelect.options).find(function (candidate) {
                  return candidate.value === String(option.value);
                });
                if (oldOption) oldOption.remove();
                customerSelect.appendChild(option);
                customerSelect.value = option.value;
                if (window.jQuery) window.jQuery(customerSelect).trigger('change');
                if (typeof window.update_shipping_address === 'function') window.update_shipping_address(result.data);
              }
              if (typeof options.success === 'function') options.success(result, 'success', null);
              if (typeof options.complete === 'function') options.complete(null, 'success');
              deferred.resolve(result);
            }).catch(function (error) {
              if (typeof options.error === 'function') options.error(null, 'error', error.message);
              if (typeof options.complete === 'function') options.complete(null, 'error');
              deferred.reject(error);
            });
            return deferred.promise();
          }
        }

        if (method === 'GET' && requestPath.includes('/contacts/customers')) {
          const query = typeof options.data === 'string'
            ? new URLSearchParams(options.data).get('q') || ''
            : String(options.data?.q || options.data?.term || '');
          const term = query.toLowerCase();
          const deferred = $.Deferred();
          getAllRecords('customers').then(function (customers) {
            const results = customers.filter(function (customer) {
              const haystack = [customer.name, customer.supplier_business_name, customer.mobile, customer.email]
                .filter(Boolean).join(' ').toLowerCase();
              return !term || haystack.includes(term);
            }).slice(0, 30).map(function (customer) {
              return { ...customer, text: customer.text || customer.name };
            });
            if (typeof options.success === 'function') options.success(results, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve(results);
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'GET' && requestPath.includes('/sells/pos/get-product-suggestion')) {
          const filters = typeof options.data === 'string'
            ? Object.fromEntries(new URLSearchParams(options.data).entries())
            : (options.data || {});
          const deferred = $.Deferred();
          getAllRecords('products').then(function (products) {
            const term = String(filters.term || '').toLowerCase();
            const categoryId = String(filters.category_id || 'all');
            const brandId = String(filters.brand_id || 'all');
            const filtered = products.filter(function (product) {
              const matchesTerm = !term || [product.name, product.sku, product.sub_sku, product.variation]
                .filter(Boolean).join(' ').toLowerCase().includes(term);
              const matchesCategory = categoryId === 'all' || !categoryId
                || String(product.category_id) === categoryId
                || String(product.sub_category_id) === categoryId;
              const matchesBrand = brandId === 'all' || !brandId || String(product.brand_id) === brandId;
              return matchesTerm && matchesCategory && matchesBrand;
            });
            const page = Math.max(1, Number(filters.page || 1));
            const pageProducts = filtered.slice((page - 1) * 50, page * 50);
            const escapeHtml = function (value) {
              return String(value == null ? '' : value).replace(/[&<>"']/g, function (character) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[character];
              });
            };
            const html = pageProducts.length ? pageProducts.map(function (product) {
              const title = (product.name || 'Product') + (product.variation ? ' - ' + product.variation : '');
              const image = product.product_image ? '/uploads/img/' + encodeURIComponent(product.product_image) : '/img/default.png';
              const stock = product.enable_stock == 1
                ? Number(product.qty_available || 0).toFixed(2) + ' ' + (product.unit || '') + ' in stock'
                : '--';
              const price = Number(product.sell_price_inc_tax || product.sell_price_exc_tax || 0).toFixed(2);
              return '<div class="col-md-3 col-xs-4 no-print !tw-px-[3px]"><div class="product_box tw-w-full tw-mb-1 tw-text-center tw-cursor-pointer tw-font-semibold tw-bg-white tw-rounded-lg tw-p-1 tw-border tw-border-[#e5e7eb] tw-shadow-[0_1px_3px_rgba(0,0,0,0.06)]' + (product.enable_stock == 1 && Number(product.qty_available) <= 0 ? ' product_out_of_stock' : '') + '" data-variation_id="' + escapeHtml(product.variation_id) + '" title="' + escapeHtml(title + ' (' + (product.sub_sku || product.sku || '') + ')') + '"><div class="image-container tw-h-[58px] tw-mx-auto tw-w-full tw-mb-[3px]" style="background-image:url(\'' + escapeHtml(image) + '\');background-repeat:no-repeat;background-position:center;background-size:contain"></div><div class="text_div tw-mt-0.5"><small class="text text-muted tw-w-full tw-line-clamp-1">' + escapeHtml(title) + '</small><br><small class="text-muted">(' + escapeHtml(product.sub_sku || product.sku || '') + ')</small><br><small class="text-muted">' + escapeHtml(stock) + '</small><br><span class="product_price">' + escapeHtml(price) + '</span></div></div></div>';
            }).join('') : '<input type="hidden" id="no_products_found"><div class="col-md-12"><h4 class="text-center">No cached products found</h4></div>';
            if (typeof options.success === 'function') options.success(html, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve(html);
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            if (typeof options.complete === 'function') options.complete(null, 'error');
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'GET' && requestPath.includes('/sells/pos/get-recent-transactions')) {
          const query = typeof options.data === 'string'
            ? new URLSearchParams(options.data).get('status') || 'final'
            : String(options.data?.status || 'final');
          const deferred = $.Deferred();
          getRecord('recent_transactions', query).then(function (cached) {
            if (cached?.html) {
              if (typeof options.success === 'function') options.success(cached.html, 'success', null);
              if (typeof options.complete === 'function') options.complete(null, 'success');
              deferred.resolve(cached.html);
            } else {
              if (typeof options.error === 'function') options.error(null, 'error', 'No cached recent transactions');
              if (typeof options.complete === 'function') options.complete(null, 'error');
              deferred.reject(new Error('No cached recent transactions'));
            }
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            deferred.reject(error);
          });
          const promise = deferred.promise();
          promise.abort = function () {};
          return promise;
        }

        if (method === 'POST' && requestPath.endsWith('/sells/pos/get_payment_row')) {
          const sourceRow = document.querySelector('#payment_rows_div .payment_row');
          if (sourceRow) {
            const parsedData = typeof options.data === 'string'
              ? Object.fromEntries(new URLSearchParams(options.data).entries())
              : (options.data || {});
            const rowIndex = String(
              parsedData.row_index != null && parsedData.row_index !== ''
                ? parsedData.row_index
                : document.querySelectorAll('#payment_rows_div .payment_row').length
            );
            const clone = sourceRow.cloneNode(true);

            clone.querySelectorAll('input.payment_row_index').forEach(function (el) {
              el.value = rowIndex;
              el.setAttribute('value', rowIndex);
            });
            clone.querySelectorAll('[name]').forEach(function (element) {
              element.name = element.name.replace(/payment\[\d+\]/, 'payment[' + rowIndex + ']');
            });
            clone.querySelectorAll('[id]').forEach(function (element) {
              element.id = element.id.replace(/_\d+$/, '_' + rowIndex);
            });
            clone.querySelectorAll('label[for]').forEach(function (label) {
              label.htmlFor = label.htmlFor.replace(/_\d+$/, '_' + rowIndex);
            });
            clone.querySelectorAll('.select2-container').forEach(function (container) {
              container.remove();
            });
            clone.querySelectorAll('select').forEach(function (select) {
              select.classList.remove('select2-hidden-accessible');
              select.removeAttribute('data-select2-id');
              select.removeAttribute('aria-hidden');
              select.removeAttribute('tabindex');
              select.style.display = '';
              select.querySelectorAll('option').forEach(function (opt) {
                opt.removeAttribute('data-select2-id');
              });
            });
            clone.querySelectorAll('input[name$="[payment_id]"]').forEach(function (el) {
              el.remove();
            });
            clone.querySelectorAll('input.payment-amount, textarea, .payment_details_div input[type="text"]').forEach(function (input) {
              input.value = '';
              input.removeAttribute('value');
            });

            const methodSelect = clone.querySelector('select.payment_types_dropdown');
            if (methodSelect) {
              const firstEnabled = Array.from(methodSelect.options).find(function (opt) {
                return opt.value === 'cash' && !opt.classList.contains('hide');
              }) || Array.from(methodSelect.options).find(function (opt) {
                return opt.value && opt.value !== 'advance' && !opt.classList.contains('hide');
              }) || methodSelect.options[0];
              if (firstEnabled) {
                Array.from(methodSelect.options).forEach(function (opt) {
                  opt.selected = opt === firstEnabled;
                  if (opt === firstEnabled) opt.setAttribute('selected', 'selected');
                  else opt.removeAttribute('selected');
                });
                methodSelect.value = firstEnabled.value;
              }
            }

            const accountSelect = clone.querySelector('select.account-dropdown, select[name$="[account_id]"]');
            if (accountSelect) {
              accountSelect.disabled = false;
              const group = accountSelect.closest('.form-group');
              if (group) group.classList.remove('hide');
              const defaultAccounts = getDefaultPaymentAccounts();
              const selectedMethod = methodSelect ? methodSelect.value : '';
              const linkedAccount = defaultAccounts && selectedMethod && defaultAccounts[selectedMethod]?.account != null
                ? String(defaultAccounts[selectedMethod].account)
                : '';
              Array.from(accountSelect.options).forEach(function (opt) {
                const match = linkedAccount !== '' && String(opt.value) === linkedAccount;
                opt.selected = match;
                if (match) opt.setAttribute('selected', 'selected');
                else opt.removeAttribute('selected');
              });
              if (linkedAccount !== '') accountSelect.value = linkedAccount;
            }

            if (!clone.querySelector('.remove_payment_row')) {
              const removeBtn = document.createElement('button');
              removeBtn.type = 'button';
              removeBtn.className = 'remove_payment_row tw-absolute tw-top-2 tw-right-2 tw-z-10 tw-p-2 tw-bg-transparent tw-border-0 tw-text-slate-400 hover:tw-text-red-600 tw-cursor-pointer tw-inline-flex tw-items-center tw-justify-center tw-leading-none active:tw-scale-95 tw-transition-colors';
              removeBtn.setAttribute('aria-label', 'Remove payment');
              removeBtn.innerHTML = '<i class="fa fa-times"></i>';
              clone.insertBefore(removeBtn, clone.firstChild);
            }

            const wrapper = document.createElement('div');
            wrapper.className = 'col-md-12';
            wrapper.appendChild(clone);

            const deferred = $.Deferred();
            const html = wrapper.outerHTML;
            if (typeof options.success === 'function') options.success(html, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            deferred.resolve(html);
            return deferred.promise();
          }
        }

        if (form && method === 'POST' && requestPath === formPath) {
          const payload = {};
          if (typeof options.data === 'string') {
            new URLSearchParams(options.data).forEach(function (value, key) {
              setNested(payload, key, value);
            });
          } else if (options.data && typeof options.data === 'object') {
            Object.assign(payload, options.data);
          }

          const deferred = $.Deferred();
          queueOfflineSale(payload).then(function (result) {
            if (typeof options.success === 'function') options.success(result, 'success', null);
            if (typeof options.complete === 'function') options.complete(null, 'success');
            closePaymentModal();
            if (typeof window.enable_pos_form_actions === 'function') window.enable_pos_form_actions();
            updateBanner();
            showOfflineSaleSaved(result.client_uuid, { payload: payload });
            deferred.resolve(result);
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            if (typeof options.complete === 'function') options.complete(null, 'error');
            deferred.reject(error);
          });
          return deferred.promise();
        }
      }

      if (method === 'GET' && requestPath.includes('/sells/pos/get-recent-transactions')) {
        const status = typeof options.data === 'string'
          ? new URLSearchParams(options.data).get('status') || 'final'
          : String(options.data?.status || 'final');
        const originalSuccess = options.success;
        options.success = function (html) {
          putRecord('recent_transactions', {
            id: status,
            html: html,
            updated_at: new Date().toISOString()
          }).catch(console.error);
          if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
        };
      }

      return originalAjax.apply($, arguments);
    };

    const originalGetJSON = window.jQuery.getJSON;
    $.getJSON = function (url, data, success) {
      if (isOffline() && String(url).includes('/products/list')) {
        const term = String(data?.term || '').toLowerCase();
        getAllRecords('products').then(async function (products) {
          const settings = (await getAllRecords('business_settings'))[0];
          const business = settings?.business || {};
          const matches = term
            ? products.filter(function (product) {
                const haystack = ((product.name || '') + ' ' + (product.sku || '') + ' ' + (product.sub_sku || '')).toLowerCase();
                return haystack.includes(term);
              }).slice(0, 50)
            : products.slice(0, 50);
          const enriched = await Promise.all(matches.map(async function (product) {
            const variationId = product.variation_id || product.id;
            const cachedRow = await getCachedProductRow(variationId);
            const needsServerRow = requiresCachedServerRow(product, business);
            return {
              ...product,
              text: needsServerRow && !cachedRow?.html
                ? (product.name || 'Product') + ' - Needs online cache'
                : (product.text || product.name),
              offline_requires_server_row: needsServerRow,
              offline_row_cached: Boolean(cachedRow?.html)
            };
          }));
          if (typeof success === 'function') success(enriched);
        }).catch(console.error);
        return { abort: function () {} };
      }

      const args = Array.from(arguments);
      const callbackIndex = typeof data === 'function' ? 1 : 2;
      const originalSuccess = args[callbackIndex];
      if (String(url).includes('/products/list') && typeof originalSuccess === 'function') {
        args[callbackIndex] = function (products) {
          if (Array.isArray(products)) {
            getAllRecords('business_settings').then(function (settings) {
              const business = settings[0]?.business || {};
              products.forEach(function (product) {
                if (requiresCachedServerRow(product, business)) {
                  cacheSpecializedProductRow(product).catch(console.error);
                }
              });
            }).catch(console.error);
          }
          return originalSuccess.apply(this, arguments);
        };
      }
      return originalGetJSON.apply($, args);
    };

    if (typeof window.pos_product_row === 'function') {
      const originalPosProductRow = window.pos_product_row;
      window.pos_product_row = function (variationId, purchaseLineId, weighingBarcode, quantity) {
        if (!isOffline()) {
          const result = originalPosProductRow.apply(window, arguments);
          if (variationId != null) {
            const lastRow = document.querySelector('#pos_table tbody tr.product_row:last-child');
            if (lastRow) {
              putRecord('product_rows', {
                id: productRowCacheId(variationId),
                context_id: productRowCacheId(variationId),
                variation_id: String(variationId),
                html: lastRow.outerHTML,
                updated_at: new Date().toISOString()
              }).catch(console.error);
            }
          }
          return result;
        }

        const additionMethod = Number(document.getElementById('item_addition_method')?.value || 0);
        if (additionMethod !== 0 && variationId != null) {
          const existingRow = Array.from(document.querySelectorAll('#pos_table tbody tr.product_row')).find(function (row) {
            return String(row.querySelector('.row_variation_id')?.value) === String(variationId)
              && row.querySelector('.enable_sr_no')?.value !== '1'
              && !row.querySelector('input.modifiers_exist');
          });
          if (existingRow) {
            const input = existingRow.querySelector('.pos_quantity');
            input.value = String(Number(input.value || 0) + Number(quantity || 1));
            input.dispatchEvent(new Event('change', { bubbles: true }));
            saveOfflineCartSnapshot().catch(console.error);
            return;
          }
        }

        addOfflineProductRow(variationId, quantity || 1).catch(function (error) {
          console.error(error);
          if (window.toastr) toastr.warning(error.message || 'The product could not be added from the offline cache.');
          else alert(error.message || 'The product could not be added from the offline cache.');
        });
      };
    };

    window.restoreOfflineCart = restoreOfflineCart;
  }

  function initOfflineContactHooks() {
    const customerSelect = document.getElementById('customer_id');
    const editButton = document.getElementById('pos-edit-customer');
    if (!customerSelect || !editButton) return;

    const updateEditButton = function () {
      const defaultCustomerId = document.getElementById('default_customer_id')?.value;
      editButton.disabled = !customerSelect.value || customerSelect.value === defaultCustomerId;
    };
    customerSelect.addEventListener('change', updateEditButton);
    editButton.addEventListener('click', function () {
      if (!customerSelect.value || !window.jQuery) return;
      const modal = window.jQuery('.contact_modal');
      modal.load('/contacts/' + encodeURIComponent(customerSelect.value) + '/edit', function () {
        modal.modal('show');
      });
    });
    updateEditButton();
  }

  function init() {
    ensureBanner();
    ensureSyncModal();
    initSyncLeader();
    updateBanner();

    preloadReferenceData().catch(console.error);
    cacheCustomerCreateForm().catch(console.error);
    cacheProductCreateForm().catch(console.error);
    initOfflineCartHooks();
    initOfflineContactHooks();
    restoreOfflineCart().catch(console.error);

    let snapshotTimer = null;
    const scheduleCartSnapshot = function () {
      clearTimeout(snapshotTimer);
      snapshotTimer = setTimeout(saveOfflineCartSnapshot, 250);
    };
    const cartObserver = new MutationObserver(function () {
      scheduleCartSnapshot();
    });
    const cartTable = document.getElementById('pos_table');
    if (cartTable) cartObserver.observe(cartTable, { childList: true, subtree: true, attributes: true });
    const posForm = document.getElementById('add_pos_sell_form');
    if (posForm) {
      posForm.addEventListener('input', scheduleCartSnapshot, true);
      posForm.addEventListener('change', scheduleCartSnapshot, true);
    }

    window.addEventListener('online', function () {
      notifyConnectivity(true);
      retryDelayIndex = 0;
      updateBanner();
      preloadReferenceData().catch(console.error);
      syncPending();
    });
    window.addEventListener('offline', function () {
      notifyConnectivity(false);
      updateBanner();
    });

    const form = document.getElementById('add_pos_sell_form');
    if (form) {
      form.addEventListener('submit', function (event) {
        if (!isOffline()) return;
        event.preventDefault();
        event.stopImmediatePropagation();
        saveOfflineSale(form).catch(function (error) {
          console.error(error);
          const message = error?.message || 'Could not save this sale offline. Please do not close the POS.';
          if (window.toastr) toastr.error(message);
          else alert(message);
        });
      }, true);
    }

    if ('serviceWorker' in navigator) {
      navigator.serviceWorker.register('/sw.js').then(function (registration) {
        return navigator.serviceWorker.ready.then(function (readyRegistration) {
          if ('sync' in readyRegistration) {
            readyRegistration.sync.register('pos-sync').catch(function (error) {
              console.warn('Offline POS: Background sync registration unavailable', error);
            });
          }

          if (!('periodicSync' in readyRegistration)) {
            window.setInterval(function () {
              if (!isOffline()) syncPending();
            }, 15 * 60 * 1000);
          }
        });
      }).catch(console.error);

      navigator.serviceWorker.addEventListener('message', function (event) {
        if (event.data && event.data.type === 'TRIGGER_SYNC') syncPending();
      });
    }

    if (!isOffline()) syncPending();
  }

  window.POSOffline = window.POSOffline || {};
  window.POSOffline.syncPending = syncPending;
  window.POSOffline.printOfflineReceipt = printOfflineReceipt;
  window.POSOffline.restoreOfflineDraft = restoreOfflineDraft;
  window.POSOffline.buildOfflineReceipt = buildConfiguredOfflineReceipt;

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
