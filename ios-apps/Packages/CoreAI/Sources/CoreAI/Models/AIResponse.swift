public struct AIResponse : Sendable {
    public let text : String
    public let providerName : String
    public let tokenCount : Int
    public let latencyMs : Int

    public init(
        text : String ,
        providerName : String ,
        tokenCount : Int ,
        latencyMs : Int
    ) {
        self.text = text
        self.providerName = providerName
        self.tokenCount = tokenCount
        self.latencyMs = latencyMs
    }
}
