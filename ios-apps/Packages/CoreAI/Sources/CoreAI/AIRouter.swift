import CoreLogging

// MARK: - AIRouter

public final class AIRouter : Sendable {
    private let providers : [any AIProvider]

    public init(providers : [any AIProvider]) {
        self.providers = providers
    }

    public func process(_ request : AIRequest) async throws -> AIResponse {
        for provider in providers {
            // Skip cloud providers if privacy is required
            if request.requiresPrivacy && !request.allowsCloud {
                if provider is CloudIdentifiable , !(provider is LocalIdentifiable) {
                    continue
                }
            }

            guard await provider.isAvailable else {
                continue
            }

            AppLog.ai.logger.info("Routing to provider: \(provider.providerName)")
            let start = ContinuousClock.now
            let response = try await provider.generate(request)
            let elapsed = start.duration(to : .now)
            AppLog.ai.logger.info("Response from \(provider.providerName): \(response.tokenCount) tokens in \(elapsed)")
            return response
        }

        AppLog.ai.logger.error("No available provider for request")
        throw AIError.noAvailableProvider
    }
}

// MARK: - CloudIdentifiable

/// Marker protocol for cloud-based providers.
public protocol CloudIdentifiable { }

// MARK: - LocalIdentifiable

/// Marker protocol for local/on-device providers.
public protocol LocalIdentifiable { }
