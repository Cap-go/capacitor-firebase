// Calls the real native FirebaseAuthentication plugin through the Capacitor bridge.
// The result line is written only from the settled plugin promise, never before the call.
(function () {
  const out = document.getElementById('get-current-user-result');
  const write = (text) => {
    out.textContent = text;
    console.log('[maestro] ' + text);
  };
  const run = async () => {
    const capacitor = window.Capacitor;
    // nativePromise is the native bridge entry point that @capacitor/core uses for plugin calls.
    if (!capacitor || typeof capacitor.nativePromise !== 'function') {
      write('getCurrentUser rejected NO_BRIDGE');
      return;
    }
    const plugin = {
      getCurrentUser: () => capacitor.nativePromise('FirebaseAuthentication', 'getCurrentUser', {}),
    };
    try {
      const result = await plugin.getCurrentUser();
      write('getCurrentUser resolved ' + JSON.stringify(result));
    } catch (error) {
      write('getCurrentUser rejected ' + ((error && error.code) || 'NO_CODE') + ' ' + ((error && error.message) || String(error)));
    }
  };
  run();
})();
