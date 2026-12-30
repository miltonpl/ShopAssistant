import Foundation

/// One chat turn: the user's query and the assistant's reply to it.
struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let userQuery: String
    var response = ""
    var products: [Product] = []
    var isStreaming = true

    /// Appends products, skipping any the turn already has.
    mutating func add(_ newProducts: [Product]) {
        for product in newProducts where !products.contains(where: { $0.id == product.id }) {
            products.append(product)
        }
    }
}
