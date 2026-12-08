import Testing
import Foundation
@testable import ReplAI

// MARK: - PaywallViewModel Tests

@Suite("PaywallViewModel")
@MainActor
struct PaywallViewModelTests {

    // MARK: - Initial state

    @Test("Starts with no selected product")
    func initialSelection() {
        let vm = PaywallViewModel()
        #expect(vm.selectedProduct == nil)
    }

    @Test("Starts not purchasing")
    func initialPurchasing() {
        let vm = PaywallViewModel()
        #expect(!vm.isPurchasing)
    }

    // MARK: - Purchase without selection

    @Test("Purchase does nothing when no product selected")
    func purchaseWithoutSelection() async {
        let vm = PaywallViewModel()
        let manager = SubscriptionManager()
        await vm.purchase(using: manager)
        #expect(!vm.isPurchasing)
    }
}

// MARK: - PlanRowView savings

@Suite("PlanRowView savings")
struct PlanRowSavingsTests {
    @Test("Rounds to nearest percent instead of truncating")
    func rounds() {
        // weekly 1 * 52 = 52; price 26.04 -> 49.92% saved -> 50
        #expect(PlanRowView.savingsPercent(price: Decimal(string: "26.04")!, weeklyPrice: 1, weeksInPeriod: 52) == 50)
    }

    @Test("No badge when price is not below the weekly equivalent")
    func noBadge() {
        #expect(PlanRowView.savingsPercent(price: 52, weeklyPrice: 1, weeksInPeriod: 52) == nil)
        #expect(PlanRowView.savingsPercent(price: 60, weeklyPrice: 1, weeksInPeriod: 52) == nil)
    }
}
