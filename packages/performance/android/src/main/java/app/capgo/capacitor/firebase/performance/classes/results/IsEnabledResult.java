package app.capgo.capacitor.firebase.performance.classes.results;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.performance.interfaces.Result;
import com.getcapacitor.JSObject;

public class IsEnabledResult implements Result {

    private final boolean enabled;

    public IsEnabledResult(boolean enabled) {
        this.enabled = enabled;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("enabled", enabled);
        return result;
    }
}
