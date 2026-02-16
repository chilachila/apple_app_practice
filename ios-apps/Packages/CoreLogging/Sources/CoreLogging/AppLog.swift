import os

// MARK: - AppLogger

public struct AppLogger : Sendable {
    public let subsystem : String
    public let category : String
    public let logger : Logger

    public init(subsystem : String , category : String) {
        self.subsystem = subsystem
        self.category = category
        logger = Logger(subsystem : subsystem , category : category)
    }
}

// MARK: - AppLog

public enum AppLog {
    public static let ai = AppLogger(subsystem : "com.applepractice.coreai" , category : "ai")
    public static let network = AppLogger(subsystem : "com.applepractice.network" , category : "network")
    public static let ui = AppLogger(subsystem : "com.applepractice.ui" , category : "general")
    public static let ads = AppLogger(subsystem : "com.applepractice.ads" , category : "lifecycle")
}
