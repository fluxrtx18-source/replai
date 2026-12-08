import StoreKit

/// Manages StoreKit 2 products, purchases, and entitlement verification.
@MainActor
@Observable
final class SubscriptionManager {

    // MARK: - Product IDs (must match App Store Connect)
    static let weeklyID  = "com.replai.weekly"
    static let monthlyID = "com.replai.monthly"
    static let yearlyID  = "com.replai.yearly"

    static let productIDs = [weeklyID, monthlyID, yearlyID]

    // MARK: - Observed state
    private(set) var products: [Product] = []
    private(set) var activeSubscription: Product?
    /// Derived from Transaction.currentEntitlements only, so it does not depend on products having loaded.
    private(set) var activeProductIDs: Set<String> = []
    /// Informational (non-error) message, e.g. a purchase awaiting approval.
    private(set) var purchaseNotice: String?
    private(set) var isLoadingProducts = false
    private(set) var purchaseError: String?
    private(set) var isRestoring = false

    var isSubscribed: Bool {
        #if DEBUG
        if ScreenshotFixture.isSubscribed { return true }
        #endif
        return !activeProductIDs.isEmpty
    }

    // MARK: - Private
    @ObservationIgnored
    private nonisolated(unsafe) var transactionListenerTask: Task<Void, Error>?

    init() {
        transactionListenerTask = startTransactionListener()
    }

    deinit {
        transactionListenerTask?.cancel()
    }

    // MARK: - Public API

    func loadProducts() async {
        guard !isLoadingProducts else { return } // Prevent concurrent calls
        isLoadingProducts = true
        purchaseError = nil
        defer { isLoadingProducts = false }

        // Entitlements do not depend on product metadata; never skip this on a failed fetch.
        await refreshEntitlements()

        do {
            let fetched = try await Product.products(for: Self.productIDs)
                .sorted { $0.price < $1.price }

            if fetched.isEmpty {
                // StoreKit returned 0 products — either the scheme StoreKit
                // Configuration is not injected (run via Xcode Run ▶ to activate it),
                // or the products are not yet set up in App Store Connect sandbox.
                #if DEBUG
                purchaseError = "No products returned. Run from Xcode with StoreKit config enabled."
                #else
                purchaseError = String(localized: "Plans unavailable. Please try again later.")
                #endif
            } else {
                products = fetched
                await refreshEntitlements()
            }
        } catch {
            #if DEBUG
            purchaseError = "Could not load plans: \(error.localizedDescription)"
            #else
            purchaseError = String(localized: "Could not load plans. Please check your connection and try again.")
            #endif
        }
    }

    func purchase(_ product: Product) async {
        purchaseError = nil
        purchaseNotice = nil
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await refreshEntitlements()
                await transaction.finish()
            case .pending:
                purchaseNotice = String(localized: "Your purchase is awaiting approval. Premium will unlock once it is approved.")
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            #if DEBUG
            purchaseError = error.localizedDescription
            #else
            purchaseError = String(localized: "Purchase couldn't be completed. Please try again.")
            #endif
        }
    }

    /// Refreshes subscription status without re-fetching product metadata.
    ///
    /// Call on app foreground to catch subscriptions that expired while the app
    /// was backgrounded. `Transaction.updates` handles new purchases/renewals
    /// in real-time, but Apple only pushes expiry events intermittently — a
    /// foreground check closes the gap so `isSubscribed` never stays stale.
    func refresh() async {
        await refreshEntitlements()
    }

    func restore() async {
        isRestoring = true
        purchaseError = nil
        defer { isRestoring = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if !isSubscribed {
                purchaseError = String(localized: "No active subscription found for this Apple ID.")
            }
        } catch StoreKitError.userCancelled {
            // User dismissed the Apple ID sign-in sheet — not a real error; stay silent.
        } catch {
            #if DEBUG
            purchaseError = error.localizedDescription
            #else
            purchaseError = String(localized: "Restore couldn't be completed. Please try again.")
            #endif
        }
    }

    // MARK: - Private helpers

    private func refreshEntitlements() async {
        var validProductIDs: Set<String> = []
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.productType == .autoRenewable,
                  transaction.revocationDate == nil else { continue }

            // No expiration-date check: currentEntitlements already drops expired subscriptions
            // but keeps ones in Billing Grace Period, whose expirationDate is in the past.
            validProductIDs.insert(transaction.productID)
        }

        // Prefer the highest-tier (most expensive) active subscription in case of overlap.
        activeProductIDs = validProductIDs
        activeSubscription = products
            .filter { validProductIDs.contains($0.id) }
            .max(by: { $0.price < $1.price })

        // Cache the result in the App Group so the Action Extension can read it
        // without running StoreKit (which is unavailable in extension processes).
        UserDefaults(suiteName: AppDesign.appGroupID)?
            .set(!validProductIDs.isEmpty, forKey: AppDesign.isSubscribedKey)
    }

    private func startTransactionListener() -> Task<Void, Error> {
        Task {
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await refreshEntitlements()
                    await transaction.finish()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified: throw PurchaseError.verificationFailed
        case .verified(let value): return value
        }
    }

    enum PurchaseError: LocalizedError {
        case verificationFailed
        var errorDescription: String? { String(localized: "Purchase verification failed. Please try again.") }
    }
}
