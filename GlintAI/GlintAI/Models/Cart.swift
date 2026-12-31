import Foundation

/// A product in the cart and how many of it.
struct CartItem: Identifiable, Equatable, Sendable {
    /// Identifies this cart line, separately from the product's SKU.
    let id = UUID()
    let product: Product
    var quantity = 1
}

/// The items the user intends to buy, in the order they were first added.
struct Cart: Identifiable, Equatable, Sendable {
    let id = UUID()
    let dateCreated = Date()
    var items: [CartItem] = []

    /// The number of units across all lines.
    var itemCount: Int { items.reduce(0) { $0 + $1.quantity } }
}
