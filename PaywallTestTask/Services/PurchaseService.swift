/// The store the paywall buys from.
///
/// The app uses `MockPurchaseService`. A RevenueCat or StoreKit implementation could replace it
/// without changing `PaywallViewModel`.
protocol PurchaseService {
    /// Buys the plan. Throws `PurchaseError.cancelled` when the user backs out of the store sheet.
    func purchase(_ plan: SubscriptionPlan) async throws

    /// Restores earlier purchases. Throws `PurchaseError.nothingToRestore` when there are none.
    func restorePurchases() async throws
}
