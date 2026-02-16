import Testing
@testable import CoreLogging

@Test func appLogSubsystemsAreDefined() {
    // Verify all loggers exist and have correct subsystems
    #expect(AppLog.ai.subsystem == "com.applepractice.coreai")
    #expect(AppLog.network.subsystem == "com.applepractice.network")
    #expect(AppLog.ui.subsystem == "com.applepractice.ui")
    #expect(AppLog.ads.subsystem == "com.applepractice.ads")
}

@Test func appLogCategoriesAreCorrect() {
    #expect(AppLog.ai.category == "ai")
    #expect(AppLog.network.category == "network")
    #expect(AppLog.ui.category == "general")
    #expect(AppLog.ads.category == "lifecycle")
}
