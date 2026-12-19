package app.capgo.capacitor.firebase.performance.classes.results;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.performance.interfaces.Result;
import com.getcapacitor.JSObject;

public class GetMetricResult implements Result {

    private final long value;

    public GetMetricResult(long value) {
        this.value = value;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("value", value);
        return result;
    }
}
