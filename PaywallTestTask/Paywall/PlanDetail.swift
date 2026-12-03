import Foundation

/// The secondary line on a plan card. The view model picks the case; the view formats it.
nonisolated enum PlanDetail: Equatable, Sendable {
    /// "7-day free trial, then billed monthly"
    case freeTrial(days: Int, period: BillingPeriod)
    /// "$10.83 / month | Save 30%". `savings` is a fraction, such as 0.3, or `nil` when there's nothing to compare with.
    case monthlyEquivalent(price: Decimal, currencyCode: String, savings: Double?)
    /// "Billed monthly"
    case billed(BillingPeriod)
}
