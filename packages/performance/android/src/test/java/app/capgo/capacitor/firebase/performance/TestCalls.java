package app.capgo.capacitor.firebase.performance;

import com.getcapacitor.JSObject;
import com.getcapacitor.PluginCall;

final class TestCalls {

    private TestCalls() {}

    static PluginCall call(JSObject data) {
        return new PluginCall(null, "FirebasePerformance", "callbackId", "method", data);
    }
}
