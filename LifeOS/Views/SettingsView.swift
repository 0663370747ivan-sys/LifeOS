import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var storeKitManager: StoreKitManager
    @AppStorage("hasOnboarded") private var hasOnboarded = true
    @AppStorage("demoProEnabled") private var demoProEnabled = false
    @State private var showPaywall = false

    var body: some View {
        Form {
            Section("Підписка") {
                HStack {
                    Text("Статус Pro")
                    Spacer()
                    Text(storeKitManager.isPro ? "Активно" : "Безкоштовно")
                        .foregroundStyle(storeKitManager.isPro ? .green : .secondary)
                }

                Button("Відкрити Paywall") {
                    showPaywall = true
                }

                Link("Керування підпискою", destination: URL(string: "https://apps.apple.com/account/subscriptions")!)

                Button("Відновити покупки") {
                    Task {
                        await storeKitManager.restore()
                    }
                }

                #if DEBUG
                if storeKitManager.canShowDemoToggle {
                    Toggle("Demo Pro", isOn: Binding(
                        get: { demoProEnabled },
                        set: { storeKitManager.setDemoPro($0) }
                    ))
                }
                #endif
            }

            Section("Сповіщення") {
                Button("Налаштування сповіщень") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }

            Section("Тестування") {
                Button("Скинути онбординг", role: .destructive) {
                    hasOnboarded = false
                }
            }
        }
        .navigationTitle("Налаштування")
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}
