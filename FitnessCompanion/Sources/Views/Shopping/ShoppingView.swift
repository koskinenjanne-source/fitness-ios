import SwiftUI

/// Shopping — smart grocery list generated from the active meal plan.
/// Phase 1: reads from GET /api/shopping-list, check-off syncs via PATCH.
struct ShoppingView: View {
    @StateObject private var viewModel = ShoppingViewModel()
    @State private var showAcquiredSection = false

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    LoadingView()

                case .error(let msg):
                    ErrorView(message: msg) {
                        Task { await viewModel.load() }
                    }

                case .loaded(let data):
                    if data.isEmpty {
                        EmptyStateView(
                            icon: "cart",
                            title: "Your shopping list is empty.",
                            message: "Create a meal plan to generate a shopping list automatically."
                        )
                    } else {
                        shoppingListContent(data)
                    }
                }
            }
            .navigationTitle("Shopping")
            .refreshable { await viewModel.load() }
        }
        .task { await viewModel.load() }
    }

    // MARK: - Main Content

    @ViewBuilder
    private func shoppingListContent(_ data: ShoppingListResponse) -> some View {
        List {
            // Source attribution strip
            if let attribution = data.sourceAttribution {
                SourceAttributionStrip(
                    text: attribution,
                    updatedAt: viewModel.relativeTime(for: data.updatedAt)
                )
            }

            // Active items by category
            ForEach(data.categories) { category in
                Section(category.name) {
                    ForEach(category.items) { item in
                        ShoppingItemRow(
                            item: item,
                            isChecked: viewModel.checkedItemIds.contains(item.itemId),
                            onToggle: {
                                Task { await viewModel.toggleItem(item.itemId) }
                            }
                        )
                    }
                }
            }

            // Acquired / checked-off items
            if !data.acquiredItems.isEmpty {
                Section {
                    DisclosureGroup(
                        isExpanded: $showAcquiredSection,
                        content: {
                            ForEach(data.acquiredItems) { item in
                                ShoppingItemRow(
                                    item: item,
                                    isChecked: true,
                                    onToggle: {
                                        Task { await viewModel.toggleItem(item.itemId) }
                                    }
                                )
                            }
                        },
                        label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Acquired (\(data.acquiredItems.count))")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                        }
                    )
                    . DisclosureGroupToggle(style: .headerIcon)
                    .padding(.vertical, 4)

                    if showAcquiredSection {
                        Button(role: .destructive) {
                            Task { await viewModel.clearAcquired() }
                        } label: {
                            Label("Clear acquired items", systemImage: "trash")
                                .font(.subheadline)
                        }
                    }
                } header: {
                    EmptyView()
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Source Attribution Strip

struct SourceAttributionStrip: View {
    let text: String
    let updatedAt: String

    var body: some View {
        HStack {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("Generated from: \(text)")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text(updatedAt)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Shopping Item Row

struct ShoppingItemRow: View {
    let item: ShoppingItem
    let isChecked: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isChecked ? .green : .secondary)
                    .animation(.easeInOut(duration: 0.15), value: isChecked)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.ingredientName)
                        .font(.body)
                        .strikethrough(isChecked)
                        .foregroundColor(isChecked ? .secondary : .primary)

                    if let notes = item.notes, !notes.isEmpty {
                        Text(notes)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                    }

                    if let linkCount = item.linkedMealCount, linkCount > 0 {
                        Text("\(linkCount) meal\(linkCount == 1 ? "" : "s")")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                if !item.displayQuantity.isEmpty {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(item.displayQuantity)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        if !item.displayUnit.isEmpty {
                            Text(item.displayUnit)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
