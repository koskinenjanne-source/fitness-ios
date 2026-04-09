import Foundation

/// Root app state — phase-1 is read-only, no auth/logout in scope yet.
@MainActor
final class AppState: ObservableObject {
    @Published var selectedTab: Tab = .today

    enum Tab: Int, CaseIterable {
        case today
        case progress
        case plans
        case shopping
        case messages

        var title: String {
            switch self {
            case .today:     return "Today"
            case .progress: return "Progress"
            case .plans:    return "Plans"
            case .shopping: return "Shopping"
            case .messages: return "Messages"
            }
        }

        var icon: String {
            switch self {
            case .today:     return "sun.max"
            case .progress: return "chart.line.uptrend.xyaxis"
            case .plans:     return "list.bullet.clipboard"
            case .shopping:  return "cart"
            case .messages: return "message"
            }
        }
    }
}
