@testable import PaywallTestTask

/// A purchase service whose outcome each test sets.
@MainActor
final class StubPurchaseService: PurchaseService {
    var purchaseError: PurchaseError?
    var restoreError: PurchaseError?
    /// When true, `purchase(_:)` waits until `finishPurchase()` is called, so a test can act mid-purchase.
    var holdsPurchase = false

    private(set) var purchasedPlanIDs: [SubscriptionPlan.ID] = []
    private(set) var restoreCallCount = 0
    private var heldPurchase: CheckedContinuation<Void, Never>?

    func purchase(_ plan: SubscriptionPlan) async throws {
        purchasedPlanIDs.append(plan.id)

        if holdsPurchase {
            await withCheckedContinuation { heldPurchase = $0 }
        }

        if let purchaseError {
            throw purchaseError
        }
    }

    func restorePurchases() async throws {
        restoreCallCount += 1

        if let restoreError {
            throw restoreError
        }
    }

    func finishPurchase() {
        heldPurchase?.resume()
        heldPurchase = nil
    }
}
