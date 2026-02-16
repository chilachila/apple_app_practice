import Foundation

public struct DeviceCapability : Sendable {
    public let totalMemoryMB : Int
    public let availableMemoryMB : Int

    public init(totalMemoryMB : Int , availableMemoryMB : Int) {
        self.totalMemoryMB = totalMemoryMB
        self.availableMemoryMB = availableMemoryMB
    }

    /// Get current device capabilities.
    public static var current : DeviceCapability {
        let totalBytes = ProcessInfo.processInfo.physicalMemory
        let totalMB = Int(totalBytes / (1_024 * 1_024))
        // Estimate available as 50% of total (conservative).
        // On iOS, os_proc_available_memory() gives the real number,
        // but it's not available in all contexts.
        let availableMB = totalMB / 2
        return DeviceCapability(totalMemoryMB : totalMB , availableMemoryMB : availableMB)
    }

    public enum ModelSize : Sendable {
        case small // ~1B parameters, ~1-2GB RAM
        case medium // ~3B parameters, ~3-4GB RAM
        case large // ~7B parameters, ~6-8GB RAM
    }

    /// Recommend the largest model that fits comfortably in available memory.
    /// Uses conservative thresholds: model needs ~60% of its size in working memory.
    public var recommendedModelSize : ModelSize {
        if availableMemoryMB >= 6_000 {
            return .large
        } else if availableMemoryMB >= 3_000 {
            return .medium
        } else {
            return .small
        }
    }

    /// Check if a model of the given size (in MB) can be loaded.
    /// Requires model size + 20% headroom to fit in available memory.
    public func canRun(modelSizeMB : Int) -> Bool {
        let required = Int(Double(modelSizeMB) * 1.2)
        return availableMemoryMB >= required
    }
}
