import SwiftUI
import CoreAI
import CoreLogging

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let providerName: String?
}

@Observable
final class ChatViewModel {
    var messages: [ChatMessage] = []
    var inputText = ""
    var isGenerating = false

    private let router: AIRouter

    init() {
        // Configure provider chain: Foundation Models -> MLX -> Cloud
        let providers: [any AIProvider] = [
            FoundationModelProvider(),
            MLXProvider(),
            CloudProvider(isEnabled: { false }) // Disabled until user enables
        ]
        self.router = AIRouter(providers: providers)
    }

    @MainActor
    func send() async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        inputText = ""
        messages.append(ChatMessage(text: text, isUser: true, providerName: nil))
        isGenerating = true

        defer { isGenerating = false }

        let request = AIRequest(prompt: text)

        do {
            let response = try await router.process(request)
            messages.append(ChatMessage(
                text: response.text,
                isUser: false,
                providerName: response.providerName
            ))
        } catch {
            AppLog.ai.logger.error("Chat error: \(error.localizedDescription)")
            messages.append(ChatMessage(
                text: "No AI provider is available yet. This is expected — providers are stubs. Error: \(error.localizedDescription)",
                isUser: false,
                providerName: "system"
            ))
        }
    }
}
