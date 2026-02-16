import Foundation

// MARK: - ModelInfo

public struct ModelInfo : Sendable , Identifiable {
    public let id : String
    public let name : String
    public let sizeMB : Int
    public let modelSize : DeviceCapability.ModelSize
    public let format : ModelFormat

    public init(
        id : String ,
        name : String ,
        sizeMB : Int ,
        modelSize : DeviceCapability.ModelSize ,
        format : ModelFormat
    ) {
        self.id = id
        self.name = name
        self.sizeMB = sizeMB
        self.modelSize = modelSize
        self.format = format
    }

    public enum ModelFormat : Sendable {
        case mlx
        case coreML
    }
}

// MARK: - ModelRegistry

public struct ModelRegistry : Sendable {
    private var models : [String : ModelInfo] = [:]

    public init() { }

    public var availableModels : [ModelInfo] {
        Array(models.values)
    }

    public mutating func register(_ model : ModelInfo) {
        models[model.id] = model
    }

    public func model(withId id : String) -> ModelInfo? {
        models[id]
    }

    public mutating func remove(id : String) {
        models.removeValue(forKey : id)
    }
}
