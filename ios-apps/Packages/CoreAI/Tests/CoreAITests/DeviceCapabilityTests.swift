import Testing
@testable import CoreAI

@Test func deviceCapabilityReturnsMemoryInfo() {
    let capability = DeviceCapability.current
    #expect(capability.totalMemoryMB > 0)
    #expect(capability.availableMemoryMB > 0)
    #expect(capability.availableMemoryMB <= capability.totalMemoryMB)
}

@Test func deviceCapabilityRecommendsModelSize() {
    // 2GB available -> should recommend 1B model
    let low = DeviceCapability(totalMemoryMB: 4096, availableMemoryMB: 2048)
    #expect(low.recommendedModelSize == .small)

    // 4GB available -> should recommend 3B model
    let mid = DeviceCapability(totalMemoryMB: 8192, availableMemoryMB: 4096)
    #expect(mid.recommendedModelSize == .medium)

    // 8GB+ available -> should recommend 7B model
    let high = DeviceCapability(totalMemoryMB: 16384, availableMemoryMB: 8192)
    #expect(high.recommendedModelSize == .large)
}

@Test func deviceCapabilityCanRunModel() {
    let cap = DeviceCapability(totalMemoryMB: 8192, availableMemoryMB: 4096)
    #expect(cap.canRun(modelSizeMB: 2000) == true)
    #expect(cap.canRun(modelSizeMB: 5000) == false)
}
