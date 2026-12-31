package app.capgo.capacitor.firebase.messaging;

import com.getcapacitor.JSObject;
import com.getcapacitor.PluginCall;

final class TestCalls {

    private TestCalls() {}

    static PluginCall call(JSObject data) {
        return new PluginCall(null, "FirebaseMessaging", "callbackId", "method", data);
    }

    static PluginCall call() {
        return call(new JSObject());
    }
}
