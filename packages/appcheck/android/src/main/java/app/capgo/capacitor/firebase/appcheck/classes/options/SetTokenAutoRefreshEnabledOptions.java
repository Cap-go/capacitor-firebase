package app.capgo.capacitor.firebase.appcheck.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.appcheck.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class SetTokenAutoRefreshEnabledOptions {

    private final boolean enabled;

    public SetTokenAutoRefreshEnabledOptions(@NonNull PluginCall call) throws Exception {
        this.enabled = SetTokenAutoRefreshEnabledOptions.getEnabledFromCall(call);
    }

    public boolean getEnabled() {
        return enabled;
    }

    private static boolean getEnabledFromCall(@NonNull PluginCall call) throws Exception {
        Boolean enabled = call.getBoolean("enabled");
        if (enabled == null) {
            throw CustomExceptions.ENABLED_MISSING;
        }
        return enabled;
    }
}
