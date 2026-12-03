import Foundation
import OSLog

/// Simulates the App Store with a short delay. Nothing is charged.
///
/// - Purchases succeed, unless the app is launched with `-MockPurchaseFails YES`.
/// - Restoring succeeds only after a purchase in the same session, so a fresh launch shows the error.
final class MockPurchaseService: PurchaseService {
    /// The launch argument (read through `UserDefaults`) that makes every purchase fail.
    static let failPurchasesKey = "MockPurchaseFails"

    private(set) var hasActiveSubscription = false
    private let failsPurchases: Bool
    private let delay: Duration
    private let logger = Logger(subsystem: "PaywallTestTask", category: "Purchases")

    init(
        failsPurchases: Bool = UserDefaults.standard.bool(forKey: MockPurchaseService.failPurchasesKey),
        delay: Duration = .seconds(1.5)
    ) {
        self.failsPurchases = failsPurchases
        self.delay = delay
    }

    func purchase(_ plan: SubscriptionPlan) async throws {
        logger.notice("Simulating purchase of \(plan.id, privacy: .public)")
        try await Task.sleep(for: delay)

        if failsPurchases {
            throw PurchaseError.paymentFailed
        }
        hasActiveSubscription = true
    }

    func restorePurchases() async throws {
        logger.notice("Simulating restore")
        try await Task.sleep(for: delay)

        guard hasActiveSubscription else {
            throw PurchaseError.nothingToRestore
        }
    }
}
