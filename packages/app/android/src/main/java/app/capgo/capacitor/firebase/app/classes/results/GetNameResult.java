package app.capgo.capacitor.firebase.app.classes.results;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.app.interfaces.Result;
import com.getcapacitor.JSObject;

public class GetNameResult implements Result {

    @NonNull
    private final String name;

    public GetNameResult(@NonNull String name) {
        this.name = name;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("name", name);
        return result;
    }
}
