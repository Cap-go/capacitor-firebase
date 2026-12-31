package app.capgo.capacitor.firebase.appcheck.classes.events;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.appcheck.interfaces.Result;
import com.getcapacitor.JSObject;

public class TokenChangedEvent implements Result {

    @NonNull
    private final String token;

    public TokenChangedEvent(@NonNull String token) {
        this.token = token;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("token", token);
        return result;
    }
}
