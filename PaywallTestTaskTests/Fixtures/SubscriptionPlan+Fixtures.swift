@testable import PaywallTestTask

extension SubscriptionPlan {
    /// A copy of the plan with a different advertised savings figure.
    func withAdvertisedSavings(_ advertisedSavings: Double?) -> SubscriptionPlan {
        SubscriptionPlan(
            id: id,
            period: period,
            price: price,
            currencyCode: currencyCode,
            freeTrialDays: freeTrialDays,
            isBestValue: isBestValue,
            advertisedSavings: advertisedSavings
        )
    }
}
