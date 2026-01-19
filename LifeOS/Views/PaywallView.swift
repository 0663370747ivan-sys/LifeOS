import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var storeKitManager: StoreKitManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("LifeOS Pro")
                        .font(.largeTitle.bold())

                    Text("Необмежені підписки, рутини та всі інсайти.")
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(text: "Безлімітні витрати та рутини")
                        FeatureRow(text: "Повний список інсайтів")
                        FeatureRow(text: "Без реклами")
                    }

                    if storeKitManager.products.isEmpty {
                        Text("Продукти StoreKit не налаштовані. Використовуйте Demo Pro у Debug режимі.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(storeKitManager.products, id: \.id) { product in
                            Button {
                                Task {
                                    await storeKitManager.purchase(product)
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(product.displayName)
                                            .font(.headline)
                                        Text(product.description)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(product.displayPrice)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.accentColor.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }

                    Button("Відновити покупки") {
                        Task {
                            await storeKitManager.restore()
                        }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
            .navigationTitle("Підписка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрити") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct FeatureRow: View {
    let text: String

    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text(text)
            Spacer()
        }
    }
}
