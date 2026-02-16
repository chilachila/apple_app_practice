import CoreUI
import SwiftUI

// MARK: - ContentView

struct ContentView : View {
    @State private var viewModel = ChatViewModel()

    var body : some View {
        NavigationStack {
            VStack(spacing : 0) {
                // Chat messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment : .leading , spacing : 12) {
                            ForEach(viewModel.messages) { message in
                                ChatBubble(message : message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of : viewModel.messages.count) {
                        if let last = viewModel.messages.last {
                            proxy.scrollTo(last.id , anchor : .bottom)
                        }
                    }
                }

                Divider()

                // Input bar
                HStack(spacing : 12) {
                    TextField("Ask anything..." , text : $viewModel.inputText)
                        .textFieldStyle(.roundedBorder)
                        .disabled(viewModel.isGenerating)
                        .accessibilityIdentifier("promptInput")

                    Button {
                        Task { await viewModel.send() }
                    } label : {
                        Image(systemName : viewModel.isGenerating ? "stop.circle.fill" : "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.primaryColor)
                    }
                    .disabled(viewModel.inputText.isEmpty && !viewModel.isGenerating)
                    .accessibilityIdentifier("sendButton")
                }
                .padding()
            }
            .navigationTitle("AI Chat")
        }
    }
}

// MARK: - ChatBubble

struct ChatBubble : View {
    let message : ChatMessage

    var body : some View {
        HStack {
            if message.isUser {
                Spacer()
            }

            VStack(alignment : message.isUser ? .trailing : .leading , spacing : 4) {
                Text(message.text)
                    .padding(12)
                    .background(message.isUser ? AppTheme.primaryColor : Color(.systemGray5))
                    .foregroundStyle(message.isUser ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius : AppTheme.cornerRadius))

                if let provider = message.providerName {
                    Text(provider)
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryTextColor)
                }
            }
            .accessibilityIdentifier(message.isUser ? "userMessage" : "responseOutput")

            if !message.isUser {
                Spacer()
            }
        }
    }
}
