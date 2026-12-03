import Testing
@testable import PaywallTestTask

/// The simulated store drives the error and restore states a reviewer reaches in the running app.
@MainActor
struct MockPurchaseServiceTests {
    let plan: SubscriptionPlan

    init() throws {
        plan = try #require(PaywallConfiguration.premiumBricks.plans.first)
    }

    @Test func purchaseActivatesTheSubscription() async throws {
        let sut = MockPurchaseService(failsPurchases: false, delay: .zero)

        try await sut.purchase(plan)

        #expect(sut.hasActiveSubscription)
    }

    @Test func failingPurchaseThrowsAndActivatesNothing() async {
        let sut = MockPurchaseService(failsPurchases: true, delay: .zero)

        await #expect(throws: PurchaseError.paymentFailed) {
            try await sut.purchase(plan)
        }
        #expect(sut.hasActiveSubscription == false)
    }

    @Test func restoreFailsBeforeAnyPurchase() async {
        let sut = MockPurchaseService(failsPurchases: false, delay: .zero)

        await #expect(throws: PurchaseError.nothingToRestore) {
            try await sut.restorePurchases()
        }
    }

    @Test func restoreSucceedsAfterAPurchase() async throws {
        let sut = MockPurchaseService(failsPurchases: false, delay: .zero)
        try await sut.purchase(plan)

        try await sut.restorePurchases()

        #expect(sut.hasActiveSubscription)
    }
}
