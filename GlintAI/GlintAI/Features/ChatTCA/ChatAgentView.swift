//
//  ChatAgentView.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 10/17/26.
//

import ComposableArchitecture
import SwiftUI

struct ChatAgentView: View {
    // Automatically pull the store out of the SwiftUI envirenment
    @Environment(StoreOf<ChatAgentFeature>.self) var store
    // Define the focus state binding
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                List(store.messages) { message in
                    ChatBubbleView(message: message)
                        .id(message.id) // Ensure each row can be target by its ID
                        .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                .onChange(of: store.messages.count) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: store.messages.last?.response) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: store.messages.last?.isStreaming) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
            }

            // Input Controls layout line
            HStack {
                TextField(
                    "Ask Sparky something...",
                    text: Binding(
                        get: { store.currentInput },
                        set: { store.send(.inputChanged($0)) }
                    )
                )
                .textFieldStyle(.roundedBorder)
                .focused($isInputFocused)

                Button(action: {
                    isInputFocused = false
                    store.send(.sendButtonTapped)
                }, label: {
                    if store.isStreaming {
                        ProgressView()
                    } else {
                        Image(systemName: "arrow.up.circle.fill").font(.title2)
                    }
                })
                .disabled(store.isStreaming || store.currentInput.isEmpty)
            }
            .padding()
        }
        .navigationTitle("Sparky")
        .navigationBarTitleDisplayMode(.inline)
    }
    // helper function to safety scroll to the lastest message ID
    private func scrollToBottom(proxy: ScrollViewProxy) {
        if let lastMessage = store.messages.last {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

#Preview {
    let store =  Store(
        initialState: ChatAgentFeature.State(),
        reducer: {
            // 1. Specify the feature reducer running this enviroment
            ChatAgentFeature()
        }, withDependencies: { dependency in
            // 2. Inject your preview agent dependency override here
            dependency.shoppingAgent = ShoppingAgentClient.previewValue
        }
    )

    ChatAgentView().environment(store)
}
