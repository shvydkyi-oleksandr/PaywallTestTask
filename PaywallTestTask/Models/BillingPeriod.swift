/// How often a subscription renews.
nonisolated enum BillingPeriod: Hashable, Sendable {
    case month
    case year

    /// The number of months one billing cycle covers.
    var months: Int {
        switch self {
        case .month: 1
        case .year: 12
        }
    }
}
