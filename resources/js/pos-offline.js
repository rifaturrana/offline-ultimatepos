/**
 * UltimatePOS Offline Mode - Main Entry Point
 * Initializes all offline modules and coordinates them
 */

import { initDB, cleanupExpiredRecords, getDatabaseSize } from './offline/db.js';
import { initNetworkDetection, on as onNetwork, getNetworkStatus } from './offline/network.js';
import { initSyncEngine, triggerSync, getSyncStatus } from './offline/sync/sync-engine.js';
import { initProductCache, preloadProducts } from './offline/cache/products.js';
import { initCustomerCache, preloadCustomers } from './offline/cache/customers.js';
import { initSettingsCache, preloadSettings } from './offline/cache/settings.js';
import { initPOSCart, getCart } from './offline/pos/cart.js';
import { initOfflineBanner } from './offline/ui/banner.js';
import { initSyncModal } from './offline/ui/sync-modal.js';

// Global state
window.POSOffline = {
  version: '1.0.0',
  initialized: false,
  modules: {}
};

/**
 * Initialize all offline modules
 */
export async function initPOSOffline(config = {}) {
  if (window.POSOffline.initialized) {
    console.log('POS Offline: Already initialized');
    return window.POSOffline;
  }

  console.log('POS Offline: Initializing...', config);

  try {
    // 1. Initialize IndexedDB
    await initDB();
    console.log('POS Offline: IndexedDB ready');

    // Cleanup expired records on startup
    cleanupExpiredRecords().catch(console.error);

    // 2. Initialize network detection
    initNetworkDetection();
    console.log('POS Offline: Network detection ready');

    // 3. Initialize caches
    window.POSOffline.modules.products = await initProductCache();
    window.POSOffline.modules.customers = await initCustomerCache();
    window.POSOffline.modules.settings = await initSettingsCache();
    console.log('POS Offline: Caches initialized');

    // 4. Initialize POS cart
    window.POSOffline.modules.cart = initPOSCart();
    console.log('POS Offline: Cart initialized');

    // 5. Initialize sync engine
    window.POSOffline.modules.sync = await initSyncEngine();
    console.log('POS Offline: Sync engine initialized');

    // 6. Initialize UI components
    window.POSOffline.modules.banner = initOfflineBanner();
    window.POSOffline.modules.syncModal = initSyncModal();
    console.log('POS Offline: UI components initialized');

    // 7. Preload data if on POS page
    if (isPOSPage()) {
      await preloadPOSData(config);
    }

    // 8. Register Service Worker
    await registerServiceWorker();

    // 9. Set up cross-tab coordination
    setupCrossTabCoordination();

    window.POSOffline.initialized = true;
    console.log('POS Offline: Initialization complete');

    // Emit ready event
    window.dispatchEvent(new CustomEvent('pos:offline:ready', {
      detail: { config, status: getNetworkStatus() }
    }));

    return window.POSOffline;

  } catch (error) {
    console.error('POS Offline: Initialization failed', error);
    throw error;
  }
}

/**
 * Check if current page is a POS page
 */
function isPOSPage() {
  const path = window.location.pathname;
  return path.includes('/sell-pos') || path.includes('/pos');
}

/**
 * Preload POS data (products, customers, settings)
 */
async function preloadPOSData(config) {
  const businessId = getBusinessId();
  const locationId = getLocationId();

  if (!businessId) {
    console.warn('POS Offline: No business ID found, skipping preload');
    return;
  }

  console.log('POS Offline: Preloading data for business', businessId);

  try {
    // Preload in parallel
    await Promise.all([
      preloadProducts(businessId, locationId),
      preloadCustomers(businessId),
      preloadSettings(businessId, locationId)
    ]);

    console.log('POS Offline: Preload complete');
  } catch (error) {
    console.error('POS Offline: Preload failed', error);
  }
}

/**
 * Get business ID from page/session
 */
function getBusinessId() {
  // Try multiple sources
  return window.Laravel?.businessId ||
         document.querySelector('meta[name="business-id"]')?.content ||
         document.body.dataset.businessId ||
         null;
}

/**
 * Get location ID from page/session
 */
function getLocationId() {
  return window.Laravel?.locationId ||
         document.querySelector('meta[name="location-id"]')?.content ||
         document.body.dataset.locationId ||
         null;
}

/**
 * Register Service Worker
 */
async function registerServiceWorker() {
  if (!('serviceWorker' in navigator)) {
    console.warn('POS Offline: Service Worker not supported');
    return;
  }

  try {
    const registration = await navigator.serviceWorker.register('/sw.js', {
      scope: '/'
    });

    console.log('POS Offline: SW registered', registration.scope);

    // Handle updates
    registration.addEventListener('updatefound', () => {
      const newWorker = registration.installing;
      newWorker.addEventListener('statechange', () => {
        if (newWorker.state === 'installed' && navigator.serviceWorker.controller) {
          // New version available
          console.log('POS Offline: New SW version available');
          showUpdateNotification();
        }
      });
    });

    // Listen for messages from SW
    navigator.serviceWorker.addEventListener('message', event => {
      handleSWMessage(event.data);
    });

    window.POSOffline.swRegistration = registration;

  } catch (error) {
    console.error('POS Offline: SW registration failed', error);
  }
}

/**
 * Show update notification
 */
function showUpdateNotification() {
  if (confirm('A new version of POS is available. Reload to update?')) {
    window.location.reload();
  }
}

/**
 * Handle messages from Service Worker
 */
function handleSWMessage(data) {
  switch (data.type) {
    case 'CACHE_API_RESPONSE':
      // Handle API response caching
      break;
    case 'TRIGGER_SYNC':
      triggerSync();
      break;
    case 'PONG':
      // Latency check
      break;
  }
}

/**
 * Cross-tab coordination using BroadcastChannel
 */
function setupCrossTabCoordination() {
  if (!('BroadcastChannel' in window)) {
    console.warn('POS Offline: BroadcastChannel not supported');
    return;
  }

  const channel = new BroadcastChannel('pos-offline');

  channel.onmessage = event => {
    const { type, data } = event.data;

    switch (type) {
      case 'SYNC_TRIGGER':
        triggerSync();
        break;
      case 'SYNC_COMPLETE':
        window.dispatchEvent(new CustomEvent('pos:sync:complete', { detail: data }));
        break;
      case 'NETWORK_CHANGE':
        // Network status changed in another tab
        window.dispatchEvent(new CustomEvent('pos:network:change', { detail: data }));
        break;
      case 'CART_UPDATE':
        // Cart updated in another tab
        window.dispatchEvent(new CustomEvent('pos:cart:update', { detail: data }));
        break;
    }
  };

  // Broadcast network changes
  onNetwork('online', () => {
    channel.postMessage({ type: 'NETWORK_CHANGE', data: { isOnline: true } });
  });

  onNetwork('offline', () => {
    channel.postMessage({ type: 'NETWORK_CHANGE', data: { isOnline: false } });
  });

  window.POSOffline.broadcastChannel = channel;
}

/**
 * Broadcast cart update to other tabs
 */
export function broadcastCartUpdate(cart) {
  if (window.POSOffline.broadcastChannel) {
    window.POSOffline.broadcastChannel.postMessage({
      type: 'CART_UPDATE',
      data: cart
    });
  }
}

/**
 * Trigger sync manually (e.g., user clicks "Sync Now")
 */
export async function manualSync() {
  return triggerSync();
}

/**
 * Get overall offline status
 */
export function getOfflineStatus() {
  return {
    initialized: window.POSOffline.initialized,
    network: getNetworkStatus(),
    sync: getSyncStatus(),
    dbSize: getDatabaseSize(),
    modules: Object.keys(window.POSOffline.modules)
  };
}

/**
 * Check if we can make a sale offline
 */
export function canSellOffline() {
  const status = getNetworkStatus();
  return window.POSOffline.initialized && (!status.isOnline || status.consecutiveFailures === 0);
}

/**
 * Enable/disable offline mode
 */
export function setOfflineMode(enabled) {
  window.POSOffline.offlineModeEnabled = enabled;

  if (enabled) {
    console.log('POS Offline: Mode enabled');
  } else {
    console.log('POS Offline: Mode disabled');
  }
}

/**
 * Cleanup on page unload
 */
window.addEventListener('beforeunload', () => {
  if (window.POSOffline.broadcastChannel) {
    window.POSOffline.broadcastChannel.close();
  }
});

// Auto-initialize if on POS page
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => {
    if (isPOSPage()) {
      initPOSOffline().catch(console.error);
    }
  });
} else if (isPOSPage()) {
  initPOSOffline().catch(console.error);
}

export default {
  init: initPOSOffline,
  manualSync,
  getStatus: getOfflineStatus,
  canSellOffline,
  setOfflineMode,
  broadcastCartUpdate
};