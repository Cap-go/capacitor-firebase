package app.capgo.capacitor.firebase.storage.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.storage.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class GetMetadataOptions {

    @NonNull
    private final String path;

    public GetMetadataOptions(@NonNull PluginCall call) throws Exception {
        this.path = GetMetadataOptions.getPathFromCall(call);
    }

    @NonNull
    public String getPath() {
        return path;
    }

    @NonNull
    private static String getPathFromCall(@NonNull PluginCall call) throws Exception {
        String path = call.getString("path");
        if (path == null) {
            throw CustomExceptions.PATH_MISSING;
        }
        return path;
    }
}
