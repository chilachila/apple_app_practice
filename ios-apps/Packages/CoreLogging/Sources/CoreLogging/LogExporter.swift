import Foundation
import os

public enum LogExporter {
    /// Returns the predicate string for filtering os_log to this app's subsystems.
    /// Use with: `xcrun simctl spawn booted log stream --predicate '<result>'`
    public static var appLogPredicate : String {
        "subsystem BEGINSWITH \"com.applepractice\""
    }

    /// All subsystem prefixes used by the app. Useful for log filtering.
    public static var subsystems : [String] {
        [
            "com.applepractice.coreai" ,
            "com.applepractice.network" ,
            "com.applepractice.ui" ,
            "com.applepractice.ads" ,
        ]
    }
}
