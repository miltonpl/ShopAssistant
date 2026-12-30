//
//  AutonomousShoppingAgent.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 10/8/26.
//

import Foundation
import FoundationModels

/// Lets the model decide which tools to call and in what order.
class AutonomousShoppingAgent: ShoppingAgentServices {
    private let session: LanguageModelSession
    private let relay: ProductRelay

    init() {
        // The tool lives as long as the session, so it reports to a relay
        // that each request points at its own stream.
        let relay = ProductRelay()
        self.relay = relay
        self.session = LanguageModelSession(
            model: .default,
            tools: [StoreCatalogTool(), PriceCheckTool(onProducts: { relay.handler?($0) })]
        )
    }

    func processRequest(_ prompt: String) -> AsyncThrowingStream<AgentEvent, Error> {
        AsyncThrowingStream { continuation in
            relay.handler = { continuation.yield(.products($0)) }
            let task = Task {
                do {
                    for try await fragment in session.streamResponse(to: prompt) {
                        continuation.yield(.text(fragment.content))
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

private final class ProductRelay {
    var handler: (([Product]) -> Void)?
}
