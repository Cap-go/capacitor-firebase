import XCTest
import Capacitor
@testable import Plugin

/// Capacitor 9.0.0 makes notifyListeners, removeListener and removeAllListeners open again
/// (ionic-team/capacitor#8728, fixed by #8742). This subclass only compiles when they are
/// overridable, and every call goes through the Objective-C selector the bridge uses.
private final class RecordingFirebaseRemoteConfigPlugin: FirebaseRemoteConfigPlugin {
    var notified: [String] = []
    var removeListenerCalls = 0
    var removeAllListenersCalls = 0

    override func notifyListeners(_ eventName: String, data: [String: Any]?, retainUntilConsumed retain: Bool) {
        notified.append(eventName)
        super.notifyListeners(eventName, data: data, retainUntilConsumed: retain)
    }

    override func removeListener(_ call: CAPPluginCall) {
        removeListenerCalls += 1
        super.removeListener(call)
    }

    override func removeAllListeners(_ call: CAPPluginCall) {
        removeAllListenersCalls += 1
        super.removeAllListeners(call)
    }
}

final class FirebaseRemoteConfigPluginListenerTests: XCTestCase {
    private func makeCall(_ callbackId: String, method: String, options: [String: Any] = [:],
                          onResolve: @escaping ([String: Any]?) -> Void = { _ in }) -> CAPPluginCall {
        guard let call = CAPPluginCall(callbackId: callbackId, methodName: method, options: options, success: { result, _ in
            onResolve(result?.data)
        }, error: { _ in
            XCTFail("call \(method) was rejected")
        }) else {
            preconditionFailure("CAPPluginCall init failed for \(method)")
        }
        return call
    }

    private func dispatch(_ plugin: FirebaseRemoteConfigPlugin, _ selectorName: String, _ call: CAPPluginCall) {
        _ = plugin.perform(NSSelectorFromString(selectorName), with: call)
    }

    func testPluginOverridesRemoveAllListeners() {
        let selector = NSSelectorFromString("removeAllListeners:")
        XCTAssertNotEqual(class_getMethodImplementation(FirebaseRemoteConfigPlugin.self, selector),
                          class_getMethodImplementation(CAPPlugin.self, selector),
                          "FirebaseRemoteConfigPlugin must override removeAllListeners to tear down native listeners")
    }

    func testAddListenerThenNotifyDeliversEvent() {
        let plugin = RecordingFirebaseRemoteConfigPlugin()
        let delivered = expectation(description: "event delivered")
        let listener = makeCall("listener-1", method: "addListener", options: ["eventName": "configUpdate"]) { data in
            XCTAssertEqual(data?["value"] as? Int, 42)
            delivered.fulfill()
        }
        dispatch(plugin, "addListener:", listener)
        XCTAssertTrue(plugin.hasListeners("configUpdate"))

        plugin.notifyListeners("configUpdate", data: ["value": 42])

        wait(for: [delivered], timeout: 2)
        XCTAssertEqual(plugin.notified, ["configUpdate"])
    }

    func testRemoveListenerReachesOverride() {
        let plugin = RecordingFirebaseRemoteConfigPlugin()
        dispatch(plugin, "addListener:", makeCall("listener-1", method: "addListener", options: ["eventName": "configUpdate"]))
        dispatch(plugin, "removeListener:", makeCall("remove-1", method: "removeListener",
                                                     options: ["eventName": "configUpdate", "callbackId": "listener-1"]))
        XCTAssertEqual(plugin.removeListenerCalls, 1)
    }

    func testRemoveAllListenersClearsListenersAndResolves() {
        let plugin = RecordingFirebaseRemoteConfigPlugin()
        dispatch(plugin, "addListener:", makeCall("listener-1", method: "addListener", options: ["eventName": "configUpdate"]))
        dispatch(plugin, "addListener:", makeCall("listener-2", method: "addListener", options: ["eventName": "other"]))
        XCTAssertTrue(plugin.hasListeners("configUpdate"))

        let resolved = expectation(description: "removeAllListeners resolved")
        dispatch(plugin, "removeAllListeners:", makeCall("remove-all", method: "removeAllListeners") { _ in
            resolved.fulfill()
        })

        wait(for: [resolved], timeout: 5)
        XCTAssertEqual(plugin.removeAllListenersCalls, 1)
        XCTAssertFalse(plugin.hasListeners("configUpdate"))
        XCTAssertFalse(plugin.hasListeners("other"))

        plugin.notifyListeners("configUpdate", data: ["value": 1])
        XCTAssertEqual(plugin.notified, ["configUpdate"], "notify still runs, but no listener is left to receive it")
    }
}
