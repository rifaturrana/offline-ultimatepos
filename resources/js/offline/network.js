/**
 * Network Detection & Heartbeat for UltimatePOS Offline Mode
 * Handles online/offline detection, heartbeat polling, and status events
 */

import { getSyncMetadata, setSyncMetadata } from './db.js';

// Configuration
const HEARTBEAT_INTERVAL = 30000; // 30 seconds
const HEARTBEAT_TIMEOUT = 10000;  // 10 seconds
const MAX_CONSECUTIVE_FAILURES = 3;

// State
let isOnline = navigator.onLine;
let heartbeatTimer = null;
let consecutiveFailures = 0;
let lastHeartbeatTime = null;
let lastOnlineTime = null;
let lastOfflineTime = null;
let serverTimeOffset = 0; // Difference between server and client time

// Event listeners
const listeners = new Map();

/**
 * Emit custom event
 */
function emit(event, data = {}) {
  // Custom event for app-level listeners
  window.dispatchEvent(new CustomEvent(`pos:network:${event}`, { detail: data }));

  // Local listeners
  if (listeners.has(event)) {
    listeners.get(event).forEach(cb => cb(data));
  }
}

/**
 * Subscribe to network events
 * @param {string} event - Event name: 'online', 'offline', 'syncing', 'heartbeat'
 * @param {Function} callback
 * @returns {Function} Unsubscribe function
 */
export function on(event, callback) {
  if (!listeners.has(event)) {
    listeners.set(event, new Set());
  }
  listeners.get(event).add(callback);

  // Return unsubscribe function
  return () => {
    if (listeners.has(event)) {
      listeners.get(event).delete(callback);
    }
  };
}

/**
 * Get current network status
 */
export function getNetworkStatus() {
  return {
    isOnline,
    lastHeartbeatTime,
    lastOnlineTime,
    lastOfflineTime,
    consecutiveFailures,
    serverTimeOffset
  };
}

/**
 * Check if we're in offline mode
 */
export function isOfflineMode() {
  return !isOnline;
}

/**
 * Get server time (adjusted for offset)
 */
export function getServerTime() {
  return new Date(Date.now() + serverTimeOffset);
}

/**
 * Perform heartbeat check
 */
async function performHeartbeat() {
  if (!navigator.onLine) {
    handleHeartbeatFailure('Network offline');
    return;
  }

  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), HEARTBEAT_TIMEOUT);

    const response = await fetch('/api/v1/offline-sync/heartbeat', {
      method: 'GET',
      headers: {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest'
      },
      signal: controller.signal,
      credentials: 'same-origin'
    });

    clearTimeout(timeoutId);

    if (response.ok) {
      const data = await response.json();
      handleHeartbeatSuccess(data);
    } else {
      handleHeartbeatFailure(`HTTP ${response.status}`);
    }
  } catch (error) {
    if (error.name === 'AbortError') {
      handleHeartbeatFailure('Timeout');
    } else {
      handleHeartbeatFailure(error.message);
    }
  }
}

/**
 * Handle successful heartbeat
 */
function handleHeartbeatSuccess(data) {
  consecutiveFailures = 0;
  lastHeartbeatTime = new Date().toISOString();

  // Calculate server time offset
  if (data.server_time) {
    const serverTime = new Date(data.server_time).getTime();
    const clientTime = Date.now();
    serverTimeOffset = serverTime - clientTime;
  }

  // If we were offline, we're now online
  if (!isOnline) {
    isOnline = true;
    lastOnlineTime = new Date().toISOString();
    console.log('Network: Back online');
    emit('online', { serverTime: data.server_time });
  }

  // Store last successful sync time
  setSyncMetadata('last_heartbeat', lastHeartbeatTime).catch(console.error);
}

/**
 * Handle failed heartbeat
 */
function handleHeartbeatFailure(reason) {
  consecutiveFailures++;
  console.warn(`Network: Heartbeat failed (${consecutiveFailures}/${MAX_CONSECUTIVE_FAILURES}): ${reason}`);

  if (consecutiveFailures >= MAX_CONSECUTIVE_FAILURES && isOnline) {
    isOnline = false;
    lastOfflineTime = new Date().toISOString();
    console.log('Network: Gone offline');
    emit('offline', { reason, consecutiveFailures });
  }

  emit('heartbeat_failed', { reason, consecutiveFailures });
}

/**
 * Start heartbeat polling
 */
export function startHeartbeat() {
  if (heartbeatTimer) {
    clearInterval(heartbeatTimer);
  }

  // Initial check
  performHeartbeat();

  // Poll at interval
  heartbeatTimer = setInterval(performHeartbeat, HEARTBEAT_INTERVAL);

  console.log('Network: Heartbeat started');
}

/**
 * Stop heartbeat polling
 */
export function stopHeartbeat() {
  if (heartbeatTimer) {
    clearInterval(heartbeatTimer);
    heartbeatTimer = null;
    console.log('Network: Heartbeat stopped');
  }
}

/**
 * Force a heartbeat check (e.g., when user clicks "Retry")
 */
export async function forceHeartbeat() {
  await performHeartbeat();
  return getNetworkStatus();
}

/**
 * Initialize network detection
 */
export function initNetworkDetection() {
  // Listen to browser online/offline events
  window.addEventListener('online', () => {
    console.log('Network: Browser online event');
    consecutiveFailures = 0;
    if (!isOnline) {
      isOnline = true;
      lastOnlineTime = new Date().toISOString();
      emit('online', { source: 'browser' });
    }
    // Immediate heartbeat
    performHeartbeat();
  });

  window.addEventListener('offline', () => {
    console.log('Network: Browser offline event');
    if (isOnline) {
      isOnline = false;
      lastOfflineTime = new Date().toISOString();
      emit('offline', { source: 'browser' });
    }
  });

  // Listen for visibility change to check when tab becomes active
  document.addEventListener('visibilitychange', () => {
    if (!document.hidden && isOnline) {
      // Tab became visible, do a quick heartbeat
      performHeartbeat();
    }
  });

  // Load last known status from metadata
  getSyncMetadata('last_heartbeat').then(last => {
    if (last?.value) {
      lastHeartbeatTime = last.value;
    }
  });

  // Start heartbeat
  startHeartbeat();

  console.log('Network: Detection initialized');
}

/**
 * Cleanup on page unload
 */
if (typeof window !== 'undefined') {
  window.addEventListener('beforeunload', () => {
    stopHeartbeat();
  });
}

export default {
  on,
  getNetworkStatus,
  isOfflineMode,
  getServerTime,
  startHeartbeat,
  stopHeartbeat,
  forceHeartbeat,
  initNetworkDetection
};