@testable import CoreAI
import Testing

@Test
func registryStartsEmpty() {
    let registry = ModelRegistry()
    #expect(registry.availableModels.isEmpty)
}

@Test
func registryTracksModels() {
    var registry = ModelRegistry()
    let model = ModelInfo(
        id : "test-model" ,
        name : "Test Model 1B" ,
        sizeMB : 1_200 ,
        modelSize : .small ,
        format : .mlx
    )
    registry.register(model)
    #expect(registry.availableModels.count == 1)
    #expect(registry.availableModels.first?.id == "test-model")
}

@Test
func registryFindsModelById() {
    var registry = ModelRegistry()
    let model = ModelInfo(
        id : "phi-3" ,
        name : "Phi-3 Mini" ,
        sizeMB : 2_400 ,
        modelSize : .medium ,
        format : .mlx
    )
    registry.register(model)
    #expect(registry.model(withId : "phi-3") != nil)
    #expect(registry.model(withId : "nonexistent") == nil)
}

@Test
func registryRemovesModels() {
    var registry = ModelRegistry()
    let model = ModelInfo(
        id : "test" ,
        name : "Test" ,
        sizeMB : 100 ,
        modelSize : .small ,
        format : .mlx
    )
    registry.register(model)
    registry.remove(id : "test")
    #expect(registry.availableModels.isEmpty)
}
