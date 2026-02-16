import CoreLogging
import SwiftUI

@main
struct AIChatApp : App {
    init() {
        AppLog.ai.logger.info("AIChat app launching")
    }

    var body : some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
