@testable import CoreAI
import Testing

@Test
func aiRequestHasRequiredProperties() {
    let request = AIRequest(
        prompt : "Hello" ,
        complexity : .simple ,
        requiresPrivacy : true ,
        allowsCloud : false
    )
    #expect(request.prompt == "Hello")
    #expect(request.complexity == .simple)
    #expect(request.requiresPrivacy == true)
    #expect(request.allowsCloud == false)
}

@Test
func aiResponseHasRequiredProperties() {
    let response = AIResponse(
        text : "Hi there" ,
        providerName : "test" ,
        tokenCount : 5 ,
        latencyMs : 100
    )
    #expect(response.text == "Hi there")
    #expect(response.providerName == "test")
    #expect(response.tokenCount == 5)
}

@Test
func aiErrorCases() {
    let error = AIError.noAvailableProvider
    #expect(error.localizedDescription.contains("No AI provider"))
}

@Test
func complexityLevels() {
    #expect(AIRequest.Complexity.simple != AIRequest.Complexity.moderate)
    #expect(AIRequest.Complexity.moderate != AIRequest.Complexity.complex)
}

@Test
func aiProviderProtocolIsAccessible() {
    // Verify the protocol is public and has the right shape
    // We create a mock to test against
    let mock = MockProvider()
    #expect(mock.providerName == "mock")
}

// MARK: - MockProvider

struct MockProvider : AIProvider {
    var providerName : String {
        "mock"
    }

    var isAvailable : Bool {
        get async { true }
    }

    func generate(_ request : AIRequest) async throws -> AIResponse {
        AIResponse(
            text : "mock response" ,
            providerName : providerName ,
            tokenCount : 2 ,
            latencyMs : 1
        )
    }
}
