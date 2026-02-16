@testable import CoreAI
import Testing

@Test
func routerUsesFirstAvailableProvider() async throws {
    let provider = StubProvider(name : "stub" , available : true , response : "hello")
    let router = AIRouter(providers : [provider])
    let request = AIRequest(prompt : "test")
    let response = try await router.process(request)
    #expect(response.text == "hello")
    #expect(response.providerName == "stub")
}

@Test
func routerSkipsUnavailableProviders() async throws {
    let unavailable = StubProvider(name : "down" , available : false , response : "nope")
    let available = StubProvider(name : "up" , available : true , response : "yes")
    let router = AIRouter(providers : [unavailable , available])
    let request = AIRequest(prompt : "test")
    let response = try await router.process(request)
    #expect(response.providerName == "up")
}

@Test
func routerThrowsWhenNoProvidersAvailable() async {
    let unavailable = StubProvider(name : "down" , available : false , response : "nope")
    let router = AIRouter(providers : [unavailable])
    let request = AIRequest(prompt : "test")
    await #expect(throws : AIError.self) {
        try await router.process(request)
    }
}

@Test
func routerRespectsPrivacyRequirement() async throws {
    let cloud = CloudStubProvider(name : "cloud" , available : true , response : "cloud")
    let local = LocalStubProvider(name : "local" , available : true , response : "local")
    let router = AIRouter(providers : [cloud , local])
    let request = AIRequest(prompt : "test" , requiresPrivacy : true , allowsCloud : false)
    let response = try await router.process(request)
    #expect(response.providerName == "local")
}

// MARK: - StubProvider

/// Test helpers
struct StubProvider : AIProvider , CloudIdentifiable , LocalIdentifiable {
    let name : String
    let available : Bool
    let response : String
    var isLocal : Bool = true

    var providerName : String {
        name
    }

    var isAvailable : Bool {
        get async { available }
    }

    func generate(_ request : AIRequest) async throws -> AIResponse {
        AIResponse(text : response , providerName : name , tokenCount : 1 , latencyMs : 1)
    }
}

// MARK: - CloudStubProvider

/// Cloud-only stub for privacy tests
struct CloudStubProvider : AIProvider , CloudIdentifiable {
    let name : String
    let available : Bool
    let response : String

    var providerName : String {
        name
    }

    var isAvailable : Bool {
        get async { available }
    }

    func generate(_ request : AIRequest) async throws -> AIResponse {
        AIResponse(text : response , providerName : name , tokenCount : 1 , latencyMs : 1)
    }
}

// MARK: - LocalStubProvider

struct LocalStubProvider : AIProvider , LocalIdentifiable {
    let name : String
    let available : Bool
    let response : String

    var providerName : String {
        name
    }

    var isAvailable : Bool {
        get async { available }
    }

    func generate(_ request : AIRequest) async throws -> AIResponse {
        AIResponse(text : response , providerName : name , tokenCount : 1 , latencyMs : 1)
    }
}
