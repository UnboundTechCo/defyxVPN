import Flutter
import Foundation
import IosDXcore
import os.log

/// Calls to the core in the app's own process (sign-in, FlowLine, ping):
/// each runs on goQueue and answers Flutter on the main thread.
@available(iOS 14.2, *)
extension VpnPlugin {

    func login(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let email = args["email"] as? String,
            let password = args["password"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }

        let device = args["device"] as? String ?? ""
        goQueue.async {
            let token = IosLogin(email, password, device)
            DispatchQueue.main.async { result(token) }
        }
    }

    func loginByCode(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let code = args["code"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }

        let device = args["device"] as? String ?? ""
        goQueue.async {
            let token = IosLoginByCode(code, device)
            DispatchQueue.main.async { result(token) }
        }
        
    }

    func getFlowLine(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let isTest = args["isTest"] as? String,
            let token = args["token"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Missing required parameters",
                    details: nil
                )
            )
            return
        }

        let isTestBool = Bool(isTest) ?? false

        self.goQueue.async {
            let flowline = IosGetFlowLine(isTestBool, token)
            DispatchQueue.main.async { result(flowline) }
        }
    }

    func getCachedFlowLine(_ result: @escaping FlutterResult) {
        goQueue.async {
            let flowline = IosGetCachedFlowLine()
            DispatchQueue.main.async { result(flowline) }
        }
    }

    func decodeAndVerifyFlowline(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let flowLine = args["flowLine"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Missing required parameters",
                    details: nil
                )
            )
            return
        }

        goQueue.async {
            let decodedFlowline = IosDecodeAndVerifyFlowline(flowLine)
            DispatchQueue.main.async { result(decodedFlowline) }
        }
    }

    func setCacheDir(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let cacheDir = args["cacheDir"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Missing required parameters",
                    details: nil
                )
            )
            return
        }

        let cacheDirURL = URL(fileURLWithPath: cacheDir)
        do {
            try FileManager.default.createDirectory(
                at: cacheDirURL,
                withIntermediateDirectories: true,
                attributes: nil
            )
            os_log("Created cache directory")
        } catch {
            os_log("Failed to create cache directory: %@", error.localizedDescription)
        }

        goQueue.async {
            IosSetCacheDir(cacheDir)
            DispatchQueue.main.async { result(nil) }
        }
    }

    // MARK: - Measure Ping
    func measurePing(_ result: @escaping FlutterResult) {

        goQueue.async {
            let ping = IosMeasurePing()
            DispatchQueue.main.async { result(ping) }
        }

    }

    // MARK: - Get Flag
    func getFlag(_ result: @escaping FlutterResult) {

        goQueue.async {
            let flag = IosGetFlag()
            DispatchQueue.main.async { result(flag) }
        }
    }

    func setAsnName(_ result: @escaping FlutterResult) {

        goQueue.async {
            IosSetAsnName()
            DispatchQueue.main.async { result("flowline") }
        }
    }

    func setTimezone(_ arguments: [String: Any]?, _ result: @escaping FlutterResult) {
        guard let args = arguments,
            let timezone = args["timezone"] as? String
        else {
            result(
                FlutterError(
                    code: "INVALID_ARGUMENTS", message: "Missing required parameters", details: nil)
            )
            return
        }
        let timezoneFloat = Float(timezone) ?? 0
        goQueue.async {
            let set = IosSetTimeZone(timezoneFloat)
            DispatchQueue.main.async { result(set) }
        }
    }
}
