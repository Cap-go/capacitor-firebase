package app.capgo.capacitor.firebase.messaging.classes.results;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.interfaces.Result;
import com.getcapacitor.JSObject;

public class PermissionStatusResult implements Result {

    @NonNull
    private final String receive;

    public PermissionStatusResult(@NonNull String receive) {
        this.receive = receive;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("receive", receive);
        return result;
    }
}
