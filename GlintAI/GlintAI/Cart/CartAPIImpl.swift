import Foundation

/// A mock that keeps one cart in memory.
actor CartAPIImpl: CartAPI {
    private var cart: Cart?

    @discardableResult
    func createCart() async throws -> Cart {
        currentOrNewCart()
    }

    func getCart() async throws -> Cart? {
        cart
    }

    @discardableResult
    func add(_ product: Product) async throws -> Cart {
        var updated = currentOrNewCart()
        if let index = updated.items.firstIndex(where: { $0.product.id == product.id }) {
            updated.items[index].quantity += 1
        } else {
            updated.items.append(CartItem(product: product))
        }
        cart = updated
        return updated
    }

    @discardableResult
    func remove(itemID: CartItem.ID) async throws -> Cart {
        try change(itemID) { items, index in
            items.remove(at: index)
        }
    }

    @discardableResult
    func updateQuantity(itemID: CartItem.ID, by delta: Int) async throws -> Cart {
        try change(itemID) { items, index in
            items[index].quantity += delta
            if items[index].quantity <= 0 {
                items.remove(at: index)
            }
        }
    }

    func deleteCart() async throws {
        cart = nil
    }

    private func currentOrNewCart() -> Cart {
        if let cart { return cart }
        let newCart = Cart(items: [])
        cart = newCart
        return newCart
    }

    /// Changes the line with the given identifier and returns the updated cart.
    private func change(_ itemID: CartItem.ID, _ body: (inout [CartItem], Int) -> Void) throws -> Cart {
        guard var updated = cart, let index = updated.items.firstIndex(where: { $0.id == itemID }) else {
            throw CartError.itemNotFound
        }
        body(&updated.items, index)
        cart = updated
        return updated
    }
}
