package app.capgo.capacitor.firebase.crashlytics.classes.results;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.crashlytics.interfaces.Result;
import com.getcapacitor.JSObject;

public class DidCrashOnPreviousExecutionResult implements Result {

    private final boolean crashed;

    public DidCrashOnPreviousExecutionResult(boolean crashed) {
        this.crashed = crashed;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject result = new JSObject();
        result.put("crashed", crashed);
        return result;
    }
}
