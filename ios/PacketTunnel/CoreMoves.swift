import Foundation
import IosDXcore

/// The user's moves through the core's steps and configs. The app names a
/// move by its channel method: "nextConfig" starts IosNextConfig. The core
/// only starts a move, so the answer comes at once: MOVE_STARTED, or
/// MOVE_REFUSED when nothing is connected or the move is unknown.
enum CoreMoves {
    private static let moves: [String: () -> Bool] = [
        "nextStep": IosNextStep,
        "previousStep": IosPreviousStep,
        "nextConfig": IosNextConfig,
        "previousConfig": IosPreviousConfig,
    ]

    static func reply(to move: String, _ completionHandler: ((Data?) -> Void)?) {
        let started = moves[move]?() ?? false
        completionHandler?((started ? "MOVE_STARTED" : "MOVE_REFUSED").data(using: .utf8))
    }
}
