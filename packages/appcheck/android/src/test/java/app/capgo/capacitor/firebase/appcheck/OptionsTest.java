package app.capgo.capacitor.firebase.appcheck;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;
import static org.junit.Assert.fail;

import app.capgo.capacitor.firebase.appcheck.classes.CustomException;
import app.capgo.capacitor.firebase.appcheck.classes.CustomExceptions;
import app.capgo.capacitor.firebase.appcheck.classes.events.TokenChangedEvent;
import app.capgo.capacitor.firebase.appcheck.classes.options.GetTokenOptions;
import app.capgo.capacitor.firebase.appcheck.classes.options.InitializeOptions;
import app.capgo.capacitor.firebase.appcheck.classes.options.SetTokenAutoRefreshEnabledOptions;
import app.capgo.capacitor.firebase.appcheck.classes.results.GetTokenResult;
import com.getcapacitor.JSObject;
import org.junit.Test;

public class OptionsTest {

    @Test
    public void initializeDefaultsToNoDebugAndNoAutoRefresh() {
        InitializeOptions options = new InitializeOptions(TestCalls.call());
        assertFalse(options.getDebug());
        assertFalse(options.isTokenAutoRefreshEnabled());
    }

    @Test
    public void debugTokenTrueEnablesDebug() {
        assertTrue(new InitializeOptions(TestCalls.call(new JSObject().put("debugToken", true))).getDebug());
    }

    @Test
    public void debugTokenFalseKeepsDebugOff() {
        assertFalse(new InitializeOptions(TestCalls.call(new JSObject().put("debugToken", false))).getDebug());
    }

    @Test
    public void nonEmptyDebugTokenStringEnablesDebug() {
        assertTrue(new InitializeOptions(TestCalls.call(new JSObject().put("debugToken", "my-debug-token"))).getDebug());
    }

    @Test
    public void emptyDebugTokenStringKeepsDebugOff() {
        assertFalse(new InitializeOptions(TestCalls.call(new JSObject().put("debugToken", ""))).getDebug());
    }

    @Test
    public void deprecatedDebugOptionStillEnablesDebug() {
        assertTrue(new InitializeOptions(TestCalls.call(new JSObject().put("debug", true))).getDebug());
    }

    @Test
    public void initializeReadsTokenAutoRefresh() {
        assertTrue(
            new InitializeOptions(TestCalls.call(new JSObject().put("isTokenAutoRefreshEnabled", true))).isTokenAutoRefreshEnabled()
        );
    }

    @Test
    public void getTokenForceRefreshDefaultsToFalseAndIsRead() {
        assertFalse(new GetTokenOptions(TestCalls.call()).getForceRefresh());
        assertTrue(new GetTokenOptions(TestCalls.call(new JSObject().put("forceRefresh", true))).getForceRefresh());
    }

    @Test
    public void setTokenAutoRefreshEnabledReadsBothValues() throws Exception {
        assertTrue(new SetTokenAutoRefreshEnabledOptions(TestCalls.call(new JSObject().put("enabled", true))).getEnabled());
        assertFalse(new SetTokenAutoRefreshEnabledOptions(TestCalls.call(new JSObject().put("enabled", false))).getEnabled());
    }

    @Test
    public void setTokenAutoRefreshEnabledRejectsMissingEnabled() {
        try {
            new SetTokenAutoRefreshEnabledOptions(TestCalls.call());
            fail("expected ENABLED_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.ENABLED_MISSING, exception);
            assertEquals("enabled must be provided.", exception.getMessage());
            assertNull(((CustomException) exception).getCode());
        }
    }

    @Test
    public void getTokenResultHasTokenAndExpireTimeMillis() throws Exception {
        JSObject result = new GetTokenResult("abc.def", 1700000000123L).toJSObject();
        assertEquals("abc.def", result.getString("token"));
        assertEquals(1700000000123L, result.getLong("expireTimeMillis"));
    }

    @Test
    public void tokenChangedEventHasOnlyTheToken() {
        JSObject result = new TokenChangedEvent("tok").toJSObject();
        assertEquals("tok", result.getString("token"));
        assertEquals(1, result.length());
    }
}
