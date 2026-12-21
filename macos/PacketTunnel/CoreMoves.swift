import Foundation
import MacDXcore

/// The user's moves through the core's steps and configs. The app names a
/// move by its channel method: "nextConfig" starts MacosNextConfig. The core
/// only starts a move, so the answer comes at once: MOVE_STARTED, or
/// MOVE_REFUSED when nothing is connected or the move is unknown.
enum CoreMoves {
    private static let moves: [String: () -> Bool] = [
        "nextStep": MacosNextStep,
        "previousStep": MacosPreviousStep,
        "nextConfig": MacosNextConfig,
        "previousConfig": MacosPreviousConfig,
    ]

    static func reply(to move: String, _ reply: (String) -> Void) {
        reply(moves[move]?() == true ? "MOVE_STARTED" : "MOVE_REFUSED")
    }
}
