package app.capgo.capacitor.firebase.performance;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;
import static org.junit.Assert.fail;

import app.capgo.capacitor.firebase.performance.classes.CustomExceptions;
import app.capgo.capacitor.firebase.performance.classes.options.IncrementMetricOptions;
import app.capgo.capacitor.firebase.performance.classes.options.PutAttributeOptions;
import app.capgo.capacitor.firebase.performance.classes.options.PutMetricOptions;
import app.capgo.capacitor.firebase.performance.classes.options.StartTraceOptions;
import app.capgo.capacitor.firebase.performance.classes.results.GetAttributeResult;
import app.capgo.capacitor.firebase.performance.classes.results.GetAttributesResult;
import app.capgo.capacitor.firebase.performance.classes.results.GetMetricResult;
import app.capgo.capacitor.firebase.performance.classes.results.IsEnabledResult;
import com.getcapacitor.JSObject;
import java.util.LinkedHashMap;
import java.util.Map;
import org.junit.Test;

public class OptionsTest {

    @Test
    public void startTraceReadsTraceName() throws Exception {
        assertEquals("checkout", new StartTraceOptions(TestCalls.call(new JSObject().put("traceName", "checkout"))).getTraceName());
    }

    @Test
    public void startTraceRejectsMissingTraceName() {
        try {
            new StartTraceOptions(TestCalls.call(new JSObject()));
            fail("expected TRACE_NAME_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.TRACE_NAME_MISSING, exception);
            assertEquals("traceName must be provided.", exception.getMessage());
        }
    }

    @Test
    public void putMetricKeepsWholeNumbersAboveTheIntRange() throws Exception {
        JSObject data = new JSObject().put("traceName", "t").put("metricName", "bytes").put("num", 3000000000L);
        PutMetricOptions options = new PutMetricOptions(TestCalls.call(data));
        assertEquals("t", options.getTraceName());
        assertEquals("bytes", options.getMetricName());
        assertEquals(3000000000.0, options.getNum(), 0.0);
    }

    @Test
    public void putMetricAcceptsDecimalNumbers() throws Exception {
        JSObject data = new JSObject().put("traceName", "t").put("metricName", "m").put("num", 2.5);
        assertEquals(2.5, new PutMetricOptions(TestCalls.call(data)).getNum(), 0.0);
    }

    @Test
    public void putMetricReportsTheFirstMissingValueInOrder() {
        assertMissing(CustomExceptions.TRACE_NAME_MISSING, new JSObject().put("metricName", "m").put("num", 1));
        assertMissing(CustomExceptions.METRIC_NAME_MISSING, new JSObject().put("traceName", "t").put("num", 1));
        assertMissing(CustomExceptions.NUM_MISSING, new JSObject().put("traceName", "t").put("metricName", "m"));
        assertMissing(CustomExceptions.NUM_MISSING, new JSObject().put("traceName", "t").put("metricName", "m").put("num", "5"));
        assertMissing(CustomExceptions.TRACE_NAME_MISSING, new JSObject());
    }

    private static void assertMissing(Exception expected, JSObject data) {
        try {
            new PutMetricOptions(TestCalls.call(data));
            fail("expected " + expected.getMessage());
        } catch (Exception exception) {
            assertSame(expected, exception);
        }
    }

    @Test
    public void incrementMetricDefaultsToOneAndReadsIncrementBy() throws Exception {
        JSObject data = new JSObject().put("traceName", "t").put("metricName", "m");
        assertEquals(1, new IncrementMetricOptions(TestCalls.call(data)).getIncrementBy());
        assertEquals(7, new IncrementMetricOptions(TestCalls.call(data.put("incrementBy", 7))).getIncrementBy());
    }

    @Test
    public void incrementMetricReportsTraceNameBeforeMetricName() {
        try {
            new IncrementMetricOptions(TestCalls.call(new JSObject()));
            fail("expected TRACE_NAME_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.TRACE_NAME_MISSING, exception);
        }
        try {
            new IncrementMetricOptions(TestCalls.call(new JSObject().put("traceName", "t")));
            fail("expected METRIC_NAME_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.METRIC_NAME_MISSING, exception);
        }
    }

    @Test
    public void putAttributeReadsAllValuesAndReportsTheFirstMissingOne() throws Exception {
        PutAttributeOptions options = new PutAttributeOptions(
            TestCalls.call(new JSObject().put("traceName", "t").put("attribute", "a").put("value", "v"))
        );
        assertEquals("t", options.getTraceName());
        assertEquals("a", options.getAttribute());
        assertEquals("v", options.getValue());
        try {
            new PutAttributeOptions(TestCalls.call(new JSObject().put("traceName", "t").put("attribute", "a")));
            fail("expected VALUE_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.VALUE_MISSING, exception);
        }
        try {
            new PutAttributeOptions(TestCalls.call(new JSObject().put("traceName", "t").put("value", "v")));
            fail("expected ATTRIBUTE_MISSING");
        } catch (Exception exception) {
            assertSame(CustomExceptions.ATTRIBUTE_MISSING, exception);
        }
    }

    @Test
    public void getAttributesResultKeepsTheDeprecatedResultKey() throws Exception {
        Map<String, String> attributes = new LinkedHashMap<>();
        attributes.put("a", "1");
        attributes.put("b", "2");
        JSObject result = new GetAttributesResult(attributes).toJSObject();
        assertEquals("1", result.getJSONObject("attributes").getString("a"));
        assertEquals("2", result.getJSONObject("attributes").getString("b"));
        assertEquals("1", result.getJSONObject("result").getString("a"));
    }

    @Test
    public void getAttributeResultOmitsTheKeyWhenTheValueIsMissing() {
        assertEquals("v", new GetAttributeResult("v").toJSObject().getString("value"));
        JSObject empty = new GetAttributeResult(null).toJSObject();
        assertFalse(empty.has("value"));
        assertEquals(0, empty.length());
    }

    @Test
    public void metricAndEnabledResultsSerialize() throws Exception {
        assertEquals(3000000000L, new GetMetricResult(3000000000L).toJSObject().getLong("value"));
        assertTrue(new IsEnabledResult(true).toJSObject().getBoolean("enabled"));
        assertFalse(new IsEnabledResult(false).toJSObject().getBoolean("enabled"));
    }
}
