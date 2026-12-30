//
//  StreamingShoppingAgent.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 10/4/26.
//

import Foundation
import FoundationModels

/// Runs the tools in a fixed order, then asks the model to describe the result.
final class StreamingShoppingAgent: Sendable, ShoppingAgentServices {
    /// Caps the length of the model's response.
    private let maximumResponseTokens = 100

    private let session = LanguageModelSession(
        model: .default,
        instructions: "You are Sparky, an AI shopping helper. Keep responses short and conversational."
    )

    func processRequest(_ prompt: String) -> AsyncThrowingStream<AgentEvent, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    // Step 1: Execute Tool A
                    let searchArgs = StoreSearchArguments(searchQuery: prompt)
                    let itemIDs = try await StoreCatalogTool().call(arguments: searchArgs)

                    guard !itemIDs.isEmpty else {
                        continuation.yield(.text("No items match your query for \(prompt)"))
                        continuation.finish()
                        return
                    }

                    // Step 2: Feed Output directly into Tool B Input
                    let priceTool = PriceCheckTool(onProducts: { continuation.yield(.products($0)) })
                    let rawProductJSON = try await priceTool.call(arguments: PriceCheckArgs(itemIDs: itemIDs))

                    // Step 3: Construct prompt with pipeline context
                    let promptWithContext = """
                        User Request: \(prompt)
                        Context Data (Retrieved from Catalog):
                        \(rawProductJSON)

                    Describe the all available items name in the store.
                    """
                    var options = GenerationOptions()
                    options.maximumResponseTokens = maximumResponseTokens

                    let modelStream = session.streamResponse(to: promptWithContext, options: options)
                    for try await fragment in modelStream {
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
