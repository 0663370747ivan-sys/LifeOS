import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @EnvironmentObject private var notificationManager: NotificationManager
    @State private var selection = 0

    var body: some View {
        VStack(spacing: 24) {
            TabView(selection: $selection) {
                OnboardingPage(title: "Відстежуйте гроші", subtitle: "Контролюйте підписки та регулярні витрати.", systemImage: "creditcard")
                    .tag(0)
                OnboardingPage(title: "Відстежуйте час", subtitle: "Створюйте рутини та нагадування.", systemImage: "clock")
                    .tag(1)
                OnboardingPage(title: "Отримуйте інсайти", subtitle: "Поради на основі ваших даних.", systemImage: "lightbulb")
                    .tag(2)
            }
            .tabViewStyle(.page)

            Button(action: completeOnboarding) {
                Text(selection == 2 ? "Почати" : "Далі")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
        }
    }

    private func completeOnboarding() {
        if selection < 2 {
            withAnimation {
                selection += 1
            }
            return
        }
        hasOnboarded = true
        Task {
            await notificationManager.requestAuthorization()
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 64))
                .foregroundStyle(.accent)
            Text(title)
                .font(.title2.bold())
            Text(subtitle)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
