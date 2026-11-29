package app.capgo.capacitor.firebase.storage.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.storage.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class GetDownloadUrlOptions {

    @NonNull
    private final String path;

    public GetDownloadUrlOptions(@NonNull PluginCall call) throws Exception {
        this.path = GetDownloadUrlOptions.getPathFromCall(call);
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
