package app.capgo.capacitor.firebase.appcheck;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import app.capgo.capacitor.firebase.appcheck.classes.CustomException;
import app.capgo.capacitor.firebase.appcheck.classes.events.TokenChangedEvent;
import app.capgo.capacitor.firebase.appcheck.classes.options.GetTokenOptions;
import app.capgo.capacitor.firebase.appcheck.classes.options.InitializeOptions;
import app.capgo.capacitor.firebase.appcheck.classes.options.SetTokenAutoRefreshEnabledOptions;
import app.capgo.capacitor.firebase.appcheck.classes.results.GetTokenResult;
import app.capgo.capacitor.firebase.appcheck.interfaces.EmptyResultCallback;
import app.capgo.capacitor.firebase.appcheck.interfaces.NonEmptyResultCallback;
import app.capgo.capacitor.firebase.appcheck.interfaces.Result;
import com.getcapacitor.JSObject;
import com.getcapacitor.Logger;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "FirebaseAppCheck")
public class FirebaseAppCheckPlugin extends Plugin {

    private final String pluginVersion = "8.7.0";

    public static final String EVENT_TOKEN_CHANGED = "tokenChanged";
    public static final String TAG = "FirebaseAppCheck";

    private final FirebaseAppCheck implementation = new FirebaseAppCheck(this);

    @PluginMethod
    public void getToken(PluginCall call) {
        try {
            GetTokenOptions options = new GetTokenOptions(call);
            NonEmptyResultCallback<GetTokenResult> callback = new NonEmptyResultCallback<>() {
                @Override
                public void success(@NonNull GetTokenResult result) {
                    resolveCall(call, result);
                }

                @Override
                public void error(@NonNull Exception exception) {
                    rejectCall(call, exception);
                }
            };

            implementation.getToken(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void initialize(PluginCall call) {
        try {
            InitializeOptions options = new InitializeOptions(call);
            EmptyResultCallback callback = new EmptyResultCallback() {
                @Override
                public void success() {
                    resolveCall(call);
                }

                @Override
                public void error(@NonNull Exception exception) {
                    rejectCall(call, exception);
                }
            };

            implementation.initialize(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    public void notifyTokenChangedListeners(@NonNull TokenChangedEvent event) {
        notifyListeners(EVENT_TOKEN_CHANGED, event.toJSObject(), true);
    }

    @PluginMethod
    public void setTokenAutoRefreshEnabled(PluginCall call) {
        try {
            SetTokenAutoRefreshEnabledOptions options = new SetTokenAutoRefreshEnabledOptions(call);
            EmptyResultCallback callback = new EmptyResultCallback() {
                @Override
                public void success() {
                    resolveCall(call);
                }

                @Override
                public void error(@NonNull Exception exception) {
                    rejectCall(call, exception);
                }
            };

            implementation.setTokenAutoRefreshEnabled(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @Override
    protected void handleOnDestroy() {
        implementation.destroy();
        super.handleOnDestroy();
    }

    private void rejectCall(@NonNull PluginCall call, @NonNull Exception exception) {
        String message = exception.getMessage();
        Logger.error(TAG, message, exception);
        String code = exception instanceof CustomException ? ((CustomException) exception).getCode() : null;
        if (code == null) {
            call.reject(message);
        } else {
            call.reject(message, code);
        }
    }

    private void resolveCall(@NonNull PluginCall call) {
        call.resolve();
    }

    private void resolveCall(@NonNull PluginCall call, @Nullable Result result) {
        if (result == null) {
            call.resolve();
        } else {
            call.resolve(result.toJSObject());
        }
    }

    @PluginMethod
    public void getPluginVersion(final PluginCall call) {
        try {
            final JSObject ret = new JSObject();
            ret.put("version", this.pluginVersion);
            call.resolve(ret);
        } catch (final Exception e) {
            call.reject("Could not get plugin version", e);
        }
    }
}
