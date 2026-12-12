package app.capgo.capacitor.firebase.messaging.classes.options;

import androidx.annotation.NonNull;
import app.capgo.capacitor.firebase.messaging.classes.CustomExceptions;
import com.getcapacitor.PluginCall;

public class UnsubscribeFromTopicOptions {

    @NonNull
    private final String topic;

    public UnsubscribeFromTopicOptions(@NonNull PluginCall call) throws Exception {
        this.topic = UnsubscribeFromTopicOptions.getTopicFromCall(call);
    }

    @NonNull
    public String getTopic() {
        return topic;
    }

    @NonNull
    private static String getTopicFromCall(@NonNull PluginCall call) throws Exception {
        String topic = call.getString("topic");
        if (topic == null) {
            throw CustomExceptions.TOPIC_MISSING;
        }
        return topic;
    }
}
