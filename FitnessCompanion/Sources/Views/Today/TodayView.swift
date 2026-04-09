import SwiftUI

/// Today — daily summary: meals, training, macros, hydration.
/// Phase 1: read-only, populated from fitness-system backend.
struct TodayView: View {
    @State private var state: LoadingState<TodayData> = .loading

    var body: some View {
        NavigationStack {
            AsyncContentView(state: state) { data in
                ScrollView {
                    VStack(spacing: 20) {
                        // Date header
                        Text(data.date, style: .date)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        // Macro summary
                        MacroRingSection(data: data)

                        // Meals
                        SectionCard(title: "Meals") {
                            ForEach(data.meals, id: \.id) { meal in
                                MealRow(meal: meal)
                            }
                        }

                        // Training
                        if let workout = data.workout {
                            SectionCard(title: "Workout") {
                                WorkoutRow(workout: workout)
                            }
                        }

                        // Hydration
                        SectionCard(title: "Hydration") {
                            HydrationRow(current: data.hydrationMl, target: data.hydrationTargetMl)
                        }
                    }
                    .padding()
                }
                .navigationTitle("Today")
            }
        }
        .task { await load() }
    }

    private func load() async {
        // TODO: wire to backend API in phase 2
        try? await Task.sleep(nanoseconds: 500_000_000)
        state = .loaded(TodayData.mock)
    }
}

// MARK: - Data Models

struct TodayData {
    let date: Date
    let meals: [MealItem]
    let workout: WorkoutItem?
    let hydrationMl: Int
    let hydrationTargetMl: Int
    let macros: Macros

    static var mock: TodayData {
        TodayData(
            date: Date(),
            meals: [
                MealItem(id: 1, name: "Breakfast", time: "08:00", kcal: 420, protein: 30, carbs: 45, fat: 14),
                MealItem(id: 2, name: "Lunch", time: "12:30", kcal: 680, protein: 45, carbs: 70, fat: 22),
                MealItem(id: 3, name: "Dinner", time: "18:00", kcal: 550, protein: 40, carbs: 55, fat: 18),
            ],
            workout: WorkoutItem(id: 1, name: "Upper Body", time: "07:00", durationMin: 60, volume: 4200),
            hydrationMl: 1800,
            hydrationTargetMl: 3000,
            macros: Macros(calories: 2100, protein: 160, carbs: 220, fat: 70)
        )
    }
}

struct MealItem: Identifiable {
    let id: Int
    let name: String
    let time: String
    let kcal: Int
    let protein: Int
    let carbs: Int
    let fat: Int
}

struct WorkoutItem {
    let id: Int
    let name: String
    let time: String
    let durationMin: Int
    let volume: Int
}

struct Macros {
    let calories: Int
    let protein: Int
    let carbs: Int
    let fat: Int
}

// MARK: - Sub-views

struct MacroRingSection: View {
    let data: TodayData

    var body: some View {
        SectionCard(title: "Macros") {
            HStack(spacing: 24) {
                MacroBadge(label: "Kcal", value: "\(data.macros.calories)", color: .orange)
                MacroBadge(label: "Protein", value: "\(data.macros.protein)g", color: .blue)
                MacroBadge(label: "Carbs", value: "\(data.macros.carbs)g", color: .green)
                MacroBadge(label: "Fat", value: "\(data.macros.fat)g", color: .purple)
            }
        }
    }
}

struct MacroBadge: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            content
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

struct MealRow: View {
    let meal: MealItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(meal.name)
                    .font(.body)
                Text(meal.time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("\(meal.kcal) kcal")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

struct WorkoutRow: View {
    let workout: WorkoutItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.name)
                    .font(.body)
                Text("\(workout.time) · \(workout.durationMin) min")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("\(workout.volume) kg")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

struct HydrationRow: View {
    let current: Int
    let target: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("\(current) ml")
                    .font(.body)
                Text("/ \(target) ml")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            ProgressView(value: Double(current), total: Double(target))
                .tint(.blue)
        }
    }
}
