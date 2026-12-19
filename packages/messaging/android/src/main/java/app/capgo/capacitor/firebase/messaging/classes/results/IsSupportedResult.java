package app.capgo.capacitor.firebase.messaging.classes.results;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.interfaces.Result;
import com.getcapacitor.JSObject;

public class IsSupportedResult implements Result {

    private final boolean isSupported;

    public IsSupportedResult(boolean isSupported) {
        this.isSupported = isSupported;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("isSupported", isSupported);
        return result;
    }
}
