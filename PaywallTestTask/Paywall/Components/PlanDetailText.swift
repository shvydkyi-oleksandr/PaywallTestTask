import SwiftUI

/// Formats a `PlanDetail` for the current locale.
struct PlanDetailText: View {
    let detail: PlanDetail

    @Environment(\.locale) private var locale

    var body: some View {
        Text(resource)
            .font(.footnote)
            .foregroundStyle(Theme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("plan.detail")
    }

    private var resource: LocalizedStringResource {
        switch detail {
        case .freeTrial(let days, .month):
            .planDetailFreeTrialMonthly(days)
        case .freeTrial(let days, .year):
            .planDetailFreeTrialYearly(days)
        case .monthlyEquivalent(let price, let currencyCode, let savings?):
            .planDetailMonthlyEquivalentWithSavings(
                formatted(price, currencyCode: currencyCode),
                savings.formatted(.savings.locale(locale))
            )
        case .monthlyEquivalent(let price, let currencyCode, nil):
            .planDetailMonthlyEquivalent(formatted(price, currencyCode: currencyCode))
        case .billed(.month):
            .planDetailBilledMonthly
        case .billed(.year):
            .planDetailBilledYearly
        }
    }

    /// Uses the view's locale rather than `Locale.current`, so previews and per-view overrides apply.
    private func formatted(_ price: Decimal, currencyCode: String) -> String {
        price.formatted(.currency(code: currencyCode).locale(locale))
    }
}

#Preview {
    VStack(alignment: .leading) {
        PlanDetailText(detail: .freeTrial(days: 7, period: .month))
        PlanDetailText(detail: .monthlyEquivalent(price: Decimal(1_083) / 100, currencyCode: "USD", savings: 0.27735))
    }
}
