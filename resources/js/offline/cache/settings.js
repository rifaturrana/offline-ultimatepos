/**
 * Settings Cache for UltimatePOS Offline Mode
 * Caches business settings, tax rates, payment types, price groups, etc.
 */

import {
  saveBusinessSettings, getBusinessSettings,
  saveTaxRates, getTaxRates,
  savePaymentTypes, getPaymentTypes,
  saveSellingPriceGroups, getSellingPriceGroups
} from '../db.js';
import { on as onNetwork } from '../network.js';

const listeners = new Map();

function emit(event, data) {
  window.dispatchEvent(new CustomEvent(`pos:settings:${event}`, { detail: data }));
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
 * Initialize settings cache
 */
export async function initSettingsCache() {
  console.log('Settings Cache: Initializing...');
  return {
    getPOSettings,
    getTaxRates: getCachedTaxRates,
    getPaymentTypes: getCachedPaymentTypes,
    getSellingPriceGroups: getCachedSellingPriceGroups,
    getInvoiceSchemes,
    getInvoiceLayouts
  };
}

/**
 * Preload all settings for business/location
 */
export async function preloadSettings(businessId, locationId) {
  console.log('Settings Cache: Preloading settings...', businessId, locationId);

  try {
    // Fetch all settings in parallel
    const [
      posSettings,
      taxRates,
      paymentTypes,
      priceGroups,
      invoiceSchemes,
      invoiceLayouts
    ] = await Promise.all([
      fetchPOSettings(businessId),
      fetchTaxRates(businessId),
      fetchPaymentTypes(businessId, locationId),
      fetchSellingPriceGroups(businessId),
      fetchInvoiceSchemes(businessId),
      fetchInvoiceLayouts(businessId)
    ]);

    // Cache all
    await Promise.all([
      saveBusinessSettings(posSettings, businessId),
      saveTaxRates(taxRates, businessId),
      savePaymentTypes(paymentTypes, businessId, locationId),
      saveSellingPriceGroups(priceGroups, businessId)
    ]);

    console.log('Settings Cache: Preload complete');
    emit('preloaded', { businessId, locationId });

  } catch (error) {
    console.error('Settings Cache: Preload failed', error);
    emit('preload_failed', { error: error.message });
  }
}

/**
 * Get POS settings (with offline fallback)
 */
export async function getPOSettings(businessId) {
  // Try cache first
  let settings = await getBusinessSettings(businessId);

  if (!settings && !isOfflineMode()) {
    settings = await fetchPOSettings(businessId);
    if (settings) await saveBusinessSettings(settings, businessId);
  }

  return settings || getDefaultPOSettings();
}

/**
 * Fetch POS settings from server
 */
async function fetchPOSettings(businessId) {
  try {
    const response = await fetch(`/business/settings?business_id=${businessId}`, {
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      credentials: 'same-origin'
    });
    if (response.ok) return response.json();
  } catch (e) {
    console.warn('Settings Cache: Failed to fetch POS settings', e);
  }
  return null;
}

/**
 * Get tax rates from cache
 */
export async function getCachedTaxRates(businessId) {
  let rates = await getTaxRates(businessId);

  if ((!rates || rates.length === 0) && !isOfflineMode()) {
    rates = await fetchTaxRates(businessId);
    if (rates?.length) await saveTaxRates(rates, businessId);
  }

  return rates || [];
}

/**
 * Fetch tax rates from server
 */
async function fetchTaxRates(businessId) {
  try {
    const response = await fetch(`/tax-rate/list?business_id=${businessId}`, {
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      credentials: 'same-origin'
    });
    if (response.ok) return response.json();
  } catch (e) {
    console.warn('Settings Cache: Failed to fetch tax rates', e);
  }
  return [];
}

/**
 * Get payment types from cache
 */
export async function getCachedPaymentTypes(businessId, locationId) {
  let types = await getPaymentTypes(businessId, locationId);

  if ((!types || types.length === 0) && !isOfflineMode()) {
    types = await fetchPaymentTypes(businessId, locationId);
    if (types?.length) await savePaymentTypes(types, businessId, locationId);
  }

  return types || getDefaultPaymentTypes();
}

/**
 * Fetch payment types from server
 */
async function fetchPaymentTypes(businessId, locationId) {
  try {
    const response = await fetch(`/payment-types?business_id=${businessId}&location_id=${locationId}`, {
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      credentials: 'same-origin'
    });
    if (response.ok) return response.json();
  } catch (e) {
    console.warn('Settings Cache: Failed to fetch payment types', e);
  }
  return [];
}

/**
 * Get selling price groups from cache
 */
export async function getCachedSellingPriceGroups(businessId) {
  let groups = await getSellingPriceGroups(businessId);

  if ((!groups || groups.length === 0) && !isOfflineMode()) {
    groups = await fetchSellingPriceGroups(businessId);
    if (groups?.length) await saveSellingPriceGroups(groups, businessId);
  }

  return groups || [];
}

/**
 * Fetch selling price groups from server
 */
async function fetchSellingPriceGroups(businessId) {
  try {
    const response = await fetch(`/selling-price-group/list?business_id=${businessId}`, {
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      credentials: 'same-origin'
    });
    if (response.ok) return response.json();
  } catch (e) {
    console.warn('Settings Cache: Failed to fetch price groups', e);
  }
  return [];
}

/**
 * Get invoice schemes
 */
export async function getInvoiceSchemes(businessId) {
  if (isOfflineMode()) return [];

  try {
    const response = await fetch(`/invoice-scheme/list?business_id=${businessId}`, {
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      credentials: 'same-origin'
    });
    if (response.ok) return response.json();
  } catch (e) {
    console.warn('Settings Cache: Failed to fetch invoice schemes', e);
  }
  return [];
}

/**
 * Get invoice layouts
 */
export async function getInvoiceLayouts(businessId) {
  if (isOfflineMode()) return [];

  try {
    const response = await fetch(`/invoice-layout/list?business_id=${businessId}`, {
      headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
      credentials: 'same-origin'
    });
    if (response.ok) return response.json();
  } catch (e) {
    console.warn('Settings Cache: Failed to fetch invoice layouts', e);
  }
  return [];
}

/**
 * Default POS settings (fallback)
 */
function getDefaultPOSettings() {
  return {
    disable_discount: 0,
    disable_suspend: 0,
    disable_recurring_invoice: 0,
    amount_rounding_method: 1,
    allow_overselling: 1,
    show_pricing_on_product_sugesstion: 1,
    hide_product_suggestion: 0,
    print_on_suspend: 0
  };
}

/**
 * Default payment types
 */
function getDefaultPaymentTypes() {
  return [
    { id: 'cash', name: 'Cash', is_default: 1 },
    { id: 'card', name: 'Card', is_default: 0 },
    { id: 'cheque', name: 'Cheque', is_default: 0 },
    { id: 'bank_transfer', name: 'Bank Transfer', is_default: 0 },
    { id: 'mobile_money', name: 'Mobile Money', is_default: 0 }
  ];
}

export default {
  init: initSettingsCache,
  preload: preloadSettings,
  getPOSettings,
  getTaxRates: getCachedTaxRates,
  getPaymentTypes: getCachedPaymentTypes,
  getSellingPriceGroups: getCachedSellingPriceGroups,
  getInvoiceSchemes,
  getInvoiceLayouts,
  on
};