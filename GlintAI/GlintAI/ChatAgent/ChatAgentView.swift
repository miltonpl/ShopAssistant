//
//  ChatAgentView.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 10/17/26.
//

import ComposableArchitecture
import SwiftUI

struct ChatAgentView: View {
//    let store: StoreOf<ChatAgentFeature>
    // Automatically pull the store out of the SwiftUI envirenment
    @Environment(StoreOf<ChatAgentFeature>.self) var store
    // Define the focus state binding
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        // 1. Add Perception Tracking to guarantee layout row reference on mutations
        // 🔍 ADD THIS PRINT:
        let _ = print("🔄 View body re-evaluated! Current product count: \(store.messages.count)")
        VStack(spacing: 0) { // Clear layout padding loops
            // 1. Wrap the list in a ScrollViewReader
            ScrollViewReader { proxy in
                List(store.messages) { message in
                    ItemRow(message: message)
                        .id(message.id) // Ensure each row can be target by its ID
                }
                .listStyle(.plain)
                .onChange(of: store.messages.count) { oldValue, newValue in
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: store.messages.last?.assistantResponse) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: store.messages.last?.products.count) { _, _ in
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
        // Starts the backing catalog AsyncStream observation loop immediately
        .task { await store.send(.task).finish() }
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

struct ItemRow: View {
    let message: Message

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Spacer(minLength: 60)
                Text(message.userQuery)
                    .font(.body)
                    .padding(12)
                    .background(Color.blue )
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(message.assistantResponse)
                        .font(.body)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                Spacer(minLength: 60)
            }
           

            // Horizontal drawer that naturally expands as the agent tools discover products
            Group {
                if !message.products.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(message.products) { product in
                                ItemView(product: product)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: 150)
                    .background(Color.red.opacity(0.1))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.default, value: message.products)
        }
    }
}
struct ItemView: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 4){
            Text(product.name).font(.subheadline)
            Text(product.description).font(.caption2).lineLimit(2)
            Text(String(format: "$%.2f", product.price)).font(.callout).bold()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerRelativeFrame(.horizontal) { length, axis in
            length/2 // Set the width to exaclty half of the available container width
        }
        .background(Color.blue.opacity(0.2))
        .foregroundStyle(.primary)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        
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

/*
 1. Store(initialState: ...): We wrap the feature inside a Store shell, setting up an empty starting state (ChatAgentFeature.State()).
 2. withDependencies: Instead of passing the dependency into the Reducer struct as a parameter, TCA uses Swift's native dependency injection environment. The trailing withDependencies block allows you to intercept the macro environment and swap out the live agent for your mock previewValue cleanly.
 This setup allows your canvas preview to instantly render without launching any heavy real-world execution pipelines!
 Does the canvas live preview load up correctly now with this Store declaration, or are you encountering any type resolution errors with the previewValue mock structure?
 */
