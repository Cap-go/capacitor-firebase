package app.capgo.capacitor.firebase.messaging;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;
import static org.junit.Assert.fail;

import app.capgo.capacitor.firebase.messaging.classes.CustomExceptions;
import app.capgo.capacitor.firebase.messaging.classes.events.TokenReceivedEvent;
import app.capgo.capacitor.firebase.messaging.classes.options.CreateChannelOptions;
import app.capgo.capacitor.firebase.messaging.classes.options.RemoveDeliveredNotificationsOptions;
import app.capgo.capacitor.firebase.messaging.classes.options.SubscribeToTopicOptions;
import app.capgo.capacitor.firebase.messaging.classes.options.UnsubscribeFromTopicOptions;
import app.capgo.capacitor.firebase.messaging.classes.results.GetTokenResult;
import app.capgo.capacitor.firebase.messaging.classes.results.IsSupportedResult;
import app.capgo.capacitor.firebase.messaging.classes.results.PermissionStatusResult;
import com.getcapacitor.JSArray;
import com.getcapacitor.JSObject;
import org.junit.Test;

public class OptionsTest {

    @Test
    public void createChannelUsesDefaultsWhenOnlyIdAndNameAreGiven() throws Exception {
        CreateChannelOptions options = new CreateChannelOptions(TestCalls.call(new JSObject().put("id", "news").put("name", "News")));
        assertEquals("news", options.getId());
        assertEquals("News", options.getName());
        assertEquals("", options.getDescription());
        assertEquals(3, options.getImportance());
        assertEquals(1, options.getVisibility());
        assertFalse(options.getVibration());
        assertFalse(options.getLights());
        assertNull(options.getLightColor());
        assertNull(options.getSound());
    }

    @Test
    public void createChannelReadsEveryField() throws Exception {
        JSObject data = new JSObject()
            .put("id", "alerts")
            .put("name", "Alerts")
            .put("description", "Important alerts")
            .put("importance", 5)
            .put("visibility", -1)
            .put("vibration", true)
            .put("lights", true)
            .put("lightColor", "#FF0000")
            .put("sound", "ping.wav");
        CreateChannelOptions options = new CreateChannelOptions(TestCalls.call(data));
        assertEquals("Important alerts", options.getDescription());
        assertEquals(5, options.getImportance());
        assertEquals(-1, options.getVisibility());
        assertTrue(options.getVibration());
        assertTrue(options.getLights());
        assertEquals("#FF0000", options.getLightColor());
        assertEquals("ping.wav", options.getSound());
    }

    @Test
    public void createChannelRejectsMissingIdOrName() {
        for (JSObject data : new JSObject[] { new JSObject().put("name", "News"), new JSObject().put("id", "news"), new JSObject() }) {
            try {
                new CreateChannelOptions(TestCalls.call(data));
                fail("expected ID_OR_NAME_MISSING");
            } catch (Exception exception) {
                assertSame(CustomExceptions.ID_OR_NAME_MISSING, exception);
                assertEquals("id and name must be provided.", exception.getMessage());
            }
        }
    }

    @Test
    public void subscribeAndUnsubscribeRequireATopic() throws Exception {
        assertEquals("news", new SubscribeToTopicOptions(TestCalls.call(new JSObject().put("topic", "news"))).getTopic());
        assertEquals("news", new UnsubscribeFromTopicOptions(TestCalls.call(new JSObject().put("topic", "news"))).getTopic());
        try {
            new SubscribeToTopicOptions(TestCalls.call());
            fail("expected TOPIC_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.TOPIC_MISSING, exception);
        }
        try {
            new UnsubscribeFromTopicOptions(TestCalls.call());
            fail("expected TOPIC_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.TOPIC_MISSING, exception);
        }
    }

    @Test
    public void removeDeliveredNotificationsCollectsIdsAndTagsInOrder() throws Exception {
        JSArray notifications = new JSArray();
        notifications.put(new JSObject().put("id", "1").put("tag", "a"));
        notifications.put(new JSObject().put("id", "2"));
        RemoveDeliveredNotificationsOptions options = new RemoveDeliveredNotificationsOptions(
            TestCalls.call(new JSObject().put("notifications", notifications))
        );
        assertEquals(java.util.Arrays.asList("1", "2"), options.getIds());
        assertEquals(java.util.Arrays.asList("a", ""), options.getTags());
    }

    @Test
    public void removeDeliveredNotificationsRejectsMissingList() {
        try {
            new RemoveDeliveredNotificationsOptions(TestCalls.call());
            fail("expected NOTIFICATIONS_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.NOTIFICATIONS_MISSING, exception);
        }
    }

    @Test
    public void removeDeliveredNotificationsRejectsNonObjectItems() {
        JSArray notifications = new JSArray();
        notifications.put("not-an-object");
        try {
            new RemoveDeliveredNotificationsOptions(TestCalls.call(new JSObject().put("notifications", notifications)));
            fail("expected NOTIFICATIONS_INVALID");
        } catch (Exception exception) {
            assertSame(CustomExceptions.NOTIFICATIONS_INVALID, exception);
        }
    }

    @Test
    public void resultsAndEventsSerializeTheirFields() throws Exception {
        assertEquals("granted", new PermissionStatusResult("granted").toJSObject().getString("receive"));
        assertEquals("tok", new GetTokenResult("tok").toJSObject().getString("token"));
        assertTrue(new IsSupportedResult(true).toJSObject().getBoolean("isSupported"));
        assertEquals("tok2", new TokenReceivedEvent("tok2").toJSObject().getString("token"));
    }
}
