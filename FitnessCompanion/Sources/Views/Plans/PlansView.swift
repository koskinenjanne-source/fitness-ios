import SwiftUI

/// Plans — training splits, meal plans, periodization overview.
/// Phase 1: read-only plan viewer.
struct PlansView: View {
    @State private var state: LoadingState<PlansData> = .loading

    var body: some View {
        NavigationStack {
            AsyncContentView(state: state) { data in
                List {
                    // Current training split
                    Section("Training") {
                        ForEach(data.trainingSplits, id: \.id) { split in
                            NavigationLink {
                                TrainingSplitDetailView(split: split)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(split.name)
                                            .font(.body)
                                        Text(split.frequency)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if split.isActive {
                                        Text("Active")
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Color.blue)
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }
                    }

                    // Meal plans
                    Section("Meal Plans") {
                        ForEach(data.mealPlans, id: \.id) { plan in
                            NavigationLink {
                                MealPlanDetailView(plan: plan)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(plan.name)
                                            .font(.body)
                                        Text("\(plan.mealsPerDay) meals · \(plan.kcalTarget) kcal/day")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Plans")
            }
        }
        .task { await load() }
    }

    private func load() async {
        try? await Task.sleep(nanoseconds: 500_000_000)
        state = .loaded(PlansData.mock)
    }
}

// MARK: - Data Models

struct PlansData {
    let trainingSplits: [TrainingSplit]
    let mealPlans: [MealPlan]

    static var mock: PlansData {
        PlansData(
            trainingSplits: [
                TrainingSplit(id: 1, name: "Push / Pull / Legs", frequency: "6 days on / 1 rest", isActive: true),
                TrainingSplit(id: 2, name: "Full Body 3x", frequency: "3 days on / 1 rest", isActive: false),
            ],
            mealPlans: [
                MealPlan(id: 1, name: "Cutting 2024", mealsPerDay: 4, kcalTarget: 2100),
                MealPlan(id: 2, name: "Maintenance", mealsPerDay: 3, kcalTarget: 2600),
            ]
        )
    }
}

struct TrainingSplit: Identifiable {
    let id: Int
    let name: String
    let frequency: String
    let isActive: Bool
}

struct MealPlan: Identifiable {
    let id: Int
    let name: String
    let mealsPerDay: Int
    let kcalTarget: Int
}

// MARK: - Detail Views (placeholders for phase 1)

struct TrainingSplitDetailView: View {
    let split: TrainingSplit

    var body: some View {
        List {
            Section {
                LabeledContent("Frequency", value: split.frequency)
                LabeledContent("Status", value: split.isActive ? "Active" : "Inactive")
            }
            Section("Days") {
                Text("Training day details — coming in phase 2")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle(split.name)
    }
}

struct MealPlanDetailView: View {
    let plan: MealPlan

    var body: some View {
        List {
            Section {
                LabeledContent("Meals per day", value: "\(plan.mealsPerDay)")
                LabeledContent("Daily target", value: "\(plan.kcalTarget) kcal")
            }
            Section("Macros") {
                Text("Macro targets — coming in phase 2")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle(plan.name)
    }
}
