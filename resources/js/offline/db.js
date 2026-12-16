/**
 * IndexedDB Wrapper for UltimatePOS Offline Mode
 * Uses idb library for promise-based IndexedDB operations
 */

import { openDB, deleteDB } from 'idb';

const DB_NAME = 'ultimatepos_offline';
const DB_VERSION = 1;

// Store configurations
const STORE_CONFIGS = {
  products: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'location_id', keyPath: 'location_id' },
      { name: 'sku', keyPath: 'sku' },
      { name: 'sub_sku', keyPath: 'sub_sku' },
      { name: 'name', keyPath: 'name' },
      { name: 'category_id', keyPath: 'category_id' },
      { name: 'brand_id', keyPath: 'brand_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 24 * 60 * 60 * 1000 // 24 hours
  },
  customers: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'name', keyPath: 'name' },
      { name: 'mobile', keyPath: 'mobile' },
      { name: 'email', keyPath: 'email' },
      { name: 'customer_group_id', keyPath: 'customer_group_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 24 * 60 * 60 * 1000
  },
  business_settings: {
    keyPath: 'business_id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 7 * 24 * 60 * 60 * 1000 // 7 days
  },
  tax_rates: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 7 * 24 * 60 * 60 * 1000
  },
  payment_types: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'location_id', keyPath: 'location_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 7 * 24 * 60 * 60 * 1000
  },
  selling_price_groups: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 7 * 24 * 60 * 60 * 1000
  },
  offline_transactions: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'location_id', keyPath: 'location_id' },
      { name: 'status', keyPath: 'status' },
      { name: 'created_at', keyPath: 'created_at' },
      { name: 'sync_attempts', keyPath: 'sync_attempts' },
      { name: 'server_id', keyPath: 'server_id' }
    ],
    // No TTL - keep until synced
  },
  offline_drafts: {
    keyPath: 'id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'location_id', keyPath: 'location_id' },
      { name: 'server_id', keyPath: 'server_id' },
      { name: 'updated_at', keyPath: 'updated_at' }
    ],
    ttl: 30 * 24 * 60 * 60 * 1000 // 30 days
  },
  sync_metadata: {
    keyPath: 'key',
    // No indexes needed
  },
  receipts: {
    keyPath: 'transaction_id',
    indexes: [
      { name: 'business_id', keyPath: 'business_id' },
      { name: 'created_at', keyPath: 'created_at' }
    ],
    ttl: 30 * 24 * 60 * 60 * 1000 // 30 days
  }
};

let dbInstance = null;

/**
 * Initialize and open the database
 * @returns {Promise<IDBDatabase>}
 */
export async function initDB() {
  if (dbInstance) return dbInstance;

  dbInstance = await openDB(DB_NAME, DB_VERSION, {
    upgrade(db, oldVersion, newVersion, transaction) {
      // Create all object stores
      Object.entries(STORE_CONFIGS).forEach(([storeName, config]) => {
        if (!db.objectStoreNames.contains(storeName)) {
          const store = db.createObjectStore(storeName, { keyPath: config.keyPath });

          // Create indexes
          config.indexes?.forEach(index => {
            if (!store.indexNames.contains(index.name)) {
              store.createIndex(index.name, index.keyPath, { unique: false });
            }
          });
        }
      });
    },
    blocked() {
      console.warn('Offline DB: Upgrade blocked by other tabs');
    },
    blocking() {
      console.warn('Offline DB: Blocking other tabs from upgrading');
    }
  });

  // Set up event listeners for cross-tab coordination
  dbInstance.onclose = () => {
    console.log('Offline DB: Connection closed');
    dbInstance = null;
  };

  dbInstance.onversionchange = () => {
    console.log('Offline DB: Version change detected, closing');
    dbInstance.close();
    dbInstance = null;
  };

  console.log('Offline DB: Initialized successfully');
  return dbInstance;
}

/**
 * Get database instance (initializes if needed)
 * @returns {Promise<IDBDatabase>}
 */
export async function getDB() {
  if (!dbInstance) {
    await initDB();
  }
  return dbInstance;
}

/**
 * Generic CRUD operations
 */

// Create or update a record
export async function put(storeName, record) {
  const db = await getDB();
  const tx = db.transaction(storeName, 'readwrite');
  await tx.store.put(record);
  await tx.done;
  return record;
}

// Get a record by key
export async function get(storeName, key) {
  const db = await getDB();
  return db.get(storeName, key);
}

// Get all records from a store
export async function getAll(storeName) {
  const db = await getDB();
  return db.getAll(storeName);
}

// Get records by index
export async function getByIndex(storeName, indexName, value) {
  const db = await getDB();
  return db.getAllFromIndex(storeName, indexName, value);
}

// Get records by index with range
export async function getByIndexRange(storeName, indexName, range) {
  const db = await getDB();
  return db.getAllFromIndex(storeName, indexName, range);
}

// Delete a record
export async function deleteRecord(storeName, key) {
  const db = await getDB();
  const tx = db.transaction(storeName, 'readwrite');
  await tx.store.delete(key);
  await tx.done;
}

// Clear all records in a store
export async function clear(storeName) {
  const db = await getDB();
  const tx = db.transaction(storeName, 'readwrite');
  await tx.store.clear();
  await tx.done;
}

// Count records
export async function count(storeName) {
  const db = await getDB();
  return db.count(storeName);
}

/**
 * TTL-based cleanup
 */
export async function cleanupExpiredRecords() {
  const now = Date.now();

  for (const [storeName, config] of Object.entries(STORE_CONFIGS)) {
    if (!config.ttl) continue; // Skip stores without TTL

    try {
      const records = await getAll(storeName);
      const expiredKeys = records
        .filter(r => r.updated_at && (now - new Date(r.updated_at).getTime()) > config.ttl)
        .map(r => r[config.keyPath]);

      if (expiredKeys.length > 0) {
        const db = await getDB();
        const tx = db.transaction(storeName, 'readwrite');
        expiredKeys.forEach(key => tx.store.delete(key));
        await tx.done;
        console.log(`Offline DB: Cleaned ${expiredKeys.length} expired records from ${storeName}`);
      }
    } catch (error) {
      console.error(`Offline DB: Cleanup failed for ${storeName}`, error);
    }
  }
}

/**
 * Transaction-specific operations
 */

// Save offline transaction
export async function saveOfflineTransaction(transaction) {
  return put('offline_transactions', {
    ...transaction,
    updated_at: new Date().toISOString()
  });
}

// Get pending transactions for sync
export async function getPendingTransactions(businessId = null) {
  const db = await getDB();
  const index = db.transaction('offline_transactions').store.index('status');

  // Get all pending and failed transactions
  const pending = await index.getAll('pending');
  const failed = await index.getAll('failed');

  let transactions = [...pending, ...failed];

  // Filter by business if provided
  if (businessId) {
    transactions = transactions.filter(t => t.business_id === businessId);
  }

  // Sort by created_at (FIFO)
  return transactions.sort((a, b) => new Date(a.created_at) - new Date(b.created_at));
}

// Update transaction sync status
export async function updateTransactionSyncStatus(transactionId, updates) {
  const transaction = await get('offline_transactions', transactionId);
  if (!transaction) return null;

  const updated = { ...transaction, ...updates, updated_at: new Date().toISOString() };
  return put('offline_transactions', updated);
}

// Get transaction by server ID (for conflict detection)
export async function getTransactionByServerId(serverId) {
  const db = await getDB();
  const index = db.transaction('offline_transactions').store.index('server_id');
  return index.get(serverId);
}

/**
 * Draft operations (suspended sales)
 */
export async function saveDraft(draft) {
  return put('offline_drafts', {
    ...draft,
    updated_at: new Date().toISOString()
  });
}

export async function getDraft(id) {
  return get('offline_drafts', id);
}

export async function getDraftsByBusiness(businessId) {
  return getByIndex('offline_drafts', 'business_id', businessId);
}

export async function deleteDraft(id) {
  return deleteRecord('offline_drafts', id);
}

/**
 * Sync metadata operations
 */
export async function getSyncMetadata(key) {
  return get('sync_metadata', key);
}

export async function setSyncMetadata(key, value) {
  return put('sync_metadata', { key, value, updated_at: new Date().toISOString() });
}

/**
 * Receipt operations
 */
export async function saveReceipt(receipt) {
  return put('receipts', {
    ...receipt,
    created_at: receipt.created_at || new Date().toISOString()
  });
}

export async function getReceipt(transactionId) {
  return get('receipts', transactionId);
}

/**
 * Product cache operations
 */
export async function saveProducts(products, businessId, locationId) {
  const db = await getDB();
  const tx = db.transaction('products', 'readwrite');

  const timestamp = new Date().toISOString();
  for (const product of products) {
    await tx.store.put({
      ...product,
      business_id: businessId,
      location_id: locationId,
      updated_at: timestamp
    });
  }

  await tx.done;
  return products.length;
}

export async function searchProducts(query, businessId, locationId = null) {
  const db = await getDB();

  // Search by name, sku, sub_sku using index
  const results = [];
  const searchTerm = query.toLowerCase();

  // Get all products for business
  const allProducts = await getByIndex('products', 'business_id', businessId);

  for (const product of allProducts) {
    // Filter by location if specified
    if (locationId && product.location_id !== locationId && product.location_id !== null) {
      continue;
    }

    // Match search term
    if (
      product.name?.toLowerCase().includes(searchTerm) ||
      product.sku?.toLowerCase().includes(searchTerm) ||
      product.sub_sku?.toLowerCase().includes(searchTerm)
    ) {
      results.push(product);
    }
  }

  return results.slice(0, 50); // Limit results
}

export async function getProductByVariationId(variationId, businessId) {
  const products = await getByIndex('products', 'business_id', businessId);
  return products.find(p => p.id === variationId || p.variation_id === variationId);
}

/**
 * Customer cache operations
 */
export async function saveCustomers(customers, businessId) {
  const db = await getDB();
  const tx = db.transaction('customers', 'readwrite');

  const timestamp = new Date().toISOString();
  for (const customer of customers) {
    await tx.store.put({
      ...customer,
      business_id: businessId,
      updated_at: timestamp
    });
  }

  await tx.done;
  return customers.length;
}

export async function searchCustomers(query, businessId) {
  const customers = await getByIndex('customers', 'business_id', businessId);
  const searchTerm = query.toLowerCase();

  return customers.filter(c =>
    c.name?.toLowerCase().includes(searchTerm) ||
    c.mobile?.includes(searchTerm) ||
    c.email?.toLowerCase().includes(searchTerm)
  ).slice(0, 20);
}

/**
 * Settings cache operations
 */
export async function saveBusinessSettings(settings, businessId) {
  return put('business_settings', {
    business_id: businessId,
    ...settings,
    updated_at: new Date().toISOString()
  });
}

export async function getBusinessSettings(businessId) {
  return get('business_settings', businessId);
}

export async function saveTaxRates(taxRates, businessId) {
  const db = await getDB();
  const tx = db.transaction('tax_rates', 'readwrite');

  const timestamp = new Date().toISOString();
  for (const tax of taxRates) {
    await tx.store.put({
      ...tax,
      business_id: businessId,
      updated_at: timestamp
    });
  }

  await tx.done;
}

export async function getTaxRates(businessId) {
  return getByIndex('tax_rates', 'business_id', businessId);
}

export async function savePaymentTypes(paymentTypes, businessId, locationId) {
  const db = await getDB();
  const tx = db.transaction('payment_types', 'readwrite');

  const timestamp = new Date().toISOString();
  for (const pt of paymentTypes) {
    await tx.store.put({
      ...pt,
      business_id: businessId,
      location_id: locationId,
      updated_at: timestamp
    });
  }

  await tx.done;
}

export async function getPaymentTypes(businessId, locationId) {
  const all = await getByIndex('payment_types', 'business_id', businessId);
  return all.filter(pt => pt.location_id === locationId || pt.location_id === null);
}

export async function saveSellingPriceGroups(priceGroups, businessId) {
  const db = await getDB();
  const tx = db.transaction('selling_price_groups', 'readwrite');

  const timestamp = new Date().toISOString();
  for (const pg of priceGroups) {
    await tx.store.put({
      ...pg,
      business_id: businessId,
      updated_at: timestamp
    });
  }

  await tx.done;
}

export async function getSellingPriceGroups(businessId) {
  return getByIndex('selling_price_groups', 'business_id', businessId);
}

/**
 * Database maintenance
 */
export async function getDatabaseSize() {
  if (!navigator.storage?.estimate) return null;

  const estimate = await navigator.storage.estimate();
  return {
    usage: estimate.usage,
    quota: estimate.quota,
    usageMB: (estimate.usage / 1024 / 1024).toFixed(2),
    quotaMB: (estimate.quota / 1024 / 1024).toFixed(2),
    percentUsed: ((estimate.usage / estimate.quota) * 100).toFixed(1)
  };
}

export async function clearAllData() {
  const db = await getDB();
  const storeNames = Object.keys(STORE_CONFIGS);

  for (const storeName of storeNames) {
    await clear(storeName);
  }

  console.log('Offline DB: All data cleared');
}

/**
 * Migration helper (for future versions)
 */
export async function migrateDatabase(migrationFn) {
  const db = await getDB();
  await migrationFn(db);
}

export default {
  initDB,
  getDB,
  put,
  get,
  getAll,
  getByIndex,
  getByIndexRange,
  delete: deleteRecord,
  clear,
  count,
  cleanupExpiredRecords,
  saveOfflineTransaction,
  getPendingTransactions,
  updateTransactionSyncStatus,
  getTransactionByServerId,
  saveDraft,
  getDraft,
  getDraftsByBusiness,
  deleteDraft,
  getSyncMetadata,
  setSyncMetadata,
  saveReceipt,
  getReceipt,
  saveProducts,
  searchProducts,
  getProductByVariationId,
  saveCustomers,
  searchCustomers,
  saveBusinessSettings,
  getBusinessSettings,
  saveTaxRates,
  getTaxRates,
  savePaymentTypes,
  getPaymentTypes,
  saveSellingPriceGroups,
  getSellingPriceGroups,
  getDatabaseSize,
  clearAllData,
  migrateDatabase
};