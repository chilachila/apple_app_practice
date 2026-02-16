import CoreLogging

/// On-device LLM inference using mlx-swift.
/// Primary local AI engine — works on iOS 18+ with Apple Silicon.
public final class MLXProvider : AIProvider , LocalIdentifiable , Sendable {
    public let providerName = "mlx-swift"

    public init() { }

    public var isAvailable : Bool {
        get async {
            // TODO: Check if a model is loaded and ready
            // For now, return false until mlx-swift integration
            AppLog.ai.logger.debug("MLXProvider: checking availability — not yet implemented")
            return false
        }
    }

    public func generate(_ request : AIRequest) async throws -> AIResponse {
        AppLog.ai.logger.info("MLXProvider: generating response")
        // TODO: Implement mlx-swift inference
        // 1. Check DeviceCapability for memory
        // 2. Load model if not loaded
        // 3. Run inference
        // 4. Return response with token count and latency
        throw AIError.modelNotLoaded("mlx-swift provider not yet implemented")
    }
}
