@testable import CoreAI
import Testing

@Test
func deviceCapabilityReturnsMemoryInfo() {
    let capability = DeviceCapability.current
    #expect(capability.totalMemoryMB > 0)
    #expect(capability.availableMemoryMB > 0)
    #expect(capability.availableMemoryMB <= capability.totalMemoryMB)
}

@Test
func deviceCapabilityRecommendsModelSize() {
    // 2GB available -> should recommend 1B model
    let low = DeviceCapability(totalMemoryMB : 4_096 , availableMemoryMB : 2_048)
    #expect(low.recommendedModelSize == .small)

    // 4GB available -> should recommend 3B model
    let mid = DeviceCapability(totalMemoryMB : 8_192 , availableMemoryMB : 4_096)
    #expect(mid.recommendedModelSize == .medium)

    // 8GB+ available -> should recommend 7B model
    let high = DeviceCapability(totalMemoryMB : 16_384 , availableMemoryMB : 8_192)
    #expect(high.recommendedModelSize == .large)
}

@Test
func deviceCapabilityCanRunModel() {
    let cap = DeviceCapability(totalMemoryMB : 8_192 , availableMemoryMB : 4_096)
    #expect(cap.canRun(modelSizeMB : 2_000) == true)
    #expect(cap.canRun(modelSizeMB : 5_000) == false)
}
