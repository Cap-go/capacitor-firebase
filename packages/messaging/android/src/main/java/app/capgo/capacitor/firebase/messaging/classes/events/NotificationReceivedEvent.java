package app.capgo.capacitor.firebase.messaging.classes.events;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.FirebaseMessagingHelper;
import app.capgo.capacitor.firebase.messaging.interfaces.Result;
import com.getcapacitor.JSObject;
import com.google.firebase.messaging.RemoteMessage;

public class NotificationReceivedEvent implements Result {

    @NonNull
    private final RemoteMessage remoteMessage;

    public NotificationReceivedEvent(@NonNull RemoteMessage remoteMessage) {
        this.remoteMessage = remoteMessage;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSObject notificationResult = FirebaseMessagingHelper.createNotificationResult(remoteMessage);
        JSObject result = new JSObject();
        result.put("notification", notificationResult);
        return result;
    }
}
