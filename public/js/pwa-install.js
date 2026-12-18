(function () {
  if (window.matchMedia('(display-mode: standalone)').matches || navigator.standalone === true) return;
  if (document.getElementById('upos-pwa-install-banner')) return;

  var userAgent = navigator.userAgent || navigator.vendor || '';
  var isIos = /iPad|iPhone|iPod/.test(userAgent) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
  var isSafari = /Safari/.test(userAgent) && !/Chrome|CriOS|FxiOS|Edg/.test(userAgent);
  var deferredPrompt = null;

  var banner = document.createElement('aside');
  banner.id = 'upos-pwa-install-banner';
  banner.setAttribute('role', 'region');
  banner.setAttribute('aria-label', 'Install UltimatePOS');
  banner.style.cssText = 'position:fixed;z-index:99999;left:12px;right:12px;bottom:12px;max-width:460px;margin:0 auto;padding:12px 14px;background:#fff;color:#1f2937;border:1px solid #cbd5e1;border-radius:8px;box-shadow:0 8px 26px rgba(15,23,42,.2);display:flex;align-items:center;justify-content:space-between;gap:12px;font:14px/1.4 sans-serif';
  banner.innerHTML = '<span id="upos-pwa-install-message">Install UltimatePOS for quicker access</span><span style="display:flex;align-items:center;gap:8px;flex-shrink:0"><button type="button" id="upos-pwa-install-action" style="border:0;border-radius:4px;padding:8px 12px;background:#1f2937;color:#fff;font:inherit;cursor:pointer">Install</button><button type="button" id="upos-pwa-install-close" aria-label="Dismiss install suggestion" style="border:0;background:transparent;color:#334155;font:20px/1 sans-serif;cursor:pointer;padding:4px">&times;</button></span>';

  function showInstructions() {
    var message = document.getElementById('upos-pwa-install-message');
    var action = document.getElementById('upos-pwa-install-action');
    if (isIos || isSafari) {
      message.textContent = 'To install: tap Share, then choose Add to Home Screen.';
    } else if (/Android/i.test(userAgent)) {
      message.textContent = 'To install: open Chrome menu, then choose Install app or Add to Home screen.';
    } else {
      message.textContent = 'To install: open your browser menu and choose Install UltimatePOS.';
    }
    action.textContent = 'Got it';
    action.onclick = function () { banner.remove(); };
  }

  window.promptPwaInstall = function () {
    if (!deferredPrompt) return false;

    var promptEvent = deferredPrompt;
    deferredPrompt = null;
    window.offlinePosInstallPrompt = null;
    promptEvent.prompt();
    promptEvent.userChoice.catch(function () {});
    return true;
  };

  document.body.appendChild(banner);

  document.getElementById('upos-pwa-install-action').addEventListener('click', function () {
    if (!window.promptPwaInstall()) {
      showInstructions();
    }
  });

  document.getElementById('upos-pwa-install-close').addEventListener('click', function () {
    banner.remove();
  });

  window.addEventListener('beforeinstallprompt', function (event) {
    event.preventDefault();
    deferredPrompt = event;
    window.offlinePosInstallPrompt = event;
  });

  window.addEventListener('appinstalled', function () {
    banner.remove();
    deferredPrompt = null;
    window.offlinePosInstallPrompt = null;
  });

  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('/sw.js').catch(function (error) {
      console.warn('PWA: Service worker registration failed', error);
    });
  }
})();