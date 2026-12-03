import Foundation

/// A subscription option on the paywall.
///
/// In production this would be built from a StoreKit or RevenueCat product; here it is sample data.
nonisolated struct SubscriptionPlan: Identifiable, Hashable, Sendable {
    /// The store product identifier.
    let id: String
    let period: BillingPeriod
    let price: Decimal
    let currencyCode: String
    /// The length of the introductory free trial, or `nil` when the plan has none.
    let freeTrialDays: Int?
    let isBestValue: Bool
    /// The saving to advertise, as a fraction such as 0.3, when it's set by marketing rather than
    /// calculated from the prices. `nil` means calculate it.
    let advertisedSavings: Double?

    var hasFreeTrial: Bool {
        freeTrialDays != nil
    }

    /// The price spread evenly across the months of one billing cycle.
    var monthlyEquivalentPrice: Decimal {
        price / Decimal(period.months)
    }
}
