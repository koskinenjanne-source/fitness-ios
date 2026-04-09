import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            TodayView()
                .tabItem {
                    Label(AppState.Tab.today.title, systemImage: AppState.Tab.today.icon)
                }
                .tag(AppState.Tab.today)

            ProgressTabView()
                .tabItem {
                    Label(AppState.Tab.progress.title, systemImage: AppState.Tab.progress.icon)
                }
                .tag(AppState.Tab.progress)

            PlansView()
                .tabItem {
                    Label(AppState.Tab.plans.title, systemImage: AppState.Tab.plans.icon)
                }
                .tag(AppState.Tab.plans)

            ShoppingView()
                .tabItem {
                    Label(AppState.Tab.shopping.title, systemImage: AppState.Tab.shopping.icon)
                }
                .tag(AppState.Tab.shopping)

            MessagesView()
                .tabItem {
                    Label(AppState.Tab.messages.title, systemImage: AppState.Tab.messages.icon)
                }
                .tag(AppState.Tab.messages)
        }
    }
}
