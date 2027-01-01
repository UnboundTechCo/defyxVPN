import Foundation
import MacDXcore

/// The core's answers about the connection that the app asks the tunnel
/// for: the exit country, the security report (JSON booleans, null when not
/// measured) and the data that went through so far. The first two can take seconds, so they are worked out off
/// the queue the messages arrive on.
enum CoreReplies {
    static func reply(to command: String, _ reply: @escaping (String) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            switch command {
            case "GET_SECURITY_REPORT": reply(MacosSecurityReport())
            case "GET_DATA_USE": reply(MacosDataUse())
            default: reply(MacosGetFlag())
            }
        }
    }
}
