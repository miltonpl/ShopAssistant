//
//  ChatAgentFeature.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 10/17/26.
//

import ComposableArchitecture
import Foundation

@Reducer
struct ChatAgentFeature {
    @ObservableState
    struct State: Equatable {
        var currentInput = ""
        var isStreaming = false
        var messages: IdentifiedArrayOf<ChatMessage> = []
        /// A request is in progress.

        /// A request is in progress and no text has arrived yet.
        var isWaitingForReply: Bool { isStreaming && messages.last?.response.isEmpty == true }

    }

    enum Action {
        case inputChanged(String)
        case sendButtonTapped
        case agentEventReceived(AgentEvent)
        case streamFinished(Result<Void, Error>)
    }

    nonisolated private enum CancelID { case request }

    @Dependency(\.shoppingAgent) var shoppingAgent

    var body: some Reducer<State, Action> {
        Reduce<State, Action> { state, action in
            switch action {
            case let .inputChanged(input):
                state.currentInput = input
                return .none

            case .sendButtonTapped:
                let prompt = state.currentInput.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !prompt.isEmpty, !state.isStreaming else { return .none }
                state.currentInput = ""
                state.isStreaming = true
                state.messages.append(ChatMessage(userQuery: prompt))

                let processRequest = shoppingAgent.processRequest
                return .run { send in
                    do {
                        for try await event in processRequest(prompt) {
                            await send(.agentEventReceived(event))
                        }
                        await send(.streamFinished(.success(())))
                    } catch {
                        await send(.streamFinished(.failure(error)))
                    }
                }
                .cancellable(id: CancelID.request, cancelInFlight: true)

            case let .agentEventReceived(event):
                guard let id = state.messages.ids.last else { return .none }
                switch event {
                case let .text(text):
                    state.messages[id: id]?.response = text
                case let .products(products):
                    state.messages[id: id]?.add(products)
                }
                return .none

            case let .streamFinished(result):
                state.isStreaming = false
                guard let id = state.messages.ids.last else { return .none }
                state.messages[id: id]?.isStreaming = false
                if case let .failure(error) = result {
                    state.messages[id: id]?.response = agentErrorMessage(for: error)
                    state.messages[id: id]?.products = []
                }
                return .none
            }
        }
    }
}
