package app.capgo.capacitor.firebase.performance.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.performance.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class GetAttributesOptions {

    @NonNull
    private final String traceName;

    public GetAttributesOptions(@NonNull PluginCall call) throws Exception {
        this.traceName = GetAttributesOptions.getTraceNameFromCall(call);
    }

    @NonNull
    public String getTraceName() {
        return traceName;
    }

    @NonNull
    private static String getTraceNameFromCall(@NonNull PluginCall call) throws Exception {
        String traceName = call.getString("traceName");
        if (traceName == null) {
            throw CustomExceptions.TRACE_NAME_MISSING;
        }
        return traceName;
    }
}
