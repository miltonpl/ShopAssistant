import Foundation

enum CartError: Error, Equatable {
    case itemNotFound
}

/// Creates, reads and changes the user's shopping cart.
///
/// Every call is asynchronous and can fail, so a back end can implement it.
protocol CartAPI: Sendable {
    /// Creates an empty cart, or returns the existing one with its items.
    @discardableResult
    func createCart() async throws -> Cart

    /// The current cart, or `nil` if there is none.
    func getCart() async throws -> Cart?

    /// Adds one of the product, creating the cart if needed.
    @discardableResult
    func add(_ product: Product) async throws -> Cart

    /// Removes the item, whatever its quantity.
    @discardableResult
    func remove(itemID: CartItem.ID) async throws -> Cart

    /// Increases (positive) or decreases (negative) an item's quantity.
    /// The item is removed if its quantity drops to zero or below.
    @discardableResult
    func updateQuantity(itemID: CartItem.ID, by delta: Int) async throws -> Cart

    /// Discards the cart and its items.
    func deleteCart() async throws
}
