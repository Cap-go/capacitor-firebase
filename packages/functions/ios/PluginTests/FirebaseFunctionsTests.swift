import XCTest
import Capacitor
#if canImport(Plugin)
@testable import Plugin
#elseif canImport(CapgoFirebaseFunctionsPlugin)
@testable import CapgoFirebaseFunctionsPlugin
#endif

final class FirebaseFunctionsPluginTests: XCTestCase {
    func testRegistersExpectedMethods() {
        let plugin = FirebaseFunctionsPlugin()
        XCTAssertEqual(plugin.identifier, "FirebaseFunctionsPlugin")
        XCTAssertEqual(plugin.jsName, "FirebaseFunctions")
        XCTAssertEqual(plugin.pluginMethods.map(\.name), [
            "callByName",
            "callByUrl",
            "useEmulator",
            "getPluginVersion"
        ])
    }

    func testGetPluginVersionResolvesWithNonEmptyVersion() {
        let plugin = FirebaseFunctionsPlugin()
        let outcome = invoke(plugin.getPluginVersion, method: "getPluginVersion")
        XCTAssertNil(outcome.message)
        let version = outcome.data?["version"] as? String
        XCTAssertEqual(version?.isEmpty, false)
        XCTAssertNotNil(version?.range(of: #"^\d+\.\d+\.\d+"#, options: .regularExpression))
    }

    func testCallByNameRejectsWhenFirebaseIsNotConfigured() {
        let plugin = FirebaseFunctionsPlugin()
        let outcome = invoke(plugin.callByName, method: "callByName", options: ["name": "ping"])
        XCTAssertEqual(outcome.message, plugin.errorFirebaseNotConfigured)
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

    func testCallByUrlOptionsRejectsInvalidUrl() throws {
        let missing = try makeCall(method: "callByUrl")
        XCTAssertThrowsError(try CallByUrlOptions(missing)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.urlMissing.localizedDescription
            )
        }
        let empty = try makeCall(method: "callByUrl", options: ["url": ""])
        XCTAssertThrowsError(try CallByUrlOptions(empty)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.urlInvalid.localizedDescription
            )
        }
        let options = try XCTUnwrap(try? CallByUrlOptions(try makeCall(
            method: "callByUrl",
            options: ["url": "https://example.com/fn"]
        )))
        XCTAssertEqual(options.url.absoluteString, "https://example.com/fn")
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
final class FirebaseFunctionsUnconfiguredTests: XCTestCase {
    private let notConfiguredMessage = "Firebase is not configured: GoogleService-Info.plist is missing from the app bundle."
    private var plugin: FirebaseFunctionsPlugin!

    override func setUp() {
        super.setUp()
        plugin = FirebaseFunctionsPlugin()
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

    func testCallByNameRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("callByName", ["name": "ping"]) { self.plugin.callByName($0) }
    }

    func testCallByUrlRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("callByUrl", ["url": "https://example.com/fn"]) { self.plugin.callByUrl($0) }
    }

    func testUseEmulatorRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("useEmulator", ["host": "localhost"]) { self.plugin.useEmulator($0) }
    }
}
