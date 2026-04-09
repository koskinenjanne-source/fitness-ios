import SwiftUI

/// Progress — weight trend, strength history, body metrics.
/// Phase 1: read-only charts from backend.
struct ProgressTabView: View {
    @State private var state: LoadingState<ProgressData> = .loading

    var body: some View {
        NavigationStack {
            AsyncContentView(state: state) { data in
                ScrollView {
                    VStack(spacing: 20) {
                        // Weight trend
                        SectionCard(title: "Weight Trend") {
                            VStack(spacing: 8) {
                                Text("\(data.currentWeight, specifier: "%.1f") kg")
                                    .font(.title)
                                    .fontWeight(.bold)
                                Text("Latest")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                // TODO: line chart placeholder
                                Rectangle()
                                    .fill(Color.secondary.opacity(0.2))
                                    .frame(height: 100)
                                    .cornerRadius(8)
                                    .overlay(Text("Chart coming soon").font(.caption).foregroundColor(.secondary))
                            }
                        }

                        // Strength summary
                        SectionCard(title: "Strength") {
                            ForEach(data.topLifts, id: \.name) { lift in
                                HStack {
                                    Text(lift.name)
                                        .font(.body)
                                    Spacer()
                                    Text("\(lift.estimated1RM, specifier: "%.0f") kg")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }

                        // Body metrics
                        SectionCard(title: "Body Metrics") {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                MetricTile(label: "Body Fat", value: "\(data.bodyFatPct, specifier: "%.1f")%", icon: "percent")
                                MetricTile(label: "LBM", value: "\(data.lbmKg, specifier: "%.1f") kg", icon: "figure.stand")
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle("Progress")
            }
        }
        .task { await load() }
    }

    private func load() async {
        try? await Task.sleep(nanoseconds: 500_000_000)
        state = .loaded(ProgressData.mock)
    }
}

struct ProgressData {
    let currentWeight: Double
    let topLifts: [LiftItem]
    let bodyFatPct: Double
    let lbmKg: Double

    static var mock: ProgressData {
        ProgressData(
            currentWeight: 84.2,
            topLifts: [
                LiftItem(name: "Squat", estimated1RM: 140),
                LiftItem(name: "Bench Press", estimated1RM: 100),
                LiftItem(name: "Deadlift", estimated1RM: 180),
            ],
            bodyFatPct: 16.5,
            lbmKg: 70.3
        )
    }
}

struct LiftItem {
    let name: String
    let estimated1RM: Double
}

struct MetricTile: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
            VStack(alignment: .leading) {
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }
}
