import Foundation
import StoreKit
import SwiftUI

@MainActor
final class StoreKitManager: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var isPro: Bool = false
    @Published var canShowDemoToggle: Bool = false

    private let productIDs = ["lifeos.pro.monthly", "lifeos.pro.yearly"]
    @AppStorage("demoProEnabled") private var demoProEnabled = false

    init() {
        Task {
            await loadProducts()
            await updateEntitlements()
            await listenForTransactions()
        }
    }

    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await updateEntitlements()
            default:
                break
            }
        } catch {
            print("Purchase failed: \(error)")
        }
    }

    func restore() async {
        await updateEntitlements()
    }

    func refreshStatus() async {
        await updateEntitlements()
    }

    func setDemoPro(_ enabled: Bool) {
        demoProEnabled = enabled
        updateProStatus(entitled: isPro)
    }

    private func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: productIDs)
            products = storeProducts.sorted { $0.price < $1.price }
            #if DEBUG
            canShowDemoToggle = storeProducts.isEmpty
            #endif
        } catch {
            #if DEBUG
            canShowDemoToggle = true
            #endif
            print("Failed to load products: \(error)")
        }
    }

    private func updateEntitlements() async {
        var entitled = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               productIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                entitled = true
            }
        }
        updateProStatus(entitled: entitled)
    }

    private func updateProStatus(entitled: Bool) {
        if canShowDemoToggle {
            isPro = entitled || demoProEnabled
        } else {
            isPro = entitled
        }
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result,
               productIDs.contains(transaction.productID) {
                await transaction.finish()
                await updateEntitlements()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreKitError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}
