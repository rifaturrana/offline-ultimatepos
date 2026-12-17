(function () {
  'use strict';

  const DB_NAME = 'ultimatepos_offline';
  const DB_VERSION = 4;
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
          'sync_metadata', 'receipts', 'offline_cart', 'product_rows', 'recent_transactions'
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
    banner.innerHTML = '<span id="offline-pos-status" role="status" aria-live="polite">Online</span><span style="display:flex;align-items:center;gap:8px;flex-shrink:0"><button type="button" id="offline-pos-continue" class="btn btn-xs btn-primary" style="display:none">Continue with POS Create</button><button type="button" id="offline-pos-install" class="btn btn-xs btn-default" style="display:none">Install POS</button><button type="button" id="offline-pos-sync" class="btn btn-xs btn-primary">Sync now</button><button type="button" id="offline-pos-details" class="btn btn-xs btn-default" aria-label="Open sync details">Details</button></span>';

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
    document.getElementById('offline-pos-continue').addEventListener('click', function () {
      window.location.href = '/pos/create';
    });
    document.getElementById('offline-pos-install').addEventListener('click', function () {
      if (window.offlinePosInstallPrompt) {
        window.offlinePosInstallPrompt.prompt();
        window.offlinePosInstallPrompt.userChoice.finally(function () {
          window.offlinePosInstallPrompt = null;
          updateBanner();
        });
      }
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
        if (transaction.status === 'failed') {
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

  function ensureSyncModal() {
    if (document.getElementById('offline-sync-modal')) return;
    const overlay = document.createElement('div');
    overlay.id = 'offline-sync-modal';
    overlay.style.cssText = 'display:none;position:fixed;z-index:10000;inset:0;background:rgba(0,0,0,.35);align-items:center;justify-content:center;padding:16px;';
    overlay.innerHTML = '<div style="width:min(620px,100%);max-height:80vh;overflow:auto;background:#fff;border-radius:8px;padding:16px"><div style="display:flex;justify-content:space-between;align-items:center"><strong>Offline Sync Status</strong><button type="button" id="offline-sync-close" style="border:0;background:none;font-size:20px">&times;</button></div><div id="offline-sync-summary" style="margin:12px 0"></div><div id="offline-sync-list"></div><div style="margin-top:12px;text-align:right"><button type="button" id="offline-sync-retry" class="btn btn-primary btn-sm">Retry Sync</button></div></div>';
    document.body.appendChild(overlay);
    document.getElementById('offline-sync-close').addEventListener('click', function () { overlay.style.display = 'none'; });
    document.getElementById('offline-sync-retry').addEventListener('click', async function () {
      const button = this;
      button.disabled = true;
      button.textContent = 'Retrying...';
      try {
        const resetCount = await resetFailedTransactionsForRetry();
        if (!resetCount) {
          await syncPending();
        } else {
          await syncPending();
        }
        await showSyncModal();
        updateBanner();
      } catch (error) {
        console.error('Offline POS: Could not retry sync', error);
        if (window.toastr) toastr.error('Could not retry the offline queue.');
      } finally {
        button.disabled = false;
        button.textContent = 'Retry Sync';
      }
    });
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

      if (transaction.status === 'pending') {
        const syncOne = document.createElement('button');
        syncOne.type = 'button';
        syncOne.className = 'btn btn-xs btn-primary';
        syncOne.textContent = 'Sync';
        syncOne.style.marginLeft = '8px';
        syncOne.addEventListener('click', async function () {
          syncOne.disabled = true;
          syncOne.textContent = 'Syncing...';
          try {
            await syncPending(transaction.id);
            await showSyncModal();
            updateBanner();
          } catch (error) {
            console.error('Offline POS: Could not sync transaction', error);
            if (window.toastr) toastr.error('Could not sync this offline sale.');
          } finally {
            syncOne.disabled = false;
            syncOne.textContent = 'Sync';
          }
        });
        row.appendChild(syncOne);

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

      if (transaction.status === 'failed') {
        const retry = document.createElement('button');
        retry.type = 'button';
        retry.className = 'btn btn-xs btn-success';
        retry.textContent = 'Retry';
        retry.style.marginLeft = '8px';
        retry.addEventListener('click', async function () {
          retry.disabled = true;
          retry.textContent = 'Retrying...';
          try {
            await resetTransactionForRetry(transaction.id);
            await syncPending(transaction.id);
            await showSyncModal();
            updateBanner();
          } catch (error) {
            console.error('Offline POS: Could not retry transaction', error);
            if (window.toastr) toastr.error('Could not retry this offline sale.');
          } finally {
            retry.disabled = false;
            retry.textContent = 'Retry';
          }
        });
        row.appendChild(retry);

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

      if (transaction.status === 'conflict') {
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
        error.textContent = transaction.last_sync_error;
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
    const online = navigator.onLine;
    const isPOSPage = /\/pos($|\/)/.test(window.location.pathname) || /sell-pos/.test(window.location.pathname);
    const status = document.getElementById('offline-pos-status');
    document.querySelectorAll('.offline-transactions-tab').forEach(function (tab) {
      tab.style.display = online ? 'none' : '';
    });
    const activeOfflinePane = document.querySelector('#tab_offline.active, #tab_offline_sidebar.active');
    if (activeOfflinePane) renderOfflineTransactions(activeOfflinePane.id).catch(console.error);

    getAllTransactions().then(function (transactions) {
      const pending = transactions.filter(function (transaction) { return transaction.status === 'pending' || transaction.status === 'syncing'; }).length;
      const failed = transactions.filter(function (transaction) { return transaction.status === 'failed' || transaction.status === 'conflict'; }).length;
      banner.style.display = isPOSPage || !online || pending > 0 || failed > 0 ? 'flex' : 'none';
      banner.style.background = online ? '#f8fafc' : '#fff1f2';
      banner.style.color = online ? '#334155' : '#9f1239';
      status.textContent = (syncInProgress
        ? 'Syncing saved offline sales'
        : online
          ? 'Online - POS is connected'
          : 'You are offline. POS is still usable and sales are saved on this device.')
        + (pending ? ' | ' + pending + ' pending' : '')
        + (failed ? ' | ' + failed + ' need attention' : '');

      const continueButton = document.getElementById('offline-pos-continue');
      if (continueButton) continueButton.style.display = online ? 'none' : 'inline-block';

      const button = document.getElementById('offline-pos-sync');
      if (button) {
        button.textContent = syncInProgress ? 'Syncing...' : online ? 'Sync now' : 'Sync when online';
        button.disabled = syncInProgress;
      }
    }).catch(function () {
      banner.style.display = isPOSPage || !online ? 'flex' : 'none';
      banner.style.background = online ? '#f8fafc' : '#fff1f2';
      status.textContent = online
        ? 'Online - POS is connected'
        : 'You are offline. POS is still usable and sales are saved on this device.';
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

  async function processSyncQueue(transactionId) {
    if (isOffline()) return;
    let transactions;
    if (transactionId) {
      const transaction = await getTransactionById(transactionId);
      transactions = transaction && ['pending', 'syncing'].includes(transaction.status)
        ? [transaction]
        : [];
    } else {
      transactions = await getPendingTransactions();
    }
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

  async function buildOfflineReceipt(transaction) {
    const payload = transaction.payload || {};
    const products = Object.values(payload.products || {}).filter(function (line) {
      return line && typeof line === 'object';
    });

    const settings = (await getAllRecords('business_settings'))[0] || {};
    const business = settings.business || {};
    const location = settings.location || {};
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
      return '<tr><td>' + escapeHtml(line.method || 'Payment') + '</td><td align="right">' + formatAmount(line.amount) + '</td></tr>';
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

    return '<!doctype html><html><head><meta charset="utf-8"><title>Offline Invoice ' + escapeHtml(transaction.id) + '</title><style>@media print{body{margin:0}.offline-actions{display:none}}body{font-family:Arial,sans-serif;color:#111;max-width:420px;margin:0 auto;padding:18px}.header{text-align:center;border-bottom:2px solid #111;padding-bottom:10px;margin-bottom:12px}.header h1{font-size:18px;margin:0 0 4px}.header p{margin:2px 0;font-size:12px}.meta{display:flex;justify-content:space-between;gap:12px;font-size:12px}.meta div{width:50%}table{width:100%;border-collapse:collapse;font-size:12px;margin-top:12px}th{border-bottom:1px solid #333;padding:6px 4px;text-align:left}td{border-bottom:1px dotted #bbb;padding:6px 4px}tfoot td{border:0}.totals td:first-child{text-align:right}.status{margin-top:14px;border:1px dashed #333;padding:8px;text-align:center;font-weight:bold}.offline-actions{text-align:center;margin:14px 0}</style></head><body><div class="offline-actions"><button onclick="window.print()">Print Invoice</button></div><div class="header"><h1>' + escapeHtml(businessName) + '</h1>' + (locationName ? '<p>' + escapeHtml(locationName) + '</p>' : '') + (locationAddress ? '<p>' + escapeHtml(locationAddress) + '</p>' : '') + '</div><div class="meta"><div><strong>Customer</strong><br>' + escapeHtml(customerName) + (customerMobile ? '<br>' + escapeHtml(customerMobile) : '') + '</div><div><strong>Offline Invoice</strong><br>' + escapeHtml(transaction.created_at) + '<br>ID: ' + escapeHtml(transaction.id) + '</div></div><table><thead><tr><th>Item</th><th>Qty</th><th align="right">Price</th><th align="right">Amount</th></tr></thead><tbody>' + rows + '</tbody></table><table class="totals"><tbody><tr><td>Subtotal / Total</td><td align="right"><strong>' + formatAmount(invoiceTotal) + '</strong></td></tr></tbody></table><table><tbody>' + paymentRows + '<tr><td>Change</td><td align="right">' + formatAmount(changeReturn) + '</td></tr><tr><td>Balance due</td><td align="right"><strong>' + formatAmount(balanceDue) + '</strong></td></tr></tbody></table><div class="status">OFFLINE - NOT YET SYNCHRONIZED</div><p style="text-align:center;font-size:11px">Keep this invoice and client ID until synchronization completes.</p></body></html>';
  }

  function printOfflineReceipt(html, targetWindow) {
    const printWindow = targetWindow || window.open('', '_blank', 'width=420,height=700');
    if (!printWindow) return;
    const documentHtml = /^\s*<!doctype html/i.test(html)
      ? html.replace(/<\/body>\s*<\/html>\s*$/i, '<script>window.onload=function(){window.print()}<\/script></body></html>')
      : '<html><head><meta charset="utf-8"></head><body>' + html + '<script>window.onload=function(){window.print()}<\/script></body></html>';
    printWindow.document.open();
    printWindow.document.write(documentHtml);
    printWindow.document.close();
  }

  function showOfflineSaleSaved(transactionId) {
    let dialog = document.getElementById('offline-sale-saved-dialog');
    if (!dialog) {
      dialog = document.createElement('div');
      dialog.id = 'offline-sale-saved-dialog';
      dialog.setAttribute('role', 'dialog');
      dialog.setAttribute('aria-modal', 'true');
      dialog.style.cssText = 'position:fixed;z-index:10001;inset:0;background:rgba(15,23,42,.45);display:flex;align-items:center;justify-content:center;padding:16px;';
      dialog.innerHTML = '<div style="width:min(420px,100%);background:#fff;border-radius:6px;padding:20px;box-shadow:0 12px 40px rgba(0,0,0,.2)"><h3 style="margin:0 0 8px">Sale saved offline</h3><p style="margin:0 0 8px">The sale is stored on this device and will sync when you are online.</p><p style="font-size:12px;word-break:break-all;margin:0 0 16px">Invoice ID: <span id="offline-sale-saved-id"></span></p><div style="display:flex;justify-content:flex-end;gap:8px"><button type="button" class="btn btn-default" id="offline-sale-saved-close">Close</button><button type="button" class="btn btn-primary" id="offline-sale-saved-print"><i class="fa fa-print"></i> Print invoice</button></div></div>';
      document.body.appendChild(dialog);
      dialog.querySelector('#offline-sale-saved-close').addEventListener('click', function () {
        dialog.style.display = 'none';
      });
      dialog.querySelector('#offline-sale-saved-print').addEventListener('click', async function () {
        const printWindow = window.open('', '_blank', 'width=420,height=700');
        const receipt = await getRecord('receipts', dialog.dataset.transactionId);
        if (receipt?.html) printOfflineReceipt(receipt.html, printWindow);
        else {
          printWindow?.close();
          if (window.toastr) toastr.error('The saved invoice could not be found on this device.');
        }
      });
    }
    dialog.dataset.transactionId = transactionId;
    dialog.querySelector('#offline-sale-saved-id').textContent = transactionId;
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
    const result = await queueOfflineSale(payload);
    if (typeof window.reset_pos_form === 'function') window.reset_pos_form();
    else form.reset();
    showOfflineSaleSaved(result.client_uuid);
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

    const offlineReceipt = await buildOfflineReceipt(transaction);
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

      if (options && typeof options === 'object' && isOffline()) {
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

  function ensureGlobalInstallBanner() {
    if (window.matchMedia('(display-mode: standalone)').matches) return;
    if (document.getElementById('pos-pwa-install-banner')) return;

    const userAgent = navigator.userAgent || navigator.vendor || '';
    const isIos = /iPad|iPhone|iPod/.test(userAgent) && !window.MSStream;
    const isSafari = /Safari/.test(userAgent) && !/Chrome|CriOS|FxiOS|Edg/.test(userAgent);
    if (!isIos && !isSafari && !('serviceWorker' in navigator)) return;

    const banner = document.createElement('div');
    banner.id = 'pos-pwa-install-banner';
    banner.setAttribute('role', 'region');
    banner.setAttribute('aria-label', 'Install UltimatePOS');
    banner.style.cssText = 'position:fixed;z-index:9999;left:12px;right:12px;bottom:12px;max-width:420px;margin:auto;padding:10px 12px;background:#fff;border:1px solid #dbe2ea;border-radius:8px;box-shadow:0 8px 24px rgba(15,23,42,.18);display:flex;align-items:center;justify-content:space-between;gap:10px;font-size:13px';
    banner.innerHTML = '<span id="pos-pwa-install-label">Install UltimatePOS for quick access</span><span style="display:flex;gap:6px"><button type="button" id="pos-pwa-install-button" class="btn btn-xs btn-primary" style="display:none">Install</button><button type="button" id="pos-pwa-install-close" class="btn btn-xs btn-default" aria-label="Close install prompt">&times;</button></span>';
    document.body.appendChild(banner);

    document.getElementById('pos-pwa-install-close').addEventListener('click', function () {
      banner.remove();
    });

    const installButton = document.getElementById('pos-pwa-install-button');
    installButton.addEventListener('click', function () {
      if (window.offlinePosInstallPrompt) {
        window.offlinePosInstallPrompt.prompt();
      } else if (isIos || isSafari) {
        window.alert('In Safari, tap Share, then choose "Add to Home Screen".');
      }
    });

    if (isIos || isSafari) {
      const label = document.getElementById('pos-pwa-install-label');
      label.textContent = 'Add UltimatePOS to your home screen';
      installButton.textContent = 'How';
      installButton.style.display = 'inline-block';
    }
  }

  function init() {
    ensureGlobalInstallBanner();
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
          const message = error?.message || 'Could not save this sale offline. Please do not close the POS.';
          if (window.toastr) toastr.error(message);
          else alert(message);
        });
      }, true);
    }

    window.addEventListener('beforeinstallprompt', function (event) {
      event.preventDefault();
      window.offlinePosInstallPrompt = event;
      const installButton = document.getElementById('offline-pos-install');
      if (installButton) installButton.style.display = 'inline-block';

      const globalInstallButton = document.getElementById('pos-pwa-install-button');
      if (globalInstallButton) {
        globalInstallButton.textContent = 'Install';
        globalInstallButton.style.display = 'inline-block';
      }
    });

    window.addEventListener('appinstalled', function () {
      window.offlinePosInstallPrompt = null;
      const installButton = document.getElementById('offline-pos-install');
      if (installButton) installButton.style.display = 'none';

      const globalBanner = document.getElementById('pos-pwa-install-banner');
      if (globalBanner) globalBanner.remove();
    });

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
  window.POSOffline.buildOfflineReceipt = buildOfflineReceipt;

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
