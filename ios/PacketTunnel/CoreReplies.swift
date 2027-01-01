import Foundation
import IosDXcore

/// The core's answers about the connection that the app asks the tunnel
/// for: the exit country, the security report (JSON booleans, null when not
/// measured) and the data that went through so far. The first two can take seconds, so they are worked out off
/// the queue the messages arrive on.
enum CoreReplies {
    static func reply(to command: String, _ completionHandler: ((Data?) -> Void)?) {
        DispatchQueue.global(qos: .userInitiated).async {
            let answer: String
            switch command {
            case "GET_SECURITY_REPORT": answer = IosSecurityReport()
            case "GET_DATA_USE": answer = IosDataUse()
            default: answer = IosGetFlag()
            }
            completionHandler?(answer.data(using: .utf8))
        }
    }
}
