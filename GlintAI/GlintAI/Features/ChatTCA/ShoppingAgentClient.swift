//
//  ShoppingAgentClient.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 10/17/26.
//

import ComposableArchitecture
import Foundation

@DependencyClient
struct ShoppingAgentClient: Sendable {
    /// Streams the text and products for one prompt.
    var processRequest: @Sendable (_ prompt: String) -> AsyncThrowingStream<AgentEvent, Error> = { _ in .finished() }
}

// The live agent sits behind a DependencyKey so previews and tests can swap it.
extension ShoppingAgentClient: DependencyKey {
    static let liveValue: ShoppingAgentClient = {
        let agent = StreamingShoppingAgent()
        return ShoppingAgentClient(
            processRequest: { prompt in agent.processRequest(prompt) }
        )
    }()

    // For SwiftUI previews, without making live LLM calls
    static let previewValue = ShoppingAgentClient(
        processRequest: { _ in
            AsyncThrowingStream { continuation in
                continuation.yield(.text("Hi"))
                continuation.yield(.text("Hi, I found some"))
                continuation.yield(
                    .products([
                        Product(
                            id: "1",
                            name: "Potatoes",
                            category: "Grocery",
                            price: 2.99,
                            quantity: 1,
                            description: "5 LB potatoes",
                            discount: "25%"
                        )
                    ])
                )
                continuation.yield(.text("Hi, I found some great items for you."))
                continuation.finish()
            }
        }
    )
}

extension DependencyValues {
    var shoppingAgent: ShoppingAgentClient {
        get { self[ShoppingAgentClient.self] }
        set { self[ShoppingAgentClient.self] = newValue }
    }
}
