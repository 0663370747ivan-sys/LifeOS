import SwiftUI
import SwiftData

@main
struct LifeOSApp: App {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @AppStorage("lastOpenDate") private var lastOpenDate: Double = Date().timeIntervalSince1970
    @StateObject private var storeKitManager = StoreKitManager()
    @StateObject private var notificationManager = NotificationManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            Group {
                if hasOnboarded {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
            .environmentObject(storeKitManager)
            .environmentObject(notificationManager)
        }
        .modelContainer(for: [MoneyItem.self, Routine.self])
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                lastOpenDate = Date().timeIntervalSince1970
            }
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Label("Головна", systemImage: "square.grid.2x2")
            }

            NavigationStack {
                MoneyListView()
            }
            .tabItem {
                Label("Гроші", systemImage: "creditcard")
            }

            NavigationStack {
                RoutineListView()
            }
            .tabItem {
                Label("Час", systemImage: "clock")
            }
        }
    }
}
