import CoreLogging
import Foundation

/// Downloads and verifies ML models for local inference.
/// Currently a stub — will be implemented when mlx-swift integration begins.
public actor ModelDownloader {
    private let modelsDirectory : URL

    public init(modelsDirectory : URL) {
        self.modelsDirectory = modelsDirectory
    }

    /// Download a model from a URL to local storage.
    /// - Returns: Local file URL of the downloaded model.
    public func download(from remoteURL : URL , modelId : String) async throws -> URL {
        AppLog.ai.logger.info("ModelDownloader: download requested for \(modelId)")
        // TODO: Implement actual download with progress tracking
        // - Download to temp file
        // - Verify checksum
        // - Move to modelsDirectory
        // - Update ModelRegistry
        throw AIError.modelNotLoaded("Download not yet implemented for \(modelId)")
    }

    /// Check if a model is already downloaded locally.
    public func isDownloaded(modelId : String) -> Bool {
        let modelPath = modelsDirectory.appendingPathComponent(modelId)
        return FileManager.default.fileExists(atPath : modelPath.path)
    }
}
