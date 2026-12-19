// Calls the real native FirebaseAuthentication plugin through the Capacitor bridge.
// The result line is written only from the settled plugin promise, never before the call.
(function () {
  const out = document.getElementById('get-current-user-result');
  const write = text => {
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
      getCurrentUser: () =>
        capacitor.nativePromise('FirebaseAuthentication', 'getCurrentUser', {}),
    };
    try {
      const result = await plugin.getCurrentUser();
      write('getCurrentUser resolved ' + JSON.stringify(result));
    } catch (error) {
      write(
        'getCurrentUser rejected ' +
          ((error && error.code) || 'NO_CODE') +
          ' ' +
          ((error && error.message) || String(error)),
      );
    }
  };
  run();
})();

// Android runtime checks for app-check, messaging, performance and authentication error codes.
// Every line is written only from a settled native promise, with the resolved value or the error code and message.
(function () {
  const results = document.getElementById('android-results');
  const capacitor = window.Capacitor;
  const write = text => {
    const line = document.createElement('p');
    line.textContent = text;
    results.appendChild(line);
    console.log('[maestro] ' + text);
  };
  const call = async (label, plugin, method, options) => {
    try {
      const result = await capacitor.nativePromise(
        plugin,
        method,
        options || {},
      );
      write(
        label +
          ' resolved ' +
          JSON.stringify(result === undefined ? null : result),
      );
      return result;
    } catch (error) {
      write(
        label +
          ' rejected ' +
          ((error && error.code) || 'NO_CODE') +
          ' ' +
          ((error && error.message) || String(error)),
      );
      return undefined;
    }
  };
  const on = (id, run) => {
    const button = document.getElementById(id);
    if (button) {
      button.addEventListener('click', () => {
        results.replaceChildren();
        run();
      });
    }
  };
  on('run-appcheck', async () => {
    await call('appcheck.initialize', 'FirebaseAppCheck', 'initialize', {
      debugToken: true,
    });
    const token = await call(
      'appcheck.getToken',
      'FirebaseAppCheck',
      'getToken',
      { forceRefresh: false },
    );
    write('appcheck.done' + (token ? ' token' : ' no-token'));
  });
  on('run-messaging', async () => {
    await call(
      'messaging.checkPermissions',
      'FirebaseMessaging',
      'checkPermissions',
    );
    await call(
      'messaging.createChannel',
      'FirebaseMessaging',
      'createChannel',
      {
        id: 'maestro',
        name: 'Maestro',
        description: 'Maestro e2e channel',
        importance: 4,
      },
    );
    const channels = await call(
      'messaging.listChannels',
      'FirebaseMessaging',
      'listChannels',
    );
    const found = !!(
      channels &&
      channels.channels &&
      channels.channels.some(c => c.id === 'maestro' && c.importance === 4)
    );
    write('messaging.channelFound ' + found);
    await call(
      'messaging.subscribeToTopic.missing',
      'FirebaseMessaging',
      'subscribeToTopic',
      {},
    );
    write('messaging.done');
  });
  on('run-performance', async () => {
    await call('performance.startTrace', 'FirebasePerformance', 'startTrace', {
      traceName: 'maestro_trace',
    });
    await call('performance.putMetric', 'FirebasePerformance', 'putMetric', {
      traceName: 'maestro_trace',
      metricName: 'items',
      num: 3000000000,
    });
    await call('performance.getMetric', 'FirebasePerformance', 'getMetric', {
      traceName: 'maestro_trace',
      metricName: 'items',
    });
    await call(
      'performance.putMetric.missingNum',
      'FirebasePerformance',
      'putMetric',
      {
        traceName: 'maestro_trace',
        metricName: 'items',
      },
    );
    await call('performance.stopTrace', 'FirebasePerformance', 'stopTrace', {
      traceName: 'maestro_trace',
    });
    await call(
      'performance.stopTrace.again',
      'FirebasePerformance',
      'stopTrace',
      { traceName: 'maestro_trace' },
    );
    write('performance.done');
  });
  on('run-auth-network', async () => {
    // Maestro turns airplane mode on before this button, so the SDK raises FirebaseNetworkException.
    await call(
      'auth.signIn.offline',
      'FirebaseAuthentication',
      'signInWithEmailAndPassword',
      {
        email: 'nobody@example.com',
        password: 'wrong-password',
      },
    );
    write('auth.network.done');
  });
  let authErrorsRun = false;
  on('run-auth-errors', async () => {
    if (authErrorsRun) {
      location.reload();
      return;
    }
    // The placeholder project has no valid API key, so the real backend answers with a generic internal error.
    for (let attempt = 0; attempt < 5; attempt++) {
      if (attempt > 0) {
        await new Promise(r => setTimeout(r, 2500));
        results.replaceChildren();
      }
      await call(
        'auth.signIn.placeholderKey',
        'FirebaseAuthentication',
        'signInWithEmailAndPassword',
        {
          email: 'nobody@example.com',
          password: 'wrong-password',
        },
      );
      const placeholderLine = [...results.querySelectorAll('p')]
        .map(p => p.textContent)
        .find(t => t.startsWith('auth.signIn.placeholderKey'));
      if (placeholderLine && placeholderLine.includes('API key not valid'))
        break;
    }
    // Local Firebase Auth emulator (demo-capgo-maestro) started by scripts/run-android-maestro-firebase.sh.
    await call(
      'auth.useEmulator.9099',
      'FirebaseAuthentication',
      'useEmulator',
      { host: '10.0.2.2', port: 9099 },
    );
    await call(
      'auth.signIn.badCredential',
      'FirebaseAuthentication',
      'signInWithEmailAndPassword',
      {
        email: 'nobody@example.com',
        password: 'wrong-password',
      },
    );
    write('auth.done');
    authErrorsRun = true;
  });
})();
