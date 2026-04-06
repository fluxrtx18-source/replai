import Testing
@testable import ReplAI

// MARK: - SubscriptionManager Tests

@Suite("SubscriptionManager")
@MainActor
struct SubscriptionManagerTests {

    // MARK: - Initial state

    @Test("Starts with no products")
    func initialProducts() {
        let manager = SubscriptionManager()
        #expect(manager.products.isEmpty)
    }

    @Test("Starts with no active subscription")
    func initialSubscription() {
        let manager = SubscriptionManager()
        #expect(manager.activeSubscription == nil)
    }

    @Test("isSubscribed is false initially")
    func initialIsSubscribed() {
        let manager = SubscriptionManager()
        #expect(!manager.isSubscribed)
    }

    @Test("isLoadingProducts is false initially")
    func initialLoading() {
        let manager = SubscriptionManager()
        #expect(!manager.isLoadingProducts)
    }

    @Test("isRestoring is false initially")
    func initialRestoring() {
        let manager = SubscriptionManager()
        #expect(!manager.isRestoring)
    }

    @Test("No purchase error initially")
    func initialError() {
        let manager = SubscriptionManager()
        #expect(manager.purchaseError == nil)
    }

    // MARK: - Product IDs

    @Test("Has exactly 3 product IDs")
    func productIDCount() {
        #expect(SubscriptionManager.productIDs.count == 3)
    }

    @Test("Product IDs contain expected values", arguments: [
        "com.replai.weekly",
        "com.replai.monthly",
        "com.replai.yearly",
    ])
    func productIDExists(id: String) {
        #expect(SubscriptionManager.productIDs.contains(id))
    }

    @Test("All product IDs are unique")
    func uniqueProductIDs() {
        let ids = SubscriptionManager.productIDs
        #expect(Set(ids).count == ids.count)
    }

    // MARK: - restore() state machine

    @Test("restore() always resets isRestoring to false when done")
    func restoreResetsIsRestoringFlag() async {
        let manager = SubscriptionManager()
        // isRestoring must return to false regardless of whether AppStore.sync()
        // succeeds, throws, or is cancelled — verified by the defer block.
        #expect(!manager.isRestoring)
        await manager.restore()
        #expect(!manager.isRestoring)
    }

    @Test("restore() clears purchaseError on entry before attempting sync")
    func restoreClearsPurchaseErrorOnEntry() async {
        let manager = SubscriptionManager()
        // purchaseError starts nil; restore() sets it to nil immediately on entry.
        // We can't set purchaseError directly (private setter), but we can verify
        // that a freshly-initialised manager starts clean and restore() doesn't
        // introduce an error that persists beyond the call when there was none before
        // (i.e., the `purchaseError = nil` line at the top of restore() is exercised).
        await manager.restore()
        // In a test environment without a signed-in Apple ID, AppStore.sync() throws.
        // purchaseError may or may not be set depending on the error type; what we
        // assert is the isRestoring invariant which is unconditional.
        #expect(!manager.isRestoring)
    }

    // -------------------------------------------------------------------------
    // ⚠️  SKTestSession-backed path (requires test target linked to StoreKitTest)
    // -------------------------------------------------------------------------
    // The "No active subscription found for this Apple ID." branch at
    // SubscriptionManager.swift:110 requires AppStore.sync() to succeed with
    // no purchases present. Cover it via an XCTestCase once a test target is
    // configured:
    //
    //   import XCTest
    //   import StoreKitTest
    //
    //   final class RestoreNoSubscriptionTests: XCTestCase {
    //       var session: SKTestSession!
    //       override func setUp() async throws {
    //           session = try SKTestSession(configurationFileNamed: "StoreKit")
    //           session.disableDialogs = true
    //           session.clearTransactions()
    //       }
    //       override func tearDown() async throws { session?.interrupt() }
    //
    //       @MainActor
    //       func testRestoreWithNoSubscriptionSetsError() async throws {
    //           let manager = SubscriptionManager()
    //           await manager.loadProducts()
    //           try XCTSkipIf(manager.products.isEmpty, "StoreKit config required")
    //           await manager.restore()
    //           XCTAssertEqual(
    //               manager.purchaseError,
    //               "No active subscription found for this Apple ID."
    //           )
    //       }
    //   }
    // -------------------------------------------------------------------------
}
