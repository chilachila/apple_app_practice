import CoreLogging

/// Apple Foundation Models provider — available on iOS 26+ only.
/// Uses Apple's built-in ~3B on-device model.
/// Free, instant, no model loading required.
public final class FoundationModelProvider : AIProvider , LocalIdentifiable , Sendable {
    public let providerName = "foundation-models"

    public init() { }

    public var isAvailable : Bool {
        get async {
            // Foundation Models requires iOS 26+
            guard #available(iOS 26 , *) else {
                return false
            }
            // TODO: Check FoundationModelService.isAvailable
            // For now, return false until iOS 26 SDK integration
            AppLog.ai.logger.debug("FoundationModelProvider: iOS 26 detected, but SDK not yet integrated")
            return false
        }
    }

    public func generate(_ request : AIRequest) async throws -> AIResponse {
        guard #available(iOS 26 , *) else {
            throw AIError.noAvailableProvider
        }
        AppLog.ai.logger.info("FoundationModelProvider: generating response")
        // TODO: Implement Foundation Models integration
        // 1. Create LanguageModelSession
        // 2. Use @Generable for structured output if needed
        // 3. Return response
        throw AIError.modelNotLoaded("Foundation Models provider not yet implemented")
    }
}
