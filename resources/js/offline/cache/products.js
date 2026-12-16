/**
 * Product Cache for UltimatePOS Offline Mode
 * Handles product search, caching, and local stock tracking
 */

import { searchProducts, getProductByVariationId, saveProducts } from '../db.js';
import { on as onNetwork } from '../network.js';

// State
let cachedProducts = [];
let isPreloading = false;
let lastPreloadTime = null;

// Event listeners
const listeners = new Map();

function emit(event, data) {
  window.dispatchEvent(new CustomEvent(`pos:products:${event}`, { detail: data }));
  if (listeners.has(event)) {
    listeners.get(event).forEach(cb => cb(data));
  }
}

export function on(event, callback) {
  if (!listeners.has(event)) {
    listeners.set(event, new Set());
  }
  listeners.get(event).add(callback);
  return () => listeners.get(event)?.delete(callback);
}

/**
 * Initialize product cache
 */
export async function initProductCache() {
  console.log('Product Cache: Initializing...');

  // Listen for network online to refresh cache
  onNetwork('online', () => {
    // Could trigger background refresh here
  });

  return { searchProducts: searchProductsLocal, getProductRow: getProductRowLocal };
}

/**
 * Preload products for a business/location
 */
export async function preloadProducts(businessId, locationId) {
  if (isPreloading) {
    console.log('Product Cache: Preload already in progress');
    return;
  }

  isPreloading = true;
  console.log('Product Cache: Preloading products...', businessId, locationId);

  try {
    // Fetch from server
    const url = `/products/list?location_id=${locationId}&auto_add_single=false&check_qty=true`;
    const response = await fetch(url, {
      headers: {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest'
      },
      credentials: 'same-origin'
    });

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const data = await response.json();

    // Handle both array and paginated response
    const products = Array.isArray(data) ? data : (data.data || data.products || []);

    if (products.length > 0) {
      await saveProducts(products, businessId, locationId);
      cachedProducts = products;
      lastPreloadTime = new Date().toISOString();
      console.log(`Product Cache: Cached ${products.length} products`);
      emit('preloaded', { count: products.length });
    }

  } catch (error) {
    console.error('Product Cache: Preload failed', error);
    emit('preload_failed', { error: error.message });
  } finally {
    isPreloading = false;
  }
}

/**
 * Search products locally
 */
export async function searchProductsLocal(query, businessId, locationId = null) {
  if (!query || query.length < 2) return [];

  // First try IndexedDB
  let results = await searchProducts(query, businessId, locationId);

  // If no results and online, try server
  if (results.length === 0 && !isOfflineMode()) {
    try {
      const url = `/products/list?location_id=${locationId}&term=${encodeURIComponent(query)}&auto_add_single=false`;
      const response = await fetch(url, {
        headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });

      if (response.ok) {
        const data = await response.json();
        const products = Array.isArray(data) ? data : (data.data || data.products || []);
        if (products.length > 0) {
          await saveProducts(products, businessId, locationId);
          results = products;
        }
      }
    } catch (e) {
      console.warn('Product Cache: Server search failed', e);
    }
  }

  emit('search', { query, count: results.length });
  return results;
}

/**
 * Get product row for POS (local version of getPosProductRow)
 */
export async function getProductRowLocal(variationId, locationId, quantity = 1, businessId) {
  // Try cache first
  let product = await getProductByVariationId(variationId, businessId);

  // If not in cache and online, fetch from server
  if (!product && !isOfflineMode()) {
    try {
      const url = `/pos/get-product-row/${variationId}/${locationId}?quantity=${quantity}`;
      const response = await fetch(url, {
        headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });

      if (response.ok) {
        product = await response.json();
        // Cache it
        if (product.success && product.row_data) {
          await saveProducts([product.row_data], businessId, locationId);
        }
      }
    } catch (e) {
      console.warn('Product Cache: Server getProductRow failed', e);
    }
  }

  return product;
}

/**
 * Get cached product by variation ID
 */
export async function getCachedProduct(variationId, businessId) {
  return getProductByVariationId(variationId, businessId);
}

/**
 * Update local stock after sale
 */
export async function updateLocalStock(variationId, quantitySold, businessId) {
  const product = await getProductByVariationId(variationId, businessId);
  if (product && product.qty_available !== undefined) {
    product.qty_available = Math.max(0, (product.qty_available || 0) - quantitySold);
    product.updated_at = new Date().toISOString();
    // Update in IndexedDB
    const { put } = await import('../db.js');
    await put('products', product);
    emit('stock_updated', { variationId, newQty: product.qty_available });
  }
}

/**
 * Check if product is available locally
 */
export async function isProductAvailable(variationId, businessId, quantity = 1, allowOversell = false) {
  const product = await getProductByVariationId(variationId, businessId);

  if (!product) return { available: false, reason: 'not_found' };

  if (!product.enable_stock) return { available: true };

  const available = product.qty_available || 0;
  if (available >= quantity || allowOversell) {
    return { available: true, qty: available };
  }

  return { available: false, reason: 'out_of_stock', qty: available };
}

/**
 * Get cache status
 */
export function getCacheStatus() {
  return {
    cachedCount: cachedProducts.length,
    lastPreloadTime,
    isPreloading
  };
}

/**
 * Clear product cache
 */
export async function clearProductCache() {
  const { clear } = await import('../db.js');
  await clear('products');
  cachedProducts = [];
  lastPreloadTime = null;
  emit('cleared');
}

export default {
  init: initProductCache,
  preload: preloadProducts,
  search: searchProductsLocal,
  getProductRow: getProductRowLocal,
  getCachedProduct,
  updateLocalStock,
  isProductAvailable,
  getCacheStatus,
  clearCache: clearProductCache,
  on
};