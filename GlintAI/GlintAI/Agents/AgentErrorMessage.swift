import Foundation
import FoundationModels

/// The user-facing text for an agent failure.
func agentErrorMessage(for error: Error) -> String {
    if case .assetsUnavailable = error as? LanguageModelSession.GenerationError {
        return "❌ Apple Intelligence model assets are downloading or unavailable. Please ensure Apple Intelligence is active in Settings and your device has enough storage."
    }
    return "Error streaming on-device engine: \(error.localizedDescription)"
}
