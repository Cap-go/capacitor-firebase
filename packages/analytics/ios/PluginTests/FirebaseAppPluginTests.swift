import XCTest
import Capacitor
import FirebaseAnalytics
#if canImport(Plugin)
@testable import Plugin
#elseif canImport(CapgoFirebaseAnalyticsPlugin)
@testable import CapgoFirebaseAnalyticsPlugin
#endif

final class FirebaseAnalyticsPluginTests: XCTestCase {
    func testRegistersExpectedMethods() {
        let plugin = FirebaseAnalyticsPlugin()
        XCTAssertEqual(plugin.identifier, "FirebaseAnalyticsPlugin")
        XCTAssertEqual(plugin.jsName, "FirebaseAnalytics")
        XCTAssertEqual(plugin.pluginMethods.map(\.name), [
            "getAppInstanceId",
            "getSessionId",
            "initiateOnDeviceConversionMeasurementWithEmailAddress",
            "initiateOnDeviceConversionMeasurementWithHashedEmailAddress",
            "initiateOnDeviceConversionMeasurementWithHashedPhoneNumber",
            "initiateOnDeviceConversionMeasurementWithPhoneNumber",
            "isEnabled",
            "logEvent",
            "logTransaction",
            "resetAnalyticsData",
            "setConsent",
            "setCurrentScreen",
            "setEnabled",
            "setSessionTimeoutDuration",
            "setUserId",
            "setUserProperty",
            "getPluginVersion"
        ])
    }

    func testGetPluginVersionResolvesWithNonEmptyVersion() {
        let plugin = FirebaseAnalyticsPlugin()
        let outcome = invoke(plugin.getPluginVersion, method: "getPluginVersion")
        XCTAssertNil(outcome.message)
        let version = outcome.data?["version"] as? String
        XCTAssertEqual(version?.isEmpty, false)
        XCTAssertNotNil(version?.range(of: #"^\d+\.\d+\.\d+"#, options: .regularExpression))
    }

    func testLogEventOptionsThrowsWhenNameIsMissing() throws {
        let call = try makeCall(method: "logEvent")
        XCTAssertThrowsError(try LogEventOptions(call)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.nameMissing.localizedDescription
            )
        }
    }

    func testSetEnabledOptionsThrowsWhenEnabledIsMissing() throws {
        let call = try makeCall(method: "setEnabled")
        XCTAssertThrowsError(try SetEnabledOptions(call)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.enabledMissing.localizedDescription
            )
        }
    }

    func testNormalizeEmailFollowsAnalyticsHashingRules() throws {
        XCTAssertEqual(
            FirebaseAnalyticsHelper.normalizeEmail("an.email.user0125@googlemail.com"),
            "anemalluserolzs@gmail.com"
        )
        XCTAssertEqual(
            FirebaseAnalyticsHelper.normalizeEmail("CAPSUSER0125@provider.net"),
            "capsuser0125@provider.net"
        )
        XCTAssertTrue(FirebaseAnalyticsHelper.isValidEmail("user@example.com"))
        XCTAssertFalse(FirebaseAnalyticsHelper.isValidEmail("not-an-email"))
        XCTAssertTrue(FirebaseAnalyticsHelper.isValidE164PhoneNumber("+15551234567"))
        XCTAssertFalse(FirebaseAnalyticsHelper.isValidE164PhoneNumber("5551234567"))
        XCTAssertEqual(FirebaseAnalyticsHelper.mapStringToConsentType("AD_STORAGE"), .adStorage)
        XCTAssertNil(FirebaseAnalyticsHelper.mapStringToConsentType("unknown"))
        XCTAssertEqual(FirebaseAnalyticsHelper.mapStringToConsentStatus("GRANTED"), .granted)
        XCTAssertNil(FirebaseAnalyticsHelper.mapStringToConsentStatus("unknown"))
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

/// Loads the plugin in a test bundle that has no GoogleService-Info.plist and no default
/// FirebaseApp, so `load()` leaves the native implementation nil. Every bridged call must
/// settle with the not-configured rejection instead of hanging or crashing.
final class FirebaseAnalyticsUnconfiguredTests: XCTestCase {
    private let notConfiguredMessage = "Firebase is not configured: GoogleService-Info.plist is missing from the app bundle."
    private var plugin: FirebaseAnalyticsPlugin!

    override func setUp() {
        super.setUp()
        plugin = FirebaseAnalyticsPlugin()
        plugin.load()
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

    func testGetAppInstanceIdRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("getAppInstanceId", [:]) { self.plugin.getAppInstanceId($0) }
    }

    func testSetEnabledRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("setEnabled", ["enabled": true]) { self.plugin.setEnabled($0) }
    }

    func testLogEventRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("logEvent", ["name": "tori_test"]) { self.plugin.logEvent($0) }
    }

    func testSetUserIdRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("setUserId", ["userId": "tori"]) { self.plugin.setUserId($0) }
    }
}
