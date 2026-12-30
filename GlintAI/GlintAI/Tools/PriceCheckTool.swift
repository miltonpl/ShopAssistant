import Foundation
import FoundationModels

// Tool 2: Check live pricing & discount for specific item IDs
@Generable
struct PriceCheckArgs: Equatable {
    @Guide(description: "List of SKU IDs to check price for.")
    var itemIDs: [String]
}

struct PriceCheckTool: Tool {
    typealias Arguments = PriceCheckArgs
    typealias Output = String
    
    var name = "check_price"
    var description = "Retrieves item details like name, price, and current discount for the given item IDs."
    var parameters: GenerationSchema { PriceCheckArgs.generationSchema }

    /// Hands the found products back to the agent.
    let onProducts: @MainActor @Sendable ([Product]) -> Void

    func call(arguments: PriceCheckArgs) async throws -> String {
        let items = await MockStoreCatalog.priceLookUp(itemIDs: arguments.itemIDs)

        await onProducts(items)

        let json = JSONEncoder()
        guard let data = try? json.encode(items), let jsonData = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return jsonData
    }
}
