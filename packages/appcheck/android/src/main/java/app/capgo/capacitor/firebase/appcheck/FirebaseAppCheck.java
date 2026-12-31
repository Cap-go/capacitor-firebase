package app.capgo.capacitor.firebase.appcheck;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.appcheck.classes.events.TokenChangedEvent;
import app.capgo.capacitor.firebase.appcheck.classes.options.GetTokenOptions;
import app.capgo.capacitor.firebase.appcheck.classes.options.InitializeOptions;
import app.capgo.capacitor.firebase.appcheck.classes.options.SetTokenAutoRefreshEnabledOptions;
import app.capgo.capacitor.firebase.appcheck.classes.results.GetTokenResult;
import app.capgo.capacitor.firebase.appcheck.interfaces.EmptyResultCallback;
import app.capgo.capacitor.firebase.appcheck.interfaces.NonEmptyResultCallback;
import com.google.firebase.appcheck.AppCheckToken;
import com.google.firebase.appcheck.FirebaseAppCheck.AppCheckListener;
import com.google.firebase.appcheck.debug.DebugAppCheckProviderFactory;
import com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory;

public class FirebaseAppCheck {

    @NonNull
    private final AppCheckListener appCheckListener;

    @NonNull
    private final FirebaseAppCheckPlugin plugin;

    public FirebaseAppCheck(@NonNull FirebaseAppCheckPlugin plugin) {
        this.plugin = plugin;
        this.appCheckListener = this::handleTokenChanged;
        getFirebaseAppCheckInstance().addAppCheckListener(appCheckListener);
    }

    public void destroy() {
        getFirebaseAppCheckInstance().removeAppCheckListener(appCheckListener);
    }

    public void getToken(@NonNull GetTokenOptions options, @NonNull NonEmptyResultCallback<GetTokenResult> callback) {
        getFirebaseAppCheckInstance()
            .getAppCheckToken(options.getForceRefresh())
            .addOnSuccessListener(appCheckToken -> {
                GetTokenResult result = new GetTokenResult(appCheckToken.getToken(), appCheckToken.getExpireTimeMillis());
                callback.success(result);
            })
            .addOnFailureListener(exception -> callback.error(exception));
    }

    public void initialize(@NonNull InitializeOptions options, @NonNull EmptyResultCallback callback) {
        if (options.getDebug()) {
            getFirebaseAppCheckInstance()
                .installAppCheckProviderFactory(DebugAppCheckProviderFactory.getInstance(), options.isTokenAutoRefreshEnabled());
        } else {
            getFirebaseAppCheckInstance()
                .installAppCheckProviderFactory(PlayIntegrityAppCheckProviderFactory.getInstance(), options.isTokenAutoRefreshEnabled());
        }
        callback.success();
    }

    public void setTokenAutoRefreshEnabled(@NonNull SetTokenAutoRefreshEnabledOptions options, @NonNull EmptyResultCallback callback) {
        getFirebaseAppCheckInstance().setTokenAutoRefreshEnabled(options.getEnabled());
        callback.success();
    }

    private com.google.firebase.appcheck.FirebaseAppCheck getFirebaseAppCheckInstance() {
        return com.google.firebase.appcheck.FirebaseAppCheck.getInstance();
    }

    private void handleTokenChanged(@NonNull AppCheckToken token) {
        TokenChangedEvent event = new TokenChangedEvent(token.getToken());
        plugin.notifyTokenChangedListeners(event);
    }
}
