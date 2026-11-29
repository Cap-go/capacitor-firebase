package app.capgo.capacitor.firebase.crashlytics;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import app.capgo.capacitor.firebase.crashlytics.classes.CustomException;
import app.capgo.capacitor.firebase.crashlytics.classes.options.CrashOptions;
import app.capgo.capacitor.firebase.crashlytics.classes.options.LogOptions;
import app.capgo.capacitor.firebase.crashlytics.classes.options.RecordExceptionOptions;
import app.capgo.capacitor.firebase.crashlytics.classes.options.SetCustomKeyOptions;
import app.capgo.capacitor.firebase.crashlytics.classes.options.SetEnabledOptions;
import app.capgo.capacitor.firebase.crashlytics.classes.options.SetUserIdOptions;
import app.capgo.capacitor.firebase.crashlytics.classes.results.DidCrashOnPreviousExecutionResult;
import app.capgo.capacitor.firebase.crashlytics.interfaces.EmptyResultCallback;
import app.capgo.capacitor.firebase.crashlytics.interfaces.NonEmptyResultCallback;
import app.capgo.capacitor.firebase.crashlytics.interfaces.Result;
import com.getcapacitor.JSObject;
import com.getcapacitor.Logger;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "FirebaseCrashlytics")
public class FirebaseCrashlyticsPlugin extends Plugin {

    private final String pluginVersion = "8.6.3";

    public static final String TAG = "FirebaseCrashlytics";
    private FirebaseCrashlytics implementation;

    @PluginMethod
    public void crash(PluginCall call) {
        CrashOptions options;
        try {
            options = new CrashOptions(call);
        } catch (Exception exception) {
            rejectCall(call, exception);
            return;
        }
        resolveCall(call);
        // NEVER wrap this line in a try. The exception must reach Capacitor so that the app crashes.
        implementation.crash(options);
    }

    @PluginMethod
    public void deleteUnsentReports(PluginCall call) {
        try {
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

            implementation.deleteUnsentReports(callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void didCrashOnPreviousExecution(PluginCall call) {
        try {
            NonEmptyResultCallback<DidCrashOnPreviousExecutionResult> callback = new NonEmptyResultCallback<>() {
                @Override
                public void success(@NonNull DidCrashOnPreviousExecutionResult result) {
                    resolveCall(call, result);
                }

                @Override
                public void error(@NonNull Exception exception) {
                    rejectCall(call, exception);
                }
            };

            implementation.didCrashOnPreviousExecution(callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void isEnabled(PluginCall call) {
        rejectCallAsUnimplemented(call);
    }

    @Override
    public void load() {
        implementation = new FirebaseCrashlytics();
    }

    @PluginMethod
    public void log(PluginCall call) {
        try {
            LogOptions options = new LogOptions(call);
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

            implementation.log(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void recordException(PluginCall call) {
        try {
            RecordExceptionOptions options = new RecordExceptionOptions(call);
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

            implementation.recordException(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void sendUnsentReports(PluginCall call) {
        try {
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

            implementation.sendUnsentReports(callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void setCustomKey(PluginCall call) {
        try {
            SetCustomKeyOptions options = new SetCustomKeyOptions(call);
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

            implementation.setCustomKey(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void setEnabled(PluginCall call) {
        try {
            SetEnabledOptions options = new SetEnabledOptions(call);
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

            implementation.setEnabled(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
    }

    @PluginMethod
    public void setUserId(PluginCall call) {
        try {
            SetUserIdOptions options = new SetUserIdOptions(call);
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

            implementation.setUserId(options, callback);
        } catch (Exception exception) {
            rejectCall(call, exception);
        }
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

    private void rejectCallAsUnimplemented(@NonNull PluginCall call) {
        call.unimplemented("Not implemented on Android.");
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
