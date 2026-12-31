package app.capgo.capacitor.firebase.authentication;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;

import com.google.firebase.FirebaseNetworkException;
import com.google.firebase.FirebaseTooManyRequestsException;
import org.junit.Test;

public class FirebaseAuthenticationHelperErrorCodeTest {

    @Test
    public void networkExceptionMapsToNetworkRequestFailed() {
        String code = FirebaseAuthenticationHelper.createErrorCode(new FirebaseNetworkException("A network error has occurred."));
        assertEquals("auth/network-request-failed", code);
    }

    @Test
    public void tooManyRequestsExceptionMapsToTooManyRequests() {
        String code = FirebaseAuthenticationHelper.createErrorCode(
            new FirebaseTooManyRequestsException("We have blocked all requests from this device due to unusual activity. Try again later.")
        );
        assertEquals("auth/too-many-requests", code);
    }

    @Test
    public void quotaMessageMapsToQuotaExceeded() {
        String code = FirebaseAuthenticationHelper.createErrorCode(
            new FirebaseTooManyRequestsException("This project's quota for this operation has been exceeded. [ Exceeded quota ]")
        );
        assertEquals("auth/quota-exceeded", code);
    }

    @Test
    public void quotaTextInsideAnotherMessageIsNotQuotaExceeded() {
        String code = FirebaseAuthenticationHelper.createErrorCode(
            new FirebaseTooManyRequestsException("Too many requests. This project's quota for this operation has been exceeded.")
        );
        assertEquals("auth/too-many-requests", code);
    }

    @Test
    public void nullAndUnknownExceptionsHaveNoCode() {
        assertNull(FirebaseAuthenticationHelper.createErrorCode(null));
        assertNull(FirebaseAuthenticationHelper.createErrorCode(new IllegalStateException("other")));
    }
}
