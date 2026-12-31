import XCTest
import Capacitor
#if canImport(Plugin)
@testable import Plugin
#elseif canImport(CapgoFirebaseStoragePlugin)
@testable import CapgoFirebaseStoragePlugin
#endif

final class FirebaseStoragePluginTests: XCTestCase {
    func testRegistersExpectedMethods() {
        let plugin = FirebaseStoragePlugin()
        XCTAssertEqual(plugin.identifier, "FirebaseStoragePlugin")
        XCTAssertEqual(plugin.jsName, "FirebaseStorage")
        XCTAssertEqual(plugin.pluginMethods.map(\.name), [
            "downloadFile",
            "deleteFile",
            "getDownloadUrl",
            "getMetadata",
            "listFiles",
            "updateMetadata",
            "uploadFile",
            "useEmulator",
            "getPluginVersion"
        ])
    }

    func testGetPluginVersionResolvesWithNonEmptyVersion() {
        let plugin = FirebaseStoragePlugin()
        let outcome = invoke(plugin.getPluginVersion, method: "getPluginVersion")
        XCTAssertNil(outcome.message)
        let version = outcome.data?["version"] as? String
        XCTAssertEqual(version?.isEmpty, false)
        XCTAssertNotNil(version?.range(of: #"^\d+\.\d+\.\d+"#, options: .regularExpression))
    }

    func testDownloadFileRejectsWhenFirebaseIsNotConfigured() {
        let plugin = FirebaseStoragePlugin()
        let outcome = invoke(
            plugin.downloadFile,
            method: "downloadFile",
            options: ["path": "a", "uri": "file:///tmp/a"]
        )
        XCTAssertEqual(outcome.message, plugin.errorFirebaseNotConfigured)
    }


    func testBuildStorageMetadataCopiesKnownFields() throws {
        let metadata = FirebaseStorageHelper.buildStorageMetadata([
            "cacheControl": "max-age=60",
            "contentType": "text/plain"
        ])
        XCTAssertEqual(metadata.cacheControl, "max-age=60")
        XCTAssertEqual(metadata.contentType, "text/plain")
        XCTAssertNil(FirebaseStorageHelper.createErrorCode(error: nil))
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
final class FirebaseStorageUnconfiguredTests: XCTestCase {
    private let notConfiguredMessage = "Firebase is not configured: GoogleService-Info.plist is missing from the app bundle."
    private var plugin: FirebaseStoragePlugin!

    override func setUp() {
        super.setUp()
        plugin = FirebaseStoragePlugin()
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

    func testDeleteFileRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("deleteFile", ["path": "a"]) { self.plugin.deleteFile($0) }
    }

    func testGetDownloadUrlRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("getDownloadUrl", ["path": "a"]) { self.plugin.getDownloadUrl($0) }
    }

    func testDownloadFileRejectsWhenFirebaseIsNotConfigured() {
        assertRejectsNotConfigured("downloadFile", ["path": "a", "uri": "file:///tmp/a", "callbackId": "cb"]) { self.plugin.downloadFile($0) }
    }
}
