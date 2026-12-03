import SwiftUI

/// A selectable plan, styled as a radio option.
struct PlanCard: View {
    let plan: SubscriptionPlan
    let detail: PlanDetail
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                    // The selection is also announced as a trait, so the circle can stop growing
                    // and leave the width to the text at the largest sizes.
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .accessibilityHidden(true)

                PlanCardLayout {
                    PlanNameRow(name: planName, isBestValue: plan.isBestValue)

                    PlanDetailText(detail: detail)

                    Text(plan.price, format: .currency(code: plan.currencyCode))
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .strokeBorder(.tint, lineWidth: 2)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(plan.id)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }

    private var planName: LocalizedStringResource {
        switch plan.period {
        case .month: .planMonthlyName
        case .year: .planYearlyName
        }
    }
}

#Preview("English") {
    makePreviewCards()
}

#Preview("Ukrainian") {
    makePreviewCards()
        .environment(\.locale, Locale(identifier: "uk_UA"))
}

#Preview("Largest text size") {
    ScrollView {
        makePreviewCards()
    }
    .environment(\.dynamicTypeSize, .accessibility5)
}

/// Both plans as the paywall shows them, with Monthly selected.
private func makePreviewCards() -> some View {
    let viewModel = PaywallViewModel(
        configuration: .premiumBricks,
        purchaseService: MockPurchaseService(),
        analytics: ConsoleAnalyticsService(),
        onDismiss: {}
    )

    return VStack(spacing: 10) {
        ForEach(viewModel.configuration.plans) { plan in
            PlanCard(
                plan: plan,
                detail: viewModel.detail(for: plan),
                isSelected: plan == viewModel.selectedPlan,
                action: {}
            )
        }
    }
    .padding()
    .background(Theme.background)
    .preferredColorScheme(.light)
}
