package app.capgo.capacitor.firebase.messaging.classes.events;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.interfaces.Result;
import com.getcapacitor.JSObject;

public class TokenReceivedEvent implements Result {

    @NonNull
    private final String token;

    public TokenReceivedEvent(@NonNull String token) {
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
