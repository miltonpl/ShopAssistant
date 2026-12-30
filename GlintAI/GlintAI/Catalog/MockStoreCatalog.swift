//
//  MockStoreCatalog.swift
//  GlintAI
//
//  Created by Milton Palaguachi on 9/29/26.
//

import Foundation

// Quick mock store catalog for the demo
struct MockStoreCatalog {
    static let items = [
        Product(
            id: "SKU-1001",
            name: "Dino Party Plates (10pk)",
            category: "Party Supplies",
            price: 12.99,
            quantity: 1,
            description: "Green dinosaur themed sturdy paper plates.",
            discount: "10%"
        ),
        Product(
            id: "SKU-10012",
            name: "Green Napkins (50pk)",
            category: "Party Supplies",
            price: 4.50,
            quantity: 1,
            description: "Dark green cocktail napkins matching a jungle theme.",
        discount: "none"
        ),
        Product(
            id: "SKU-10013",
            name: "Dinosaur Cake Topper",
            category: "Bakery", price: 8.99,
            quantity: 1,
            description: "T-Rex sparkling cake topper decoration.",
            discount: "2%"
        ),
        Product(
            id: "SKU-10014",
            name: "Taco Shells (12pk)",
            category: "Pantry", price: 3.29,
            quantity: 1,
            description: "Crunchy corn taco shells.",
            discount: "none"
        ),
        Product(
            id: "SKU-10015",
            name: "Mild Taco Seasoning",
            category: "Pantry",
            price: 1.19,
            quantity: 1,
            description: "Classic Mexican spice mix blend.",
            discount: "20%"
        )
    ]
    
    /// Returns the items sharing words with the query, best match first.
    static func search(query: String) -> [Product] {
        let terms = Set(keywords(in: query))
        let scored = items.map { item in
            let words = keywords(in: "\(item.name) \(item.description) \(item.category)")
            let score = terms.filter { term in
                // Longer terms also match as prefixes: "dino" finds "dinosaur".
                words.contains { $0 == term || (term.count >= 4 && $0.hasPrefix(term)) }
            }.count
            return (item: item, score: score)
        }
        return scored.filter { $0.score > 0 }
            .sorted { $0.score > $1.score }
            .map(\.item)
    }

    private static let fillerWords: Set<String> = [
        "and", "any", "are", "buy", "can", "find", "for", "get", "have", "item",
        "looking", "need", "show", "some", "store", "that", "the", "want", "with", "you"
    ]

    /// Lowercased, singular words without short and filler words.
    private static func keywords(in text: String) -> [String] {
        text.lowercased()
            .split { !$0.isLetter && !$0.isNumber }
            .map { singular(String($0)) }
            .filter { $0.count >= 3 && !fillerWords.contains($0) }
    }

    private static func singular(_ word: String) -> String {
        if word.count > 4, word.hasSuffix("ies") { return word.dropLast(3) + "y" }
        if word.count > 3, word.hasSuffix("s"), !word.hasSuffix("ss") { return String(word.dropLast()) }
        return word
    }

    static func priceLookUp(itemIDs: [String]) async -> [Product] {
        var seen = Set<String>()
        return itemIDs
            .filter { seen.insert($0).inserted }
            .compactMap { id in items.first { $0.id == id } }
    }
}
