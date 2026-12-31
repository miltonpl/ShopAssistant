//
//  ContentView.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 9/29/26.
//

import ComposableArchitecture
import SwiftUI

struct ContentView: View {
    // One store for the app, so the TCA chat history survives navigation
    @State private var store = Store(
        initialState: ChatAgentFeature.State(),
        reducer: {
            ChatAgentFeature()
        }
    )

    // One cart API for the app, so the cart survives navigation
    @State private var cartAPI: any CartAPI = CartAPIImpl()

    var body: some View {
        WelcomeView(cartAPI: cartAPI)
            .environment(store)
    }
}

#Preview {
    ContentView()
}
