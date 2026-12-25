import FlutterMacOS
import Foundation
import MacDXcore
import os.log

/// Calls to the core in the app's own process (sign-in, FlowLine, ping),
/// each run on goQueue.
@available(macOS 11.0, *)
extension VpnPlugin {
    func measurePing(_ result: @escaping FlutterResult) {
        goQueue.async { result(MacosMeasurePing()) }
    }

    func getFlag(_ result: @escaping FlutterResult) {
        goQueue.async { result(MacosGetFlag()) }
    }

    func setAsnName(_ result: @escaping FlutterResult) {
        goQueue.async {
            MacosSetAsnName()
            result("flowline")
        }
    }

    func setTimezone(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let timezone = arguments?["timezone"] as? String else {
            invalidArguments(result)
            return
        }
        let timezoneFloat = Float(timezone) ?? 0
        goQueue.async { result(MacosSetTimeZone(timezoneFloat)) }
    }

    func getFlowLine(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let isTest = args["isTest"] as? String,
            let token = args["token"] as? String
        else {
            invalidArguments(result)
            return
        }
        let isTestBool = Bool(isTest) ?? false
        goQueue.async { result(MacosGetFlowLine(isTestBool, token)) }
    }

    func getCachedFlowLine(_ result: @escaping FlutterResult) {
        goQueue.async { result(MacosGetCachedFlowLine()) }
    }

    func decodeAndVerifyFlowline(
        _ arguments: [String: Any]?, _ result: @escaping FlutterResult
    ) {
        guard let flowLine = arguments?["flowLine"] as? String else {
            invalidArguments(result)
            return
        }
        // The macOS core exports this one with a doubled prefix.
        goQueue.async { result(MacosMacosDecodeAndVerifyFlowline(flowLine)) }
    }

    func setCacheDir(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let cacheDir = arguments?["cacheDir"] as? String else {
            invalidArguments(result)
            return
        }
        do {
            try FileManager.default.createDirectory(
                at: URL(fileURLWithPath: cacheDir), withIntermediateDirectories: true)
            os_log("Created cache directory")
        } catch {
            os_log("Failed to create cache directory: %@", error.localizedDescription)
        }
        goQueue.async {
            MacosSetCacheDir(cacheDir)
            result(nil)
        }
    }

    func login(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let email = args["email"] as? String,
            let password = args["password"] as? String
        else {
            invalidArguments(result)
            return
        }
        let device = args["device"] as? String ?? ""
        goQueue.async { result(MacosLogin(email, password, device)) }
    }

    func loginByCode(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let code = arguments?["code"] as? String else {
            invalidArguments(result)
            return
        }
        let device = arguments?["device"] as? String ?? ""
        goQueue.async { result(MacosLoginByCode(code, device)) }
    }
}
