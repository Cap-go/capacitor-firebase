package app.capgo.capacitor.firebase.messaging.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class DeleteChannelOptions {

    @NonNull
    private final String id;

    public DeleteChannelOptions(@NonNull PluginCall call) throws Exception {
        this.id = DeleteChannelOptions.getIdFromCall(call);
    }

    @NonNull
    public String getId() {
        return id;
    }

    @NonNull
    private static String getIdFromCall(@NonNull PluginCall call) throws Exception {
        String id = call.getString("id");
        if (id == null) {
            throw CustomExceptions.ID_MISSING;
        }
        return id;
    }
}
