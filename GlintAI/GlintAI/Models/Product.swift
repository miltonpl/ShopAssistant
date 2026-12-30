import Foundation

struct Product: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let category: String
    let price: Double
    let quantity: Int
    let description: String
    let discount: String
}
