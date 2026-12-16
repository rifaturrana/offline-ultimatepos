/**
 * Sync Engine for UltimatePOS Offline Mode
 * Handles queuing, retry logic, conflict resolution, and background sync
 */

import {
  getPendingTransactions,
  updateTransactionSyncStatus,
  getTransactionByServerId,
  getSyncMetadata,
  setSyncMetadata
} from '../db.js';
import { on as onNetwork, isOfflineMode, getServerTime } from '../network.js';

// Configuration
const SYNC_CONFIG = {
  batchSize: 10,
  maxRetries: 5,
  retryDelays: [30000, 120000, 300000, 900000, 3600000], // 30s, 2m, 5m, 15m, 1h
  syncInterval: 60000, // 1 minute when online
  conflictResolution: 'server_wins' // 'server_wins' | 'client_wins' | 'manual'
};

// State
let isSyncing = false;
let syncTimer = null;
let pendingCount = 0;
let syncedCount = 0;
let failedCount = 0;
let lastSyncTime = null;

// Event listeners
const syncListeners = new Map();

/**
 * Emit sync event
 */
function emit(event, data = {}) {
  window.dispatchEvent(new CustomEvent(`pos:sync:${event}`, { detail: data }));

  if (syncListeners.has(event)) {
    syncListeners.get(event).forEach(cb => cb(data));
  }
}

/**
 * Subscribe to sync events
 */
export function on(event, callback) {
  if (!syncListeners.has(event)) {
    syncListeners.set(event, new Set());
  }
  syncListeners.get(event).add(callback);

  return () => {
    if (syncListeners.has(event)) {
      syncListeners.get(event).delete(callback);
    }
  };
}

/**
 * Initialize sync engine
 */
export async function initSyncEngine() {
  console.log('Sync Engine: Initializing...');

  // Load last sync time
  const lastSync = await getSyncMetadata('last_sync_time');
  if (lastSync?.value) {
    lastSyncTime = lastSync.value;
  }

  // Listen for network changes
  onNetwork('online', () => {
    console.log('Sync Engine: Network online, triggering sync');
    scheduleSync();
  });

  onNetwork('offline', () => {
    console.log('Sync Engine: Network offline');
    clearSyncTimer();
  });

  // If already online, start periodic sync
  if (!isOfflineMode()) {
    scheduleSync();
  }

  // Listen for manual sync trigger
  window.addEventListener('pos:manual-sync', () => {
    triggerSync();
  });

  // Listen for SW sync trigger
  window.addEventListener('message', event => {
    if (event.data?.type === 'TRIGGER_SYNC') {
      triggerSync();
    }
  });

  console.log('Sync Engine: Initialized');
  return { triggerSync, getSyncStatus };
}

/**
 * Schedule sync with interval
 */
function scheduleSync() {
  clearSyncTimer();

  // Immediate sync
  triggerSync();

  // Periodic sync
  syncTimer = setInterval(() => {
    if (!isSyncing && !isOfflineMode()) {
      triggerSync();
    }
  }, SYNC_CONFIG.syncInterval);
}

/**
 * Clear sync timer
 */
function clearSyncTimer() {
  if (syncTimer) {
    clearInterval(syncTimer);
    syncTimer = null;
  }
}

/**
 * Trigger sync process
 */
export async function triggerSync() {
  if (isSyncing) {
    console.log('Sync Engine: Sync already in progress');
    return { success: false, reason: 'already_syncing' };
  }

  if (isOfflineMode()) {
    console.log('Sync Engine: Offline, skipping sync');
    return { success: false, reason: 'offline' };
  }

  isSyncing = true;
  emit('started');

  try {
    const transactions = await getPendingTransactions();

    if (transactions.length === 0) {
      console.log('Sync Engine: No pending transactions');
      isSyncing = false;
      emit('completed', { synced: 0, failed: 0 });
      return { success: true, synced: 0, failed: 0 };
    }

    console.log(`Sync Engine: Syncing ${transactions.length} transactions`);

    let synced = 0;
    let failed = 0;
    const errors = [];

    // Process in batches
    for (let i = 0; i < transactions.length; i += SYNC_CONFIG.batchSize) {
      const batch = transactions.slice(i, i + SYNC_CONFIG.batchSize);

      for (const transaction of batch) {
        const result = await syncTransaction(transaction);

        if (result.success) {
          synced++;
        } else {
          failed++;
          errors.push({ id: transaction.id, error: result.error });
        }

        // Update progress
        emit('progress', {
          processed: synced + failed,
          total: transactions.length,
          synced,
          failed
        });
      }
    }

    // Update last sync time
    lastSyncTime = new Date().toISOString();
    await setSyncMetadata('last_sync_time', lastSyncTime);

    syncedCount = synced;
    failedCount = failed;
    pendingCount = await getPendingCount();

    console.log(`Sync Engine: Complete - Synced: ${synced}, Failed: ${failed}`);
    emit('completed', { synced, failed, errors });

    return { success: true, synced, failed, errors };

  } catch (error) {
    console.error('Sync Engine: Sync failed', error);
    isSyncing = false;
    emit('error', { error: error.message });
    return { success: false, error: error.message };
  }
}

/**
 * Sync a single transaction
 */
async function syncTransaction(transaction) {
  // Mark as syncing
  await updateTransactionSyncStatus(transaction.id, {
    status: 'syncing',
    sync_attempts: transaction.sync_attempts + 1
  });

  try {
    // Check for existing server transaction (idempotency)
    if (transaction.server_id) {
      const existing = await getTransactionByServerId(transaction.server_id);
      if (existing && existing.status === 'synced') {
        // Already synced
        await updateTransactionSyncStatus(transaction.id, { status: 'synced' });
        return { success: true, reason: 'already_synced' };
      }
    }

    // Prepare payload
    const payload = prepareSyncPayload(transaction);

    // Send to server
    const response = await fetch('/api/v1/offline-sync/sell', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        'X-Client-UUID': transaction.id // Idempotency key
      },
      body: JSON.stringify(payload),
      credentials: 'same-origin'
    });

    const result = await response.json();

    if (!response.ok) {
      throw new Error(result.message || `HTTP ${response.status}`);
    }

    // Handle server response
    return await handleSyncResponse(transaction, result);

  } catch (error) {
    return await handleSyncError(transaction, error);
  }
}

/**
 * Prepare transaction payload for server
 */
function prepareSyncPayload(transaction) {
  const { id, status: _, sync_attempts: __, created_at: ___, updated_at: ____, server_id: _____, ...txData } = transaction;

  return {
    // Client-generated UUID for idempotency
    client_id: transaction.id,

    // Transaction data
    transaction: txData.transaction,
    sell_lines: txData.sell_lines,
    payments: txData.payments,

    // Metadata
    _offline: true,
    _client_time: transaction.created_at,
    _server_time: getServerTime().toISOString()
  };
}

/**
 * Handle successful sync response
 */
async function handleSyncResponse(transaction, result) {
  if (!result.success) {
    // Server validation failed
    if (result.status === 409 || result.conflict) {
      return handleConflict(transaction, result);
    }

    // Other validation errors - don't retry
    await updateTransactionSyncStatus(transaction.id, {
      status: 'failed',
      last_sync_error: result.message || 'Validation failed',
      conflict_data: result
    });

    return { success: false, error: result.message, retry: false };
  }

  // Success - update with server ID
  await updateTransactionSyncStatus(transaction.id, {
    status: 'synced',
    server_id: result.transaction_id,
    server_version: result.version,
    last_sync_error: null
  });

  // Cache receipt if provided
  if (result.receipt) {
    await cacheReceipt(transaction.id, result.receipt);
  }

  return { success: true, server_id: result.transaction_id };
}

/**
 * Handle sync conflicts
 */
async function handleConflict(transaction, result) {
  console.warn('Sync Engine: Conflict detected', result);

  const conflictData = {
    type: result.conflict_type || 'unknown',
    server_data: result.existing_transaction,
    client_data: transaction,
    message: result.message
  };

  // Auto-resolve based on strategy
  switch (SYNC_CONFIG.conflictResolution) {
    case 'server_wins':
      // Mark as synced with server data
      await updateTransactionSyncStatus(transaction.id, {
        status: 'synced',
        server_id: result.existing_transaction?.id,
        conflict_data: conflictData
      });
      return { success: true, conflict: true, resolved: 'server_wins' };

    case 'client_wins':
      // Retry with force flag (if supported)
      return { success: false, conflict: true, retry: true };

    case 'manual':
    default:
      // Mark as conflict for user resolution
      await updateTransactionSyncStatus(transaction.id, {
        status: 'conflict',
        conflict_data: conflictData
      });
      emit('conflict', { transaction, conflict: conflictData });
      return { success: false, conflict: true, requiresManual: true };
  }
}

/**
 * Handle sync errors (network, server errors)
 */
async function handleSyncError(transaction, error) {
  console.error('Sync Engine: Transaction sync error', error);

  const attempts = transaction.sync_attempts + 1;
  const maxRetries = SYNC_CONFIG.maxRetries;

  if (attempts >= maxRetries) {
    // Max retries exceeded
    await updateTransactionSyncStatus(transaction.id, {
      status: 'failed',
      last_sync_error: error.message,
      sync_attempts: attempts
    });

    emit('failed', { transaction, error: error.message, attempts });
    return { success: false, error: error.message, retry: false, maxRetries: true };
  }

  // Schedule retry with exponential backoff
  const delay = SYNC_CONFIG.retryDelays[Math.min(attempts - 1, SYNC_CONFIG.retryDelays.length - 1)];

  await updateTransactionSyncStatus(transaction.id, {
    status: 'failed', // Will be picked up by next sync
    last_sync_error: error.message,
    sync_attempts: attempts,
    next_retry_at: new Date(Date.now() + delay).toISOString()
  });

  return { success: false, error: error.message, retry: true, delay };
}

/**
 * Cache receipt from server
 */
async function cacheReceipt(transactionId, receipt) {
  try {
    const { saveReceipt } = await import('../db.js');
    await saveReceipt({
      transaction_id: transactionId,
      html: receipt.html,
      print_type: receipt.print_type,
      data: receipt.data,
      created_at: new Date().toISOString()
    });
  } catch (e) {
    console.warn('Sync Engine: Failed to cache receipt', e);
  }
}

/**
 * Get pending transaction count
 */
async function getPendingCount() {
  const transactions = await getPendingTransactions();
  return transactions.length;
}

/**
 * Get sync status for UI
 */
export function getSyncStatus() {
  return {
    isSyncing,
    pendingCount,
    syncedCount,
    failedCount,
    lastSyncTime,
    config: SYNC_CONFIG
  };
}

/**
 * Retry failed transaction
 */
export async function retryTransaction(transactionId) {
  const { get } = await import('../db.js');
  const transaction = await get('offline_transactions', transactionId);

  if (!transaction) return { success: false, error: 'Not found' };

  // Reset for retry
  await updateTransactionSyncStatus(transactionId, {
    status: 'pending',
    sync_attempts: 0,
    last_sync_error: null
  });

  // Trigger sync
  return triggerSync();
}

/**
 * Resolve conflict manually
 */
export async function resolveConflict(transactionId, resolution) {
  // resolution: 'use_server' | 'use_client' | 'merge'
  const { get } = await import('../db.js');
  const transaction = await get('offline_transactions', transactionId);

  if (!transaction || transaction.status !== 'conflict') {
    return { success: false, error: 'No conflict to resolve' };
  }

  switch (resolution) {
    case 'use_server':
      await updateTransactionSyncStatus(transactionId, {
        status: 'synced',
        server_id: transaction.conflict_data?.server_data?.id
      });
      break;

    case 'use_client':
      // Retry sync
      await updateTransactionSyncStatus(transactionId, {
        status: 'pending',
        sync_attempts: 0
      });
      return triggerSync();

    case 'merge':
      // Merge logic would go here
      // For now, default to server
      await updateTransactionSyncStatus(transactionId, {
        status: 'synced',
        server_id: transaction.conflict_data?.server_data?.id
      });
      break;
  }

  return { success: true };
}

/**
 * Clear synced transactions (cleanup)
 */
export async function clearSyncedTransactions(olderThanDays = 7) {
  const { getAll, deleteRecord } = await import('../db.js');
  const transactions = await getAll('offline_transactions');

  const cutoff = new Date(Date.now() - olderThanDays * 24 * 60 * 60 * 1000);
  let cleared = 0;

  for (const tx of transactions) {
    if (tx.status === 'synced' && new Date(tx.updated_at) < cutoff) {
      await deleteRecord('offline_transactions', tx.id);
      cleared++;
    }
  }

  console.log(`Sync Engine: Cleared ${cleared} old synced transactions`);
  return cleared;
}

/**
 * Get all conflicts for UI
 */
export async function getConflicts() {
  const { getAll } = await import('../db.js');
  const transactions = await getAll('offline_transactions');
  return transactions.filter(t => t.status === 'conflict');
}

export default {
  init: initSyncEngine,
  triggerSync,
  getSyncStatus,
  retryTransaction,
  resolveConflict,
  clearSyncedTransactions,
  getConflicts,
  on
};