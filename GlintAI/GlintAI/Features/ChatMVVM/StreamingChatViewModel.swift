//
//  StreamingChatViewModel.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 9/29/26.
//

import SwiftUI

@MainActor
@Observable
final class StreamingChatViewModel {
    var messages: [ChatMessage] = []
    var currentInput: String = ""
    var autonomousAgent: Bool = false {
        didSet {
            if autonomousAgent != oldValue {
                updateAgent()
            }
        }
    }

    @ObservationIgnored
    private var agent: ShoppingAgentServices = StreamingShoppingAgent()
    @ObservationIgnored
    private var activeTask: Task<Void, Never>?

    /// A request is in progress.
    var isResponding: Bool { messages.last?.isStreaming == true }

    /// A request is in progress and no text has arrived yet.
    var isWaitingForReply: Bool { isResponding && messages.last?.response.isEmpty == true }

    func handleSend() {
        let prompt = currentInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty, !isResponding else { return }

        currentInput = ""
        let message = ChatMessage(userQuery: prompt)
        messages.append(message)

        let events = agent.processRequest(prompt)
        activeTask = Task {
            await consume(events, into: message.id)
        }
    }

    func cancel() {
        activeTask?.cancel()
    }

    private func updateAgent() {
        cancel()
        agent = autonomousAgent ? AutonomousShoppingAgent() : StreamingShoppingAgent()
    }

    private func consume(_ events: AsyncThrowingStream<AgentEvent, Error>, into id: ChatMessage.ID) async {
        do {
            for try await event in events {
                switch event {
                case let .text(text):
                    update(id) { $0.response = text }
                case let .products(products):
                    update(id) { $0.add(products) }
                }
            }
            // A canceled stream ends without throwing.
            try Task.checkCancellation()
        } catch is CancellationError {
            update(id) {
                $0.response = "[Canceled]"
                $0.products = []
            }
        } catch {
            update(id) {
                $0.response = agentErrorMessage(for: error)
                $0.products = []
            }
        }
        update(id) { $0.isStreaming = false }
    }

    private func update(_ id: ChatMessage.ID, _ change: (inout ChatMessage) -> Void) {
        guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
        change(&messages[index])
    }
}
