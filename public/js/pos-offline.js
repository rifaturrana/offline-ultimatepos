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
    banner.innerHTML = '<span id="offline-pos-status" role="status" aria-live="polite">Online</span><span style="display:flex;align-items:center;gap:8px;flex-shrink:0"><button type="button" id="offline-pos-continue" class="btn btn-xs btn-primary" style="display:none">Continue with POS Create</button><button type="button" id="offline-pos-sync" class="btn btn-xs btn-primary">Sync now</button><button type="button" id="offline-pos-details" class="btn btn-xs btn-default" aria-label="Open sync details">Details</button></span>';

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
    const contactMutations = await getAllRecords('offline_contacts');
    const counts = transactions.reduce(function (result, transaction) {
      result[transaction.status] = (result[transaction.status] || 0) + 1;
      return result;
    }, {});
    const pendingContacts = contactMutations.filter(function (mutation) { return mutation.status === 'pending' || mutation.status === 'syncing'; }).length;
    const failedContacts = contactMutations.filter(function (mutation) { return mutation.status === 'failed'; }).length;
    document.getElementById('offline-sync-summary').textContent = 'Pending: ' + ((counts.pending || 0) + pendingContacts) + ' | Failed: ' + ((counts.failed || 0) + failedContacts) + ' | Conflict: ' + (counts.conflict || 0) + ' | Synced: ' + (counts.synced || 0);

    const list = document.getElementById('offline-sync-list');
    list.innerHTML = '';
    contactMutations.filter(function (mutation) { return mutation.status !== 'synced'; }).forEach(function (mutation) {
      const row = document.createElement('div');
      row.style.cssText = 'border-top:1px solid #ddd;padding:10px 0';
      row.textContent = 'Customer ' + mutation.action + ' | ' + (mutation.contact?.name || mutation.contact?.first_name || mutation.local_contact_id) + ' | ' + (mutation.status || 'pending');
      if (mutation.last_sync_error) {
        const error = document.createElement('div');
        error.style.cssText = 'color:#a61b1b;margin-top:4px';
        error.textContent = 'Error: ' + mutation.last_sync_error;
        row.appendChild(error);
      }
      if (mutation.status === 'failed') {
        const edit = document.createElement('button');
        edit.type = 'button';
        edit.className = 'btn btn-xs btn-primary';
        edit.textContent = 'Edit';
        edit.style.marginLeft = '8px';
        edit.addEventListener('click', function () {
          openContactMutationEditor(mutation).catch(function (error) {
            console.error('Offline POS: Could not edit failed customer', error);
            if (window.toastr) toastr.error(error.message || 'Could not open this customer for correction.');
          });
        });
        row.appendChild(edit);
      }
      list.appendChild(row);
    });
    transactions.filter(function (transaction) { return transaction.status !== 'synced'; }).forEach(function (transaction) {
      const row = document.createElement('div');
      row.style.cssText = 'border-top:1px solid #ddd;padding:10px 0';
      row.textContent = transaction.id + ' | ' + (transaction.status || 'pending') + ' | ' + (transaction.created_at || '');
      if (transaction.last_sync_error) {
        const error = document.createElement('div');
        error.style.cssText = 'color:#a61b1b;margin-top:4px';
        error.textContent = 'Error: ' + transaction.last_sync_error;
        row.appendChild(error);
      }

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
            if (window.toastr) toastr.error(error.message || 'Could not sync this offline sale.');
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
            if (window.toastr) toastr.error(error.message || 'Could not retry this offline sale.');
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
    const isCustomerPage = window.location.pathname === '/contacts' && new URLSearchParams(window.location.search).get('type') === 'customer';
    const status = document.getElementById('offline-pos-status');
    document.querySelectorAll('.offline-transactions-tab').forEach(function (tab) {
      tab.style.display = online ? 'none' : '';
    });
    const activeOfflinePane = document.querySelector('#tab_offline.active, #tab_offline_sidebar.active');
    if (activeOfflinePane) renderOfflineTransactions(activeOfflinePane.id).catch(console.error);

    Promise.all([getAllTransactions(), getAllRecords('offline_contacts')]).then(function (results) {
      const transactions = results[0];
      const contactMutations = results[1];
      const pending = transactions.filter(function (transaction) { return transaction.status === 'pending' || transaction.status === 'syncing'; }).length
        + contactMutations.filter(function (mutation) { return mutation.status === 'pending' || mutation.status === 'syncing'; }).length;
      const failed = transactions.filter(function (transaction) { return transaction.status === 'failed' || transaction.status === 'conflict'; }).length
        + contactMutations.filter(function (mutation) { return mutation.status === 'failed'; }).length;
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

  async function processSyncQueue(transactionId) {
    if (isOffline()) return;
    await syncOfflineProducts();
    await syncOfflineContacts();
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
      if (await resolveOfflineCustomerId(transaction)) readyTransactions.push(transaction);
    }
    transactions = readyTransactions;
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

    transaction.last_sync_error = customerMutation?.last_sync_error
      ? 'Waiting for customer sync: ' + customerMutation.last_sync_error
      : 'Waiting for the offline customer to sync before this sale can be sent.';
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
        const result = await response.json();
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
        const result = await response.json();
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
    const localId = mutation.local_product_id;

    if (!product?.id || !variation?.id) {
      mutation.status = 'failed';
      mutation.last_sync_error = 'Invalid product sync response';
      mutation.updated_at = new Date().toISOString();
      await putRecord(PRODUCT_STORE, mutation);
      return;
    }

    const productData = {
      ...mutation.product,
      id: variation.id,
      product_id: product.id,
      variation_id: variation.id,
      server_product_id: product.id,
      server_variation_id: variation.id,
      updated_at: new Date().toISOString()
    };

    await putRecord('products', productData);

    if (localId && localId !== variation.id) {
      await replaceProductId('offline_transactions', localId, variation.id, product.id);
      await replaceProductId('offline_drafts', localId, variation.id, product.id);
      const cart = await getRecord('offline_cart', 'current');
      if (cart?.payload) {
        let updated = false;
        const products = getProductLines(cart.payload);
        products.forEach(function (line) {
          if (String(line.variation_id || line.product_id) === String(localId)) {
            line.variation_id = variation.id;
            line.product_id = product.id;
            updated = true;
          }
        });
        if (updated) await putRecord('offline_cart', cart);
      }
    }

    // Delete the synced product mutation from IndexedDB to prevent bloat
    // The server now holds the source of truth with is_offline flag
    await deleteRecord(PRODUCT_STORE, mutation.id);
  }

  async function replaceProductId(storeName, localVariationId, serverVariationId, serverProductId, payloadKey) {
    const records = await getAllRecords(storeName);
    for (const record of records) {
      if (record[payloadKey]) {
        let updated = false;
        const products = getProductLines(record[payloadKey]);
        products.forEach(function (line) {
          if (String(line.variation_id || line.product_id) === String(localVariationId)) {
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

    // Delete the synced contact mutation from IndexedDB to prevent bloat
    // The server now holds the source of truth with is_offline flag
    await deleteRecord('offline_contacts', mutation.id);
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

    return '<!doctype html><html><head><meta charset="utf-8"><title>Offline Invoice ' + escapeHtml(transaction.id) + '</title><style>@media print{body{margin:0}.offline-actions{display:none}}body{font-family:Arial,sans-serif;color:#111;max-width:420px;margin:0 auto;padding:18px}.header{text-align:center;border-bottom:2px solid #111;padding-bottom:10px;margin-bottom:12px}.header h1{font-size:18px;margin:0 0 4px}.header p{margin:2px 0;font-size:12px}.meta{display:flex;justify-content:space-between;gap:12px;font-size:12px}.meta div{width:50%}table{width:100%;border-collapse:collapse;font-size:12px;margin-top:12px}th{border-bottom:1px solid #333;padding:6px 4px;text-align:left}td{border-bottom:1px dotted #bbb;padding:6px 4px}tfoot td{border:0}.totals td:first-child{text-align:right}.status{margin-top:14px;border:1px dashed #333;padding:8px;text-align:center;font-weight:bold}.offline-actions{text-align:center;margin:14px 0}</style></head><body><div class="offline-actions"><button onclick="window.print()">Print Invoice</button></div><div class="header"><h1>' + escapeHtml(businessName) + '</h1>' + (locationName ? '<p>' + escapeHtml(locationName) + '</p>' : '') + (locationAddress ? '<p>' + escapeHtml(locationAddress) + '</p>' : '') + '</div><div class="meta"><div><strong>Customer</strong><br>' + escapeHtml(customerName) + (customerMobile ? '<br>' + escapeHtml(customerMobile) : '') + '</div><div><strong>Offline Invoice</strong><br>' + escapeHtml(transaction.created_at) + '<br>ID: ' + escapeHtml(transaction.id) + '</div></div><table><thead><tr><th>Item</th><th>Qty</th><th align="right">Price</th><th align="right">Amount</th></tr></thead><tbody>' + rows + '</tbody></table><table class="totals"><tbody><tr><td>Subtotal / Total</td><td align="right"><strong>' + formatAmount(invoiceTotal) + '</strong></td></tr></tbody></table><table><tbody>' + paymentRows + '<tr><td>Change</td><td align="right">' + formatAmount(changeReturn) + '</td></tr><tr><td>Balance due</td><td align="right"><strong>' + formatAmount(balanceDue) + '</strong></td></tr></tbody></table><div class="status">OFFLINE - NOT YET SYNCHRONIZED</div><p style="text-align:center;font-size:11px">Keep this invoice and client ID until synchronization completes.</p></body></html>';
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
    const width = layout.design === 'slim2' ? '260px' : layout.design === 'slim' ? '340px' : '760px';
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
      + 'body{font-family:Arial,sans-serif;color:#111;max-width:' + width + ';margin:0 auto;padding:18px;font-size:' + (compact ? '12px' : '14px') + '}'
      + '.receipt-header{text-align:center;border-bottom:2px solid ' + accent + ';padding-bottom:12px;margin-bottom:14px}.receipt-header h1{font-size:20px;margin:6px 0}.receipt-logo{max-width:180px;max-height:80px;object-fit:contain}.receipt-meta{display:flex;justify-content:space-between;gap:16px;margin:14px 0}.receipt-meta section{flex:1}h2{font-size:14px;margin:16px 0 6px;border-bottom:1px solid #bbb;padding-bottom:4px}table{width:100%;border-collapse:collapse;margin:8px 0}th,td{padding:6px 4px;border-bottom:1px solid #ddd;text-align:left}.number{text-align:right;white-space:nowrap}.totals{max-width:360px;margin-left:auto}.footer{border-top:1px solid #aaa;margin-top:18px;padding-top:10px;text-align:center}.offline-actions{display:none}@media print{body{margin:0;padding:8px}}'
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
    document.querySelectorAll('link[rel="stylesheet"], style').forEach(function (asset) {
      parsed.head.appendChild(asset.cloneNode(true));
    });
    const printScript = parsed.createElement('script');
    printScript.textContent = 'window.addEventListener("afterprint",function(){window.frameElement.remove()});window.onload=function(){window.focus();window.print()}';
    parsed.body.appendChild(printScript);
    const frame = document.createElement('iframe');
    frame.setAttribute('aria-hidden', 'true');
    frame.style.cssText = 'position:fixed;width:0;height:0;border:0;';
    frame.srcdoc = '<!doctype html>' + parsed.documentElement.outerHTML;
    document.body.appendChild(frame);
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
        const receipt = await getRecord('receipts', dialog.dataset.transactionId);
        if (receipt?.html) printOfflineReceipt(receipt.html);
        else if (window.toastr) toastr.error('The saved invoice could not be found on this device.');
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

          // Delete the synced transaction from IndexedDB to prevent bloat
          // The server now holds the source of truth with is_offline flag
          store.delete(id);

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

  async function openContactMutationEditor(mutation) {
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

    const cachedCustomer = await getRecord('customers', mutation.local_contact_id);
    const customer = {
      ...cachedCustomer,
      ...mutation.contact,
      id: mutation.local_contact_id,
      type: mutation.contact?.type || cachedCustomer?.type || 'customer'
    };
    const html = buildOfflineEditForm(templateRecord?.value, customer);
    if (!html) throw new Error('The customer form is not cached. Open the customer form online, then try again.');

    let modal = document.querySelector('.contact_modal');
    if (!modal) {
      modal = document.createElement('div');
      modal.className = 'modal fade contact_modal';
      modal.tabIndex = -1;
      document.body.appendChild(modal);
    }
    modal.innerHTML = html;
    const form = modal.querySelector('#contact_edit_form');
    if (!form) throw new Error('Could not prepare the customer correction form.');
    form.dataset.offlineMutationId = mutation.id;
    populateContactForm(form, customer);

    if (window.jQuery) window.jQuery(modal).modal('show');
    else modal.style.display = 'block';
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
        && requestPath === '/contacts' && requestType === 'customer') {
        const originalSuccess = options.success;
        options.success = function (result) {
          cacheCustomerRows(result);
          if (typeof originalSuccess === 'function') originalSuccess.apply(this, arguments);
        };
      }

      const correctionForm = Array.from(document.querySelectorAll('form#quick_add_contact, form#contact_add_form, form#contact_edit_form'))
        .find(function (candidate) {
          return candidate.dataset.offlineMutationId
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
            showOfflineSaleSaved(result.client_uuid);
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

  function attachQuickAddFormHook(form) {
    if (form.dataset.offlineHooked === '1') return;
    form.dataset.offlineHooked = '1';

    form.addEventListener('submit', async function (event) {
      if (!isOffline()) return;
      event.preventDefault();
      event.stopImmediatePropagation();

      const formData = new FormData(form);
      const productData = {};
      for (const [key, value] of formData.entries()) {
        setNested(productData, key, value);
      }

      productData.business_id = document.body.dataset.businessId || null;
      productData.created_by = document.body.dataset.userId || null;
      productData.type = productData.type || 'single';

      const localProductId = 'local-product-' + uuid();
      const localVariationId = 'local-variation-' + uuid();

      const offlineProduct = {
        id: localProductId,
        local_product_id: localProductId,
        local_variation_id: localVariationId,
        product: productData,
        status: 'pending',
        sync_attempts: 0,
        last_sync_error: null,
        created_at: new Date().toISOString(),
        updated_at: new Date().toISOString()
      };

      await putRecord(PRODUCT_STORE, offlineProduct);

      const tempProduct = {
        product_id: localProductId,
        variation_id: localVariationId,
        id: localVariationId,
        name: productData.name,
        product_name: productData.name,
        sku: productData.sku || '',
        sub_sku: '',
        sell_price: Number(productData.single_dsp || productData.single_dpp || 0),
        sell_price_inc_tax: Number(productData.single_dsp_inc_tax || productData.single_dpp_inc_tax || 0),
        default_sell_price: Number(productData.single_dsp || productData.single_dpp || 0),
        unit_price: Number(productData.single_dsp || productData.single_dpp || 0),
        unit_price_inc_tax: Number(productData.single_dsp_inc_tax || productData.single_dpp_inc_tax || 0),
        enable_stock: productData.enable_stock == 1 ? 1 : 0,
        tax_id: productData.tax || '',
        tax_percent: 0,
        unit: '',
        type: productData.type || 'single',
        has_modifiers: 0,
        enable_sr_no: productData.enable_sr_no == 1 ? 1 : 0,
        qty_available: 0
      };

      const rowCount = parseInt(document.getElementById('product_row_count')?.value || '0', 10);
      const html = buildOfflineRow(tempProduct, rowCount);

      if (typeof pos_insert_product_row === 'function') {
        pos_insert_product_row({ success: true, html_content: html, enable_sr_no: '0' });
      } else {
        document.querySelector('#pos_table tbody')?.insertAdjacentHTML('beforeend', html);
      }

      const insertedRow = document.querySelector('#pos_table tbody tr.product_row:last-child');
      if (insertedRow) {
        insertedRow.dataset.localProductId = localProductId;
        insertedRow.dataset.localVariationId = localVariationId;
      }

      await saveOfflineCartSnapshot();

      const modal = document.querySelector('.quick_add_product_modal');
      if (modal && window.jQuery) {
        window.jQuery(modal).modal('hide');
      }
      if (window.toastr) toastr.success('Product added offline. Will sync when online.');
      else alert('Product added offline. Will sync when online.');
    }, true);
  }

  function initOfflineProductHooks() {
    const quickAddForm = document.getElementById('quick_add_product_form');
    if (quickAddForm) attachQuickAddFormHook(quickAddForm);

    const observer = new MutationObserver(function (mutations) {
      mutations.forEach(function (mutation) {
        mutation.addedNodes.forEach(function (node) {
          if (node.nodeType === 1) {
            if (node.id === 'quick_add_product_form') {
              attachQuickAddFormHook(node);
            }
            const form = node.querySelector?.('#quick_add_product_form');
            if (form) attachQuickAddFormHook(form);
          }
        });
      });
    });
    observer.observe(document.body, { childList: true, subtree: true });
  }

  function init() {
    ensureBanner();
    ensureSyncModal();
    initSyncLeader();
    updateBanner();

    preloadReferenceData().catch(console.error);
    cacheCustomerCreateForm().catch(console.error);
    initOfflineCartHooks();
    initOfflineContactHooks();
    initOfflineProductHooks();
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
