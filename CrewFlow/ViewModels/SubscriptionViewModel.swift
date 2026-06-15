import Foundation
import StoreKit
import SwiftData

enum SubPlan: String, CaseIterable, Identifiable {
    case weekly = "com.pearl.pro.weekly"
    case monthly = "com.pearl.pro.monthly"
    case yearly = "com.pearl.pro.yearly"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        }
    }

    var periodLabel: String {
        switch self {
        case .weekly: return "/week"
        case .monthly: return "/month"
        case .yearly: return "/year"
        }
    }

    var badge: String? {
        switch self {
        case .yearly: return "Best Value"
        case .weekly: return nil
        case .monthly: return "Popular"
        }
    }
}

@MainActor
class SubscriptionViewModel: ObservableObject {
    @Published var isPro: Bool = false
    @Published var trialDaysLeft: Int = 7
    @Published var isTrialExpired: Bool = false
    @Published var selectedPlan: SubPlan = .weekly
    @Published var products: [String: Product] = [:]
    @Published var isPurchasing: Bool = false
    @Published var errorMessage: String?

    private let proKey = "is_pro"
    private let allProductIds = SubPlan.allCases.map(\.rawValue)
    private var modelContext: ModelContext
    private var transactionListener: Task<Void, Never>?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        isPro = UserDefaults.standard.bool(forKey: proKey)
        updateTrialStatus()
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await verifySubscriptionStatus()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Transaction Listener (#3)
    // Handles purchases that complete outside the app (Ask to Buy, interrupted, renewals)

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await self?.handleVerifiedTransaction(transaction)
                    await transaction.finish()
                }
            }
        }
    }

    private func handleVerifiedTransaction(_ transaction: StoreKit.Transaction) {
        if allProductIds.contains(transaction.productID) {
            if transaction.revocationDate != nil {
                // Subscription was revoked/refunded
                isPro = false
                UserDefaults.standard.set(false, forKey: proKey)
                updateTrialStatus()
            } else {
                isPro = true
                UserDefaults.standard.set(true, forKey: proKey)
                isTrialExpired = false
            }
        }
    }

    // MARK: - Trial

    func updateTrialStatus() {
        guard !isPro else { isTrialExpired = false; trialDaysLeft = 0; return }

        let descriptor = FetchDescriptor<UserProfile>()
        guard let profile = try? modelContext.fetch(descriptor).first else {
            trialDaysLeft = 7; isTrialExpired = false; return
        }

        let daysSinceCreation = Calendar.current.dateComponents([.day], from: profile.createdAt, to: Date()).day ?? 0
        trialDaysLeft = max(0, 7 - daysSinceCreation)
        isTrialExpired = trialDaysLeft <= 0
    }

    var shouldShowPaywall: Bool {
        !isPro && isTrialExpired
    }

    // MARK: - Products

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: allProductIds)
            for product in storeProducts {
                products[product.id] = product
            }
        } catch {
            errorMessage = "Unable to load subscription options. Please check your connection."
        }
    }

    func priceString(for plan: SubPlan) -> String {
        guard let product = products[plan.rawValue] else {
            switch plan {
            case .weekly: return "$1.99"
            case .monthly: return "$4.99"
            case .yearly: return "$39.99"
            }
        }
        return product.displayPrice
    }

    // MARK: - Purchase (#4 error handling, #5 loading state)

    func purchase() async {
        guard let product = products[selectedPlan.rawValue] else {
            errorMessage = "Unable to load this plan. Please try again."
            return
        }

        isPurchasing = true
        errorMessage = nil

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await handleVerifiedTransaction(transaction)
                    await transaction.finish()
                } else {
                    errorMessage = "Purchase could not be verified. Please try again."
                }
            case .userCancelled:
                break
            case .pending:
                errorMessage = "Purchase is pending approval."
            @unknown default:
                break
            }
        } catch {
            errorMessage = "Purchase failed. Please try again."
        }

        isPurchasing = false
    }

    func restore() async {
        isPurchasing = true
        errorMessage = nil
        var found = false

        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if allProductIds.contains(transaction.productID) {
                    await handleVerifiedTransaction(transaction)
                    found = true
                    break
                }
            }
        }

        if !found {
            errorMessage = "No active subscription found."
        }

        isPurchasing = false
    }

    // MARK: - Entitlement Verification (#6)
    // Re-verifies from StoreKit on every launch instead of trusting UserDefaults

    func verifySubscriptionStatus() async {
        var hasActiveSubscription = false

        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if allProductIds.contains(transaction.productID) && transaction.revocationDate == nil {
                    hasActiveSubscription = true
                    break
                }
            }
        }

        // Sync UserDefaults with actual StoreKit state
        if hasActiveSubscription {
            isPro = true
            UserDefaults.standard.set(true, forKey: proKey)
            isTrialExpired = false
        } else if UserDefaults.standard.bool(forKey: proKey) {
            // Was pro but subscription lapsed — downgrade
            isPro = false
            UserDefaults.standard.set(false, forKey: proKey)
            updateTrialStatus()
        }
    }
}
