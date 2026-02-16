public protocol AIProvider : Sendable {
    var isAvailable : Bool { get async }
    var providerName : String { get }
    func generate(_ request : AIRequest) async throws -> AIResponse
}
