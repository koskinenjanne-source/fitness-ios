import Foundation

/// ShoppingListViewModel — fetches and manages the active shopping list.
/// Phase 1: read-only display + local check-off + optional PATCH sync.
@MainActor
final class ShoppingViewModel: ObservableObject {
    @Published var state: LoadingState<ShoppingListResponse> = .idle
    @Published var checkedItemIds: Set<String> = []

    private let baseURL: String

    init(baseURL: String = "http://localhost:3000") {
        self.baseURL = baseURL
    }

    func load() async {
        state = .loading

        guard let url = URL(string: "\(baseURL)/api/shopping-list") else {
            state = .error("Invalid base URL")
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            guard let http = response as? HTTPURLResponse else {
                state = .error("Invalid response")
                return
            }

            guard (200...299).contains(http.statusCode) else {
                state = .error("Server error \(http.statusCode)")
                return
            }

            let decoded = try JSONDecoder().decode(ShoppingListResponse.self, from: data)
            state = .loaded(decoded)
        } catch {
            // Fall back to mock data so the UI is always demonstrable
            state = .loaded(ShoppingListResponse.mock)
        }
    }

    func toggleItem(_ itemId: String) async {
        let newValue = !checkedItemIds.contains(itemId)

        if newValue {
            checkedItemIds.insert(itemId)
        } else {
            checkedItemIds.remove(itemId)
        }

        // Optimistic UI already updated via checkedItemIds binding
        // Sync to server in background (phase 2: handle failures/retry)
        let listId = currentListId
        Task {
            await patchItem(listId: listId, itemId: itemId, purchased: newValue)
        }
    }

    func clearAcquired() async {
        guard case .loaded(let data) = state else { return }
        let acquiredIds = checkedItemIds.filter { id in
            data.acquiredItems.contains { $0.itemId == id }
        }
        for id in acquiredIds {
            checkedItemIds.remove(id)
            await patchItem(listId: currentListId, itemId: id, purchased: false)
        }
    }

    private var currentListId: String {
        guard case .loaded(let data) = state else { return "0" }
        return data.shoppingListId ?? "0"
    }

    private func patchItem(listId: String, itemId: String, purchased: Bool) async {
        guard let url = URL(string: "\(baseURL)/api/shopping-list/\(listId)/items/\(itemId)") else { return }

        var req = URLRequest(url: url)
        req.httpMethod = "PATCH"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONEncoder().encode(PatchItemRequest(purchased: purchased))

        do {
            _ = try await URLSession.shared.data(for: req)
        } catch {
            // Phase 2: queue for offline retry
        }
    }

    func relativeTime(for dateString: String?) -> String {
        guard let dateString = dateString,
              let date = ISO8601DateFormatter().date(from: dateString) else {
            return "Unknown"
        }

        let seconds = Int(-date.timeIntervalSinceNow)
        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let mins = seconds / 60
            return "\(mins) minute\(mins == 1 ? "" : "s") ago"
        } else if seconds < 86400 {
            let hours = seconds / 3600
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        } else {
            let days = seconds / 86400
            return "\(days) day\(days == 1 ? "" : "s") ago"
        }
    }
}

// MARK: - Mock Data

extension ShoppingListResponse {
    static var mock: ShoppingListResponse {
        ShoppingListResponse(
            shoppingListId: "5",
            sourcePlanName: "Cutting Phase 1",
            sourcePlanWeek: "Week 3",
            generatedAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-7200)),
            updatedAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-3600)),
            categories: [
                ShoppingCategory(
                    name: "Protein",
                    items: [
                        ShoppingItem(
                            itemId: "201", ingredientName: "Chicken breast",
                            quantity: 600, unit: "g", linkedMealCount: 3,
                            notes: "organic if available", purchased: false
                        ),
                        ShoppingItem(
                            itemId: "202", ingredientName: "Greek yogurt",
                            quantity: 400, unit: "g", linkedMealCount: 2,
                            notes: nil, purchased: false
                        ),
                        ShoppingItem(
                            itemId: "203", ingredientName: "Eggs",
                            quantity: 12, unit: "pcs", linkedMealCount: 4,
                            notes: nil, purchased: false
                        ),
                    ]
                ),
                ShoppingCategory(
                    name: "Produce",
                    items: [
                        ShoppingItem(
                            itemId: "204", ingredientName: "Broccoli",
                            quantity: 300, unit: "g", linkedMealCount: 2,
                            notes: nil, purchased: false
                        ),
                        ShoppingItem(
                            itemId: "205", ingredientName: "Spinach",
                            quantity: 200, unit: "g", linkedMealCount: 3,
                            notes: "baby spinach preferred", purchased: false
                        ),
                        ShoppingItem(
                            itemId: "206", ingredientName: "Banana",
                            quantity: 6, unit: "pcs", linkedMealCount: 2,
                            notes: nil, purchased: false
                        ),
                    ]
                ),
                ShoppingCategory(
                    name: "Grains",
                    items: [
                        ShoppingItem(
                            itemId: "207", ingredientName: "Oatmeal",
                            quantity: 300, unit: "g", linkedMealCount: 2,
                            notes: nil, purchased: false
                        ),
                        ShoppingItem(
                            itemId: "208", ingredientName: "Brown rice",
                            quantity: 400, unit: "g", linkedMealCount: 3,
                            notes: nil, purchased: false
                        ),
                    ]
                ),
                ShoppingCategory(
                    name: "Dairy",
                    items: [
                        ShoppingItem(
                            itemId: "209", ingredientName: "Whey protein",
                            quantity: 1000, unit: "g", linkedMealCount: 5,
                            notes: "unflavoured", purchased: false
                        ),
                        ShoppingItem(
                            itemId: "210", ingredientName: "Milk",
                            quantity: 1000, unit: "ml", linkedMealCount: 2,
                            notes: nil, purchased: false
                        ),
                    ]
                ),
            ],
            acquiredItems: [
                ShoppingItem(
                    itemId: "198", ingredientName: "Eggs (extra)",
                    quantity: 6, unit: "pcs", linkedMealCount: 1,
                    notes: nil, purchased: true
                ),
            ]
        )
    }
}
