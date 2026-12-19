package app.capgo.capacitor.firebase.messaging.classes.events;

import android.os.Bundle;
import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.FirebaseMessagingHelper;
import app.capgo.capacitor.firebase.messaging.interfaces.Result;
import com.getcapacitor.JSObject;

public class NotificationActionPerformedEvent implements Result {

    @NonNull
    private final Bundle bundle;

    public NotificationActionPerformedEvent(@NonNull Bundle bundle) {
        this.bundle = bundle;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject notificationResult = FirebaseMessagingHelper.createNotificationResult(bundle);
        JSObject result = new JSObject();
        result.put("actionId", "tap");
        result.put("notification", notificationResult);
        return result;
    }
}
