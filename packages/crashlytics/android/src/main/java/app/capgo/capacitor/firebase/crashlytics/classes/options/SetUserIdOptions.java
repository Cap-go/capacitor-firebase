package app.capgo.capacitor.firebase.crashlytics.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.crashlytics.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class SetUserIdOptions {

    @NonNull
    private final String userId;

    public SetUserIdOptions(@NonNull PluginCall call) throws Exception {
        this.userId = SetUserIdOptions.getUserIdFromCall(call);
    }

    @NonNull
    public String getUserId() {
        return userId;
    }

    @NonNull
    private static String getUserIdFromCall(@NonNull PluginCall call) throws Exception {
        String userId = call.getString("userId");
        if (userId == null) {
            throw CustomExceptions.USER_ID_MISSING;
        }
        return userId;
    }
}
