import Foundation

public enum AIError: LocalizedError, Sendable {
    case noAvailableProvider
    case modelNotLoaded(String)
    case insufficientMemory(requiredMB: Int, availableMB: Int)
    case generationFailed(underlying: Error)
    case cloudRequestDenied

    public var errorDescription: String? {
        switch self {
        case .noAvailableProvider:
            return "No AI provider is currently available."
        case .modelNotLoaded(let name):
            return "Model '\(name)' is not loaded."
        case .insufficientMemory(let required, let available):
            return "Insufficient memory: \(required)MB required, \(available)MB available."
        case .generationFailed(let error):
            return "Generation failed: \(error.localizedDescription)"
        case .cloudRequestDenied:
            return "Cloud AI request denied — user has not enabled cloud access."
        }
    }
}
