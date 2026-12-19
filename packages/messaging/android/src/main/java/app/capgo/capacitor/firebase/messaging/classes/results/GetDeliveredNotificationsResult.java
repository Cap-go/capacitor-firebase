package app.capgo.capacitor.firebase.messaging.classes.results;

import android.service.notification.StatusBarNotification;
import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.FirebaseMessagingHelper;
import app.capgo.capacitor.firebase.messaging.interfaces.Result;
import com.getcapacitor.JSArray;
import com.getcapacitor.JSObject;

public class GetDeliveredNotificationsResult implements Result {

    @NonNull
    private final StatusBarNotification[] notifications;

    public GetDeliveredNotificationsResult(@NonNull StatusBarNotification[] notifications) {
        this.notifications = notifications;
    }

    @Override
    @NonNull
    public JSObject toJSObject() {
        JSArray notificationsResult = new JSArray();
        for (StatusBarNotification notification : notifications) {
            JSObject notificationResult = FirebaseMessagingHelper.createNotificationResult(notification);
            notificationsResult.put(notificationResult);
        }

        JSObject result = new JSObject();
        result.put("notifications", notificationsResult);
        return result;
    }
}
