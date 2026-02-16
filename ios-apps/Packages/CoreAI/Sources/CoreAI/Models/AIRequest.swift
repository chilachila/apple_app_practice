public struct AIRequest : Sendable {
    public let prompt : String
    public let complexity : Complexity
    public let requiresPrivacy : Bool
    public let allowsCloud : Bool

    public init(
        prompt : String ,
        complexity : Complexity = .moderate ,
        requiresPrivacy : Bool = false ,
        allowsCloud : Bool = true
    ) {
        self.prompt = prompt
        self.complexity = complexity
        self.requiresPrivacy = requiresPrivacy
        self.allowsCloud = allowsCloud
    }

    public enum Complexity : Sendable {
        case simple
        case moderate
        case complex
    }
}
