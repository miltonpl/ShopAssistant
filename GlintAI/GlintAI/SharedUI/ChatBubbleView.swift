//
//  ChatBubbleView.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 9/29/26.
//

import SwiftUI

/// One chat turn: the query, the reply and, once the reply is done, the products.
struct ChatBubbleView: View {
    let message: ChatMessage
    var onAddToCart: ((Product) -> Void)? = nil

    var body: some View {
        VStack(spacing: 8) {
            bubble(message.userQuery, isUser: true)

            if !message.response.isEmpty {
                bubble(message.response, isUser: false)
            }

            // If the AI tool found store inventory matches, render the inline Carousel
            if !message.isStreaming && !message.products.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Found in Store Inventory:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(message.products) { product in
                                ProductCardView(product: product, onAddToCart: onAddToCart)
                            }
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 4)
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
            }
        }
        .animation(.default, value: message.isStreaming)
    }

    private func bubble(_ text: String, isUser: Bool) -> some View {
        Text(text)
            .font(.body)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isUser ? Color.blue : Color(.systemGray6))
            .foregroundColor(isUser ? .white : .primary)
            .clipShape(ChatBubbleShape(isUser: isUser))
            .frame(maxWidth: .infinity, alignment: isUser ? .trailing : .leading)
    }
}

// 📐 Custom Shape for dynamic message styling (Tailored corners)
struct ChatBubbleShape: Shape {
    let isUser: Bool
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: isUser ?
                [.topLeft, .topRight, .bottomLeft] :
                [.topLeft, .topRight, .bottomRight],
            cornerRadii: CGSize(width: 16, height: 16)
        )
        return Path(path.cgPath)
    }
}
