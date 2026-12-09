import XCTest
import Capacitor
#if canImport(Plugin)
@testable import Plugin
#elseif canImport(CapgoFirebaseFirestorePlugin)
@testable import CapgoFirebaseFirestorePlugin
#endif

final class FirebaseFirestorePluginTests: XCTestCase {
    func testRegistersExpectedMethods() {
        let plugin = FirebaseFirestorePlugin()
        XCTAssertEqual(plugin.identifier, "FirebaseFirestorePlugin")
        XCTAssertEqual(plugin.jsName, "FirebaseFirestore")
        XCTAssertEqual(plugin.pluginMethods.map(\.name), [
            "addCollectionGroupSnapshotListener",
            "addCollectionSnapshotListener",
            "addDocument",
            "addDocumentSnapshotListener",
            "clearPersistence",
            "deleteDocument",
            "disableNetwork",
            "disablePersistence",
            "enableNetwork",
            "enablePersistence",
            "getCollection",
            "getCollectionGroup",
            "getCountFromServer",
            "getDocument",
            "removeSnapshotListener",
            "setDocument",
            "terminate",
            "getPluginVersion",
            "updateDocument",
            "useEmulator",
            "writeBatch"
        ])
    }

    func testGetPluginVersionResolvesWithNonEmptyVersion() {
        let plugin = FirebaseFirestorePlugin()
        let outcome = invoke(plugin.getPluginVersion, method: "getPluginVersion")
        XCTAssertNil(outcome.message)
        let version = outcome.data?["version"] as? String
        XCTAssertEqual(version?.isEmpty, false)
        XCTAssertNotNil(version?.range(of: #"^\d+\.\d+\.\d+"#, options: .regularExpression))
    }

    func testGetDocumentOptionsThrowsWhenReferenceIsMissing() throws {
        let call = try makeCall(method: "getDocument")
        XCTAssertThrowsError(try GetDocumentOptions(call)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.referenceMissing.localizedDescription
            )
        }
    }

    func testUseEmulatorOptionsParsesHostAndDefaultPort() throws {
        let missing = try makeCall(method: "useEmulator")
        XCTAssertThrowsError(try UseEmulatorOptions(missing)) { error in
            XCTAssertEqual(
                (error as? CustomError)?.localizedDescription,
                CustomError.hostMissing.localizedDescription
            )
        }
        let options = try XCTUnwrap(try? UseEmulatorOptions(try makeCall(
            method: "useEmulator",
            options: ["host": "localhost"]
        )))
        XCTAssertEqual(options.host, "localhost")
        XCTAssertEqual(options.port, 8080)
    }

    func testCreateServerTimestampBehaviorMapsKnownValues() throws {
        XCTAssertEqual(FirebaseFirestoreHelper.createServerTimestampBehavior("estimate"), .estimate)
        XCTAssertEqual(FirebaseFirestoreHelper.createServerTimestampBehavior("previous"), .previous)
        XCTAssertEqual(FirebaseFirestoreHelper.createServerTimestampBehavior("none"), .none)
        XCTAssertEqual(FirebaseFirestoreHelper.createServerTimestampBehavior(nil), .none)
        XCTAssertNil(FirebaseFirestoreHelper.createErrorCode(error: nil))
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

final class FirebaseFirestoreUnconfiguredTests: XCTestCase {
    private let notConfiguredMessage = "Firebase is not configured: GoogleService-Info.plist is missing from the app bundle."
    private var plugin: FirebaseFirestorePlugin!

    override func setUp() {
        super.setUp()
        plugin = FirebaseFirestorePlugin()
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

    func testGetDocumentRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("getDocument", ["reference": "a/b"]) { self.plugin.getDocument($0) }
    }

    func testRemoveAllListenersRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("removeAllListeners", [:]) { self.plugin.removeAllListeners($0) }
    }

    func testTerminateRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("terminate", [:]) { self.plugin.terminate($0) }
    }

    func testEnableNetworkRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("enableNetwork", [:]) { self.plugin.enableNetwork($0) }
    }
}
