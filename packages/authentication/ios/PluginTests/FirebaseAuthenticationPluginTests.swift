import XCTest
import Capacitor
#if canImport(Plugin)
@testable import Plugin
#elseif canImport(CapgoFirebaseAuthenticationPlugin)
@testable import CapgoFirebaseAuthenticationPlugin
#endif

final class FirebaseAuthenticationPluginTests: XCTestCase {
    func testRegistersExpectedMethods() {
        let plugin = FirebaseAuthenticationPlugin()
        XCTAssertEqual(plugin.identifier, "FirebaseAuthenticationPlugin")
        XCTAssertEqual(plugin.jsName, "FirebaseAuthentication")
        XCTAssertEqual(plugin.pluginMethods.map(\.name), [
            "applyActionCode",
            "confirmPasswordReset",
            "confirmVerificationCode",
            "createUserWithEmailAndPassword",
            "deleteUser",
            "fetchSignInMethodsForEmail",
            "getCurrentUser",
            "getIdToken",
            "getIdTokenResult",
            "getPendingAuthResult",
            "getRedirectResult",
            "getTenantId",
            "isSignInWithEmailLink",
            "linkWithApple",
            "linkWithEmailAndPassword",
            "linkWithEmailLink",
            "linkWithFacebook",
            "linkWithGameCenter",
            "linkWithGithub",
            "linkWithGoogle",
            "linkWithMicrosoft",
            "linkWithOpenIdConnect",
            "linkWithPhoneNumber",
            "linkWithPlayGames",
            "linkWithTwitter",
            "linkWithYahoo",
            "reload",
            "revokeAccessToken",
            "sendEmailVerification",
            "sendPasswordResetEmail",
            "sendSignInLinkToEmail",
            "setLanguageCode",
            "setPersistence",
            "setTenantId",
            "signInAnonymously",
            "signInWithApple",
            "signInWithCustomToken",
            "signInWithEmailAndPassword",
            "signInWithEmailLink",
            "signInWithFacebook",
            "signInWithGameCenter",
            "signInWithGithub",
            "signInWithGoogle",
            "signInWithMicrosoft",
            "signInWithPlayGames",
            "signInWithTwitter",
            "signInWithYahoo",
            "signInWithOpenIdConnect",
            "signInWithPhoneNumber",
            "signOut",
            "unlink",
            "updateEmail",
            "updatePassword",
            "updateProfile",
            "useAppLanguage",
            "useEmulator",
            "verifyBeforeUpdateEmail",
            "requestAppTrackingTransparencyPermission",
            "checkAppTrackingTransparencyPermission",
            "getPluginVersion"
        ])
    }

    func testGetPluginVersionResolvesWithNonEmptyVersion() {
        let plugin = FirebaseAuthenticationPlugin()
        let outcome = invoke(plugin.getPluginVersion, method: "getPluginVersion")
        XCTAssertNil(outcome.message)
        let version = outcome.data?["version"] as? String
        XCTAssertEqual(version?.isEmpty, false)
        XCTAssertNotNil(version?.range(of: #"^\d+\.\d+\.\d+"#, options: .regularExpression))
    }

    func testApplyActionCodeOptionsThrowsWhenOobCodeIsMissing() throws {
        let call = try makeCall(method: "applyActionCode")
        XCTAssertThrowsError(try ApplyActionCodeOptions(call)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.oobCodeMissing.localizedDescription
            )
        }
    }

    func testUseEmulatorOptionsThrowsWhenHostIsMissing() throws {
        let call = try makeCall(method: "useEmulator")
        XCTAssertThrowsError(try UseEmulatorOptions(call)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.hostMissing.localizedDescription
            )
        }
    }

    func testCreateUserResultReturnsNilForMissingUser() throws {
        XCTAssertNil(FirebaseAuthenticationHelper.createUserResult(nil))
        let named = FirebaseAuthenticationHelper.createUserResult(nil, displayName: "Tori")
        XCTAssertEqual(named?["displayName"] as? String, "Tori")
    }

}

private final class PluginCallOutcome {
    var data: [String: Any]?
    var message: String?
}

private func invoke(
    _ method: (CAPPluginCall) -> Void,
    method methodName: String,
    options: [String: Any] = [:]
) -> PluginCallOutcome {
    let outcome = PluginCallOutcome()
    let settled = XCTestExpectation(description: methodName)
    guard let call = CAPPluginCall(
        callbackId: "test",
        methodName: methodName,
        options: JSTypes.coerceDictionaryToJSObject(options as NSDictionary) ?? [:],
        success: { result, _ in
            outcome.data = result?.data
            settled.fulfill()
        },
        error: { err in
            outcome.message = err?.message
            settled.fulfill()
        }
    ) else {
        XCTFail("failed to create CAPPluginCall for \(methodName)")
        return outcome
    }
    method(call)
    if XCTWaiter.wait(for: [settled], timeout: 5) != .completed {
        XCTFail("\(methodName) did not settle")
    }
    return outcome
}

private func makeCall(method: String, options: [String: Any] = [:]) throws -> CAPPluginCall {
    try XCTUnwrap(
        CAPPluginCall(
            callbackId: "test",
            methodName: method,
            options: JSTypes.coerceDictionaryToJSObject(options as NSDictionary) ?? [:],
            success: { _, _ in },
            error: { _ in }
        ),
        "failed to create CAPPluginCall"
    )
}

final class FirebaseAuthenticationUnconfiguredTests: XCTestCase {
    private let notConfiguredMessage = "Firebase is not configured: GoogleService-Info.plist is missing from the app bundle."
    private var plugin: FirebaseAuthenticationPlugin!

    override func setUp() {
        super.setUp()
        plugin = FirebaseAuthenticationPlugin()
    }

    override func tearDown() {
        plugin = nil
        super.tearDown()
    }

    private func assertRejectsNotConfigured(
        _ method: String,
        _ options: [AnyHashable: Any],
        file: StaticString = #filePath,
        line: UInt = #line,
        invoke: (CAPPluginCall) -> Void
    ) {
        let settled = expectation(description: "\(method) settles")
        var rejection: String?
        var resolved = false
        let call = CAPPluginCall(
            callbackId: "tori-\(method)",
            methodName: method,
            options: options,
            success: { _, _ in
                resolved = true
                settled.fulfill()
            },
            error: { error in
                rejection = error?.message
                settled.fulfill()
            }
        )
        invoke(call!)
        wait(for: [settled], timeout: 5)
        XCTAssertFalse(resolved, "\(method) resolved instead of rejecting", file: file, line: line)
        XCTAssertEqual(rejection, notConfiguredMessage, "\(method) rejection message", file: file, line: line)
    }

    func testGetCurrentUserRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("getCurrentUser", [:]) { self.plugin.getCurrentUser($0) }
    }

    func testGetIdTokenRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("getIdToken", [:]) { self.plugin.getIdToken($0) }
    }

    func testSignOutRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("signOut", [:]) { self.plugin.signOut($0) }
    }

    func testSignInAnonymouslyRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("signInAnonymously", [:]) { self.plugin.signInAnonymously($0) }
    }

    func testDeleteUserRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("deleteUser", [:]) { self.plugin.deleteUser($0) }
    }
}
