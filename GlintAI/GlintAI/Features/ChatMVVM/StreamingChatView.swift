//
//  StreamingChatView.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 9/29/26.
//

import SwiftUI

struct StreamingChatView: View {
    @State private var viewModel: StreamingChatViewModel
    @State private var isShowingCartOptions = false
    @FocusState private var isFocus: Bool

    init(cartAPI: any CartAPI) {
        _viewModel = State(initialValue: StreamingChatViewModel(cartAPI: cartAPI))
    }

    var body: some View {
        VStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        ForEach(viewModel.messages) { message in
                            ChatBubbleView(message: message) { product in
                                Task { await viewModel.addToCart(product) }
                            }
                                .id(message.id) // Crucial anchor for auto-scroll tracking
                        }
                        
                        if viewModel.isWaitingForReply {
                            TypingIndicatorView()
                        }
                    }
                    .padding()
                }
                .scrollDismissesKeyboard(.interactively)
                .contentShape(Rectangle())
                .onTapGesture(perform: {
                    isFocus = false
                })
                // RECRUITER FLEX: Auto-scrolling on character changes rather than just message count
                .onChange(of: viewModel.messages.last, {
                    if let lastMessage = viewModel.messages.last {
                        // Keeps the latest text tokens pinned to the bottom of the screen flawlessly
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                })
            }
            
            // Input panel
            HStack {
                TextField("What are we planning today?", text: $viewModel.currentInput)
                    .focused($isFocus)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 4)
                Button {
                    viewModel.handleSend()
                    isFocus = false
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.blue)
                }
                .disabled(viewModel.isResponding)
            }
            .padding()
            .background(.thinMaterial)
        }
        .onDisappear { viewModel.cancel() }
        .navigationTitle("⚡ Live AI Stream")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.loadCart() }
        .alert(
            "Cart",
            isPresented: Binding(
                get: { viewModel.cartErrorMessage != nil },
                set: { if !$0 { viewModel.cartErrorMessage = nil } }
            )
        ) {
        } message: {
            Text(viewModel.cartErrorMessage ?? "")
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    isShowingCartOptions = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "cart")
                        if viewModel.cartItemCount > 0 {
                            Text("\(viewModel.cartItemCount)")
                                .font(.footnote.bold())
                                .monospacedDigit()
                        }
                    }
                }
                .accessibilityLabel("Cart, \(viewModel.cartItemCount) items")
                .confirmationDialog("Cart", isPresented: $isShowingCartOptions) {
                    Button("Delete Cart", role: .destructive) {
                        Task { await viewModel.deleteCart() }
                    }
                    .disabled(viewModel.cart == nil)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // Manually toggle your view model's state
                    viewModel.autonomousAgent.toggle()
                } label: {
                    HStack(spacing: 6) {
                        // 💡 Fixed: Added the dot to "power.circle"
                        Image(systemName: viewModel.autonomousAgent ? "power.circle.fill" : "power.circle")
                        
                        Text(viewModel.autonomousAgent ? "Autonomous On" : "Autonomous Off")
                            .font(.footnote) // Small font fits perfectly in inline bars
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    // Optional: Keeps the look of a capsule-style button
                    .background(viewModel.autonomousAgent ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
                // Tint color for the icon/text
                .tint(viewModel.autonomousAgent ? .green : .secondary)
            }
        }
    }
}
