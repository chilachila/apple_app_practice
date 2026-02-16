import CoreLogging

/// Cloud-based LLM provider (e.g., OpenAI, Anthropic).
/// Used as fallback when local inference is unavailable.
/// Requires explicit user consent.
public final class CloudProvider : AIProvider , CloudIdentifiable , Sendable {
    public let providerName = "cloud"
    private let isEnabled : @Sendable () -> Bool

    /// - Parameter isEnabled: Closure that checks if the user has enabled cloud AI.
    public init(isEnabled : @escaping @Sendable () -> Bool) {
        self.isEnabled = isEnabled
    }

    public var isAvailable : Bool {
        get async {
            guard isEnabled() else {
                AppLog.ai.logger.debug("CloudProvider: disabled by user settings")
                return false
            }
            // TODO: Check network reachability
            return true
        }
    }

    public func generate(_ request : AIRequest) async throws -> AIResponse {
        guard isEnabled() else {
            throw AIError.cloudRequestDenied
        }
        AppLog.ai.logger.info("CloudProvider: generating response via cloud API")
        // TODO: Implement actual API call
        // 1. Build request payload
        // 2. Send to configured endpoint
        // 3. Parse response
        // 4. Return with token count and latency
        throw AIError.modelNotLoaded("Cloud provider not yet implemented")
    }
}
