/**
 * Customer Cache for UltimatePOS Offline Mode
 * Handles customer search and caching
 */

import { searchCustomers, saveCustomers } from '../db.js';
import { on as onNetwork } from '../network.js';

let cachedCustomers = [];
let isPreloading = false;

const listeners = new Map();

function emit(event, data) {
  window.dispatchEvent(new CustomEvent(`pos:customers:${event}`, { detail: data }));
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
 * Initialize customer cache
 */
export async function initCustomerCache() {
  console.log('Customer Cache: Initializing...');
  return { searchCustomers: searchCustomersLocal };
}

/**
 * Preload customers for a business
 */
export async function preloadCustomers(businessId) {
  if (isPreloading) return;

  isPreloading = true;
  console.log('Customer Cache: Preloading customers...', businessId);

  try {
    const url = `/contacts/customers`;
    const response = await fetch(url, {
      headers: {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest'
      },
      credentials: 'same-origin'
    });

    if (!response.ok) throw new Error(`HTTP ${response.status}`);

    const data = await response.json();
    const customers = Array.isArray(data) ? data : (data.data || data.customers || []);

    if (customers.length > 0) {
      await saveCustomers(customers, businessId);
      cachedCustomers = customers;
      console.log(`Customer Cache: Cached ${customers.length} customers`);
      emit('preloaded', { count: customers.length });
    }

  } catch (error) {
    console.error('Customer Cache: Preload failed', error);
    emit('preload_failed', { error: error.message });
  } finally {
    isPreloading = false;
  }
}

/**
 * Search customers locally
 */
export async function searchCustomersLocal(query, businessId) {
  if (!query || query.length < 1) return [];

  let results = await searchCustomers(query, businessId);

  // If no results and online, try server
  if (results.length === 0 && !isOfflineMode()) {
    try {
      const url = `/contacts/customers?q=${encodeURIComponent(query)}`;
      const response = await fetch(url, {
        headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
        credentials: 'same-origin'
      });

      if (response.ok) {
        const data = await response.json();
        const customers = Array.isArray(data) ? data : (data.data || data.customers || []);
        if (customers.length > 0) {
          await saveCustomers(customers, businessId);
          results = customers;
        }
      }
    } catch (e) {
      console.warn('Customer Cache: Server search failed', e);
    }
  }

  emit('search', { query, count: results.length });
  return results;
}

/**
 * Get walk-in customer (default for POS)
 */
export async function getWalkInCustomer(businessId) {
  const customers = await searchCustomersLocal('', businessId);
  return customers.find(c => c.is_walk_in_customer || c.name?.toLowerCase().includes('walk')) || customers[0];
}

export function getCacheStatus() {
  return { cachedCount: cachedCustomers.length, isPreloading };
}

export async function clearCustomerCache() {
  const { clear } = await import('../db.js');
  await clear('customers');
  cachedCustomers = [];
}

export default {
  init: initCustomerCache,
  preload: preloadCustomers,
  search: searchCustomersLocal,
  getWalkInCustomer,
  getCacheStatus,
  clearCache: clearCustomerCache,
  on
};