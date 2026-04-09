import Foundation

// MARK: - API Response

struct ShoppingListResponse: Codable {
    let shoppingListId: String?
    let sourcePlanName: String?
    let sourcePlanWeek: String?
    let generatedAt: String?
    let updatedAt: String?
    let categories: [ShoppingCategory]
    let acquiredItems: [ShoppingItem]

    enum CodingKeys: String, CodingKey {
        case shoppingListId = "shopping_list_id"
        case sourcePlanName = "source_plan_name"
        case sourcePlanWeek = "source_plan_week"
        case generatedAt = "generated_at"
        case updatedAt = "updated_at"
        case categories
        case acquiredItems = "acquired_items"
    }

    var isEmpty: Bool {
        categories.isEmpty && acquiredItems.isEmpty
    }

    var sourceAttribution: String? {
        guard let plan = sourcePlanName else { return nil }
        if let week = sourcePlanWeek {
            return "\(plan) — \(week)"
        }
        return plan
    }
}

struct ShoppingCategory: Codable, Identifiable {
    let name: String
    let items: [ShoppingItem]

    var id: String { name }
}

struct ShoppingItem: Codable, Identifiable {
    let itemId: String
    let ingredientName: String
    let quantity: Double?
    let unit: String?
    let linkedMealCount: Int?
    let notes: String?
    let purchased: Bool

    enum CodingKeys: String, CodingKey {
        case itemId = "item_id"
        case ingredientName = "ingredient_name"
        case quantity
        case unit
        case linkedMealCount = "linked_meal_count"
        case notes
        case purchased
    }

    var displayQuantity: String {
        guard let qty = quantity else { return "" }
        if qty == floor(qty) {
            return String(format: "%.0f", qty)
        }
        return String(format: "%.1f", qty)
    }

    var displayUnit: String {
        unit ?? ""
    }
}

// MARK: - PATCH Request

struct PatchItemRequest: Codable {
    let purchased: Bool
}
