(function () {
  'use strict';

  const DB_NAME = 'ultimatepos_offline';
  const DB_VERSION = 3;
  let retryTimer = null;
  let retryDelayIndex = 0;
  let syncChannel = null;
  let syncInProgress = false;
  const syncOwnerId = uuid();
  const STORE = 'offline_transactions';

  function openDB() {
    return new Promise((resolve, reject) => {
      const request = indexedDB.open(DB_NAME, DB_VERSION);
      request.onupgradeneeded = function () {
        const db = request.result;
        const stores = [
          'offline_transactions', 'products', 'customers', 'business_settings',
          'tax_rates', 'payment_types', 'selling_price_groups', 'offline_drafts',
          'sync_metadata', 'receipts', 'offline_cart', 'product_rows'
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
    const parts = path.replace(/\]/g, '').split('[');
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

  function formToObject(form) {
    const target = {};
    Array.from(new FormData(form).entries()).forEach(function (entry) {
      setNested(target, entry[0], entry[1]);
    });
    return target;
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
        invoice_schemes: snapshot.invoice_schemes,
        payment_types: snapshot.payment_types,
        updated_at: updatedAt
      });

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

  function ensureBanner() {
    if (document.getElementById('offline-pos-banner')) return;
    const banner = document.createElement('div');
    banner.id = 'offline-pos-banner';
    banner.setAttribute('role', 'region');
    banner.setAttribute('aria-label', 'Offline POS status');
    banner.style.cssText = 'position:relative;z-index:5;width:100%;padding:6px 12px;display:none;align-items:center;justify-content:space-between;gap:12px;background:#f8fafc;border-bottom:1px solid #dbe2ea;font-size:13px;';
    banner.innerHTML = '<span id="offline-pos-status" role="status" aria-live="polite">Online</span><span style="display:flex;align-items:center;gap:8px;flex-shrink:0"><button type="button" id="offline-pos-sync" class="btn btn-xs btn-primary">Sync now</button><button type="button" id="offline-pos-details" class="btn btn-xs btn-default" aria-label="Open sync details">Details</button></span>';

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
      button.textContent = 'Syncing...';
      preloadReferenceData().finally(function () {
        syncPending().finally(function () {
          button.disabled = false;
          button.textContent = 'Sync now';
          updateBanner();
        });
      });
    });
    document.getElementById('offline-pos-details').addEventListener('click', showSyncModal);
  }

  function ensureSyncModal() {
    if (document.getElementById('offline-sync-modal')) return;
    const overlay = document.createElement('div');
    overlay.id = 'offline-sync-modal';
    overlay.style.cssText = 'display:none;position:fixed;z-index:10000;inset:0;background:rgba(0,0,0,.35);align-items:center;justify-content:center;padding:16px;';
    overlay.innerHTML = '<div style="width:min(620px,100%);max-height:80vh;overflow:auto;background:#fff;border-radius:8px;padding:16px"><div style="display:flex;justify-content:space-between;align-items:center"><strong>Offline Sync Status</strong><button type="button" id="offline-sync-close" style="border:0;background:none;font-size:20px">&times;</button></div><div id="offline-sync-summary" style="margin:12px 0"></div><div id="offline-sync-list"></div><div style="margin-top:12px;text-align:right"><button type="button" id="offline-sync-retry" class="btn btn-primary btn-sm">Retry Sync</button></div></div>';
    document.body.appendChild(overlay);
    document.getElementById('offline-sync-close').addEventListener('click', function () { overlay.style.display = 'none'; });
    document.getElementById('offline-sync-retry').addEventListener('click', function () { syncPending(); });
  }

  async function showSyncModal() {
    ensureSyncModal();
    const transactions = await getAllTransactions();
    const counts = transactions.reduce(function (result, transaction) {
      result[transaction.status] = (result[transaction.status] || 0) + 1;
      return result;
    }, {});
    document.getElementById('offline-sync-summary').textContent = 'Pending: ' + (counts.pending || 0) + ' | Failed: ' + (counts.failed || 0) + ' | Conflict: ' + (counts.conflict || 0) + ' | Synced: ' + (counts.synced || 0);

    const list = document.getElementById('offline-sync-list');
    list.innerHTML = '';
    transactions.filter(function (transaction) { return transaction.status !== 'synced'; }).forEach(function (transaction) {
      const row = document.createElement('div');
      row.style.cssText = 'border-top:1px solid #ddd;padding:10px 0';
      row.textContent = transaction.id + ' | ' + (transaction.status || 'pending') + ' | ' + (transaction.last_sync_error || '') + ' | ' + (transaction.created_at || '');

      getRecord('receipts', transaction.id).then(function (receipt) {
        if (!receipt?.html) return;
        const print = document.createElement('button');
        print.type = 'button';
        print.className = 'btn btn-xs btn-default';
        print.textContent = 'Print Receipt';
        print.style.marginLeft = '8px';
        print.addEventListener('click', function () { printOfflineReceipt(receipt.html); });
        row.appendChild(print);
      }).catch(console.error);

      if (transaction.status === 'failed' || transaction.status === 'conflict') {
        const edit = document.createElement('button');
        edit.type = 'button';
        edit.className = 'btn btn-xs btn-primary';
        edit.textContent = 'Edit';
        edit.style.marginLeft = '8px';
        edit.addEventListener('click', function () {
          restoreOfflineDraft({ payload: transaction.payload }).then(function () {
            document.getElementById('offline-sync-modal').style.display = 'none';
          }).catch(console.error);
        });
        row.appendChild(edit);

        const discard = document.createElement('button');
        discard.type = 'button';
        discard.className = 'btn btn-xs btn-danger';
        discard.textContent = 'Discard';
        discard.style.marginLeft = '8px';
        discard.addEventListener('click', function () {
          deleteOfflineTransaction(transaction.id).then(showSyncModal).catch(console.error);
        });
        row.appendChild(discard);
      }

      list.appendChild(row);
    });

    getAllRecords('offline_drafts').then(function (drafts) {
      drafts.forEach(function (draft) {
        const row = document.createElement('div');
        row.style.cssText = 'border-top:1px solid #ddd;padding:10px 0';
        row.textContent = 'Draft ' + (draft.status || '') + ' | ' + (draft.updated_at || '');
        const restore = document.createElement('button');
        restore.type = 'button';
        restore.className = 'btn btn-xs btn-primary';
        restore.textContent = 'Restore';
        restore.style.marginLeft = '8px';
        restore.addEventListener('click', function () {
          restoreOfflineDraft(draft).then(function () {
            document.getElementById('offline-sync-modal').style.display = 'none';
          }).catch(console.error);
        });
        row.appendChild(restore);
        list.appendChild(row);
      });
    }).catch(console.error);

    document.getElementById('offline-sync-modal').style.display = 'flex';
  }

  function updateBanner() {
    ensureBanner();
    const banner = document.getElementById('offline-pos-banner');
    const online = navigator.onLine;
    const isPOSPage = /\/pos($|\/)/.test(window.location.pathname) || /sell-pos/.test(window.location.pathname);
    const status = document.getElementById('offline-pos-status');

    getAllTransactions().then(function (transactions) {
      const pending = transactions.filter(function (transaction) { return transaction.status === 'pending' || transaction.status === 'syncing'; }).length;
      const failed = transactions.filter(function (transaction) { return transaction.status === 'failed' || transaction.status === 'conflict'; }).length;
      banner.style.display = isPOSPage || !online || pending > 0 || failed > 0 ? 'flex' : 'none';
      banner.style.background = online ? '#f8fafc' : '#fff1f2';
      banner.style.color = online ? '#334155' : '#9f1239';
      status.textContent = (syncInProgress ? 'Syncing offline sales' : online ? 'Online' : 'Offline - sales are saved locally')
        + (pending ? ' | ' + pending + ' pending' : '')
        + (failed ? ' | ' + failed + ' need attention' : '');

      const button = document.getElementById('offline-pos-sync');
      if (button) {
        button.textContent = syncInProgress ? 'Syncing...' : online ? 'Sync now' : 'Sync when online';
        button.disabled = syncInProgress;
      }
    }).catch(function () {
      banner.style.display = isPOSPage || !online ? 'flex' : 'none';
      banner.style.background = online ? '#f8fafc' : '#fff1f2';
      status.textContent = online ? 'Online' : 'Offline - sales are saved locally';
    });

    if (!isPOSPage) {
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
      ? 'Connection restored. Offline sales will sync now.'
      : 'Connection lost. POS sales will be saved locally.';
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

  async function syncPending() {
    if (isOffline() || syncInProgress) return;

    if (navigator.locks?.request) {
      await navigator.locks.request('ultimatepos-offline-sync', { mode: 'exclusive', ifAvailable: true }, async function (lock) {
        if (!lock || isOffline()) return;
        syncInProgress = true;
        try {
          await processSyncQueue();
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
      return processSyncQueue();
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
      await processSyncQueue();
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

  async function processSyncQueue() {
    if (isOffline()) return;
    const transactions = await getPendingTransactions();
    if (!transactions.length) return;

    ensureBanner();
    const banner = document.getElementById('offline-pos-banner');
    const status = document.getElementById('offline-pos-status');
    banner.style.display = 'block';
    banner.style.background = '#fff3cd';
    banner.style.color = '#664d03';
    const syncButton = document.getElementById('offline-pos-sync');
    if (syncButton) {
      syncButton.disabled = true;
      syncButton.textContent = 'Syncing...';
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
        const result = await response.json();
        if (response.ok && result.success) {
          await markSynced(transaction.id, result);
        } else if (response.status === 409 || result.conflict) {
          await markConflict(transaction.id, result);
        } else {
          const retryable = response.status >= 500;
          await markFailed(transaction.id, result.message || ('HTTP ' + response.status), retryable);
        }
      } catch (error) {
        await markFailed(transaction.id, error.message, true);
      }
    }

    syncChannel?.postMessage({ type: 'sync-finished', owner: syncOwnerId });
    updateBanner();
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

  function buildOfflineReceipt(transaction) {
    const payload = transaction.payload || {};
    const products = Object.values(payload.products || {});
    const total = products.reduce(function (sum, line) {
      return sum + (Number(line.quantity || 0) * Number(line.unit_price_inc_tax || line.unit_price || 0));
    }, 0);

    const rows = products.map(function (line) {
      return '<tr><td>' + (line.variation_id || '') + '</td><td>' + (line.quantity || 1) + '</td><td>' + (Number(line.unit_price_inc_tax || line.unit_price || 0).toFixed(2)) + '</td></tr>';
    }).join('');

    return '<div style="max-width:320px;font-family:sans-serif"><h3>Offline Sale</h3><p>Client ID: ' + transaction.id + '</p><table width="100%"><thead><tr><th align="left">Item</th><th>Qty</th><th align="right">Price</th></tr></thead><tbody>' + rows + '</tbody></table><hr><strong>Total: ' + total.toFixed(2) + '</strong><p>This receipt will remain marked offline until synchronized.</p></div>';
  }

  function printOfflineReceipt(html) {
    const printWindow = window.open('', '_blank', 'width=400,height=600');
    if (!printWindow) return;
    printWindow.document.write('<html><body>' + html + '<script>window.onload=function(){window.print()}<\/script></body></html>');
    printWindow.document.close();
  }

  async function markSynced(id, result) {
    const db = await openDB();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(STORE, 'readwrite');
      const store = tx.objectStore(STORE);
      const request = store.get(id);
      request.onsuccess = function () {
        if (request.result) {
          request.result.status = 'synced';
          request.result.updated_at = new Date().toISOString();
          store.put(request.result);

          if (result?.receipt) {
            putRecord('receipts', {
              transaction_id: id,
              html: result.receipt,
              server_transaction_id: result.transaction_id || null,
              created_at: new Date().toISOString()
            }).catch(console.error);
          }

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

  function describeSpecialProduct(product) {
    if (product?.type === 'combo') return 'combo';
    if (product?.enable_sr_no == 1) return 'serial-tracked';
    if (product?.has_modifiers == 1) return 'modifier-enabled';
    if (product?.enable_lot_number == 1 || product?.enable_product_expiry == 1) return 'lot/expiry-tracked';
    return 'specialized';
  }

  async function addOfflineProductRow(variationId, quantity) {
    const rowCount = parseInt(document.getElementById('product_row_count')?.value || '0', 10);
    const cachedRow = await getRecord('product_rows', String(variationId));

    let html;
    const products = await getAllRecords('products');
    const product = products.find(function (item) {
      return String(item.variation_id || item.id) === String(variationId);
    }) || { variation_id: variationId, enable_stock: 0, name: 'Offline Product', sell_price: 0, sell_price_inc_tax: 0 };

    const settings = (await getAllRecords('business_settings'))[0];
    const business = settings?.business || {};
    const requiresServerRow = requiresCachedServerRow(product, business);

    if (!cachedRow?.html && requiresServerRow) {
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

  async function saveOfflineSale(form) {
    const payload = formToObject(form);
    const result = await queueOfflineSale(payload);
    if (window.toastr) toastr.success(result.msg);
    else alert(result.msg);
    if (typeof window.reset_pos_form === 'function') window.reset_pos_form();
    else form.reset();
    return result;
  }

  async function queueOfflineSale(payload) {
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

    const offlineReceipt = buildOfflineReceipt(transaction);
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

  function initOfflineCartHooks() {
    if (!window.jQuery) return;

    const $ = window.jQuery;
    const originalAjax = $.ajax;
    $.ajax = function (options) {
      if (options && typeof options === 'object' && isOffline()) {
        const form = document.getElementById('add_pos_sell_form');
        const method = String(options.method || options.type || 'GET').toUpperCase();
        let requestPath = '';
        let formPath = '';
        try {
          requestPath = new URL(options.url || window.location.href, window.location.href).pathname;
          formPath = form ? new URL(form.action, window.location.href).pathname : '';
        } catch (error) {
          requestPath = '';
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

        if (method === 'POST' && requestPath.endsWith('/sells/pos/get_payment_row')) {
          const row = document.querySelector('#payment_rows_div .payment_row');
          if (row) {
            const rowIndex = String(options.data?.row_index || document.querySelectorAll('#payment_rows_div .payment_row').length);
            const clone = row.cloneNode(true);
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
            clone.querySelectorAll('select.select2-hidden-accessible').forEach(function (select) {
              select.classList.remove('select2-hidden-accessible');
              select.style.display = '';
            });
            clone.querySelectorAll('input.payment-amount, textarea').forEach(function (input) {
              input.value = '';
            });
            const deferred = $.Deferred();
            const html = clone.outerHTML;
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
            deferred.resolve(result);
          }).catch(function (error) {
            if (typeof options.error === 'function') options.error(null, 'error', error.message);
            if (typeof options.complete === 'function') options.complete(null, 'error');
            deferred.reject(error);
          });
          return deferred.promise();
        }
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
            const cachedRow = await getRecord('product_rows', String(variationId));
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
      return originalGetJSON.apply($, arguments);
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
                id: String(variationId),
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

  function init() {
    ensureBanner();
    ensureSyncModal();
    initSyncLeader();
    updateBanner();

    preloadReferenceData().catch(console.error);
    initOfflineCartHooks();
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
          alert('Could not save this sale offline. Please do not close the POS.');
        });
      }, true);
    }

    if ('serviceWorker' in navigator) {
      navigator.serviceWorker.register('/sw.js').then(function (registration) {
        if ('sync' in registration) {
          registration.sync.register('pos-sync').catch(function (error) {
            console.warn('Offline POS: Background sync registration unavailable', error);
          });
        }

        if (!('periodicSync' in registration)) {
          window.setInterval(function () {
            if (!isOffline()) syncPending();
          }, 15 * 60 * 1000);
        }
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
  window.POSOffline.buildOfflineReceipt = buildOfflineReceipt;

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
