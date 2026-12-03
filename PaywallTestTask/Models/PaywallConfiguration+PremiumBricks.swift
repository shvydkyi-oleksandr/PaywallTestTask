import Foundation

extension PaywallConfiguration {
    /// The Premium Bricks preset uses generated localization resources on the main actor.
    @MainActor static let premiumBricks = PaywallConfiguration(
        title: .paywallTitle,
        subtitle: .paywallSubtitle,
        features: [
            PaywallFeature(
                id: "pieces",
                iconName: "FeaturePieces",
                title: .featurePiecesTitle,
                subtitle: .featurePiecesSubtitle
            ),
            PaywallFeature(
                id: "shipping",
                iconName: "FeatureShipping",
                title: .featureShippingTitle,
                subtitle: .featureShippingSubtitle
            ),
            PaywallFeature(
                id: "guides",
                iconName: "FeatureGuides",
                title: .featureGuidesTitle,
                subtitle: .featureGuidesSubtitle
            ),
            PaywallFeature(
                id: "cancel",
                iconName: "FeatureCancel",
                title: .featureCancelTitle,
                subtitle: .featureCancelSubtitle
            ),
        ],
        plans: [
            SubscriptionPlan(
                id: "com.example.premiumbricks.yearly",
                period: .year,
                // Built from an integer so the Decimal is exact; a 129.99 literal goes through Double.
                price: Decimal(12_999) / 100,
                currencyCode: "USD",
                freeTrialDays: nil,
                isBestValue: true
            ),
            SubscriptionPlan(
                id: "com.example.premiumbricks.monthly",
                period: .month,
                price: Decimal(1_499) / 100,
                currencyCode: "USD",
                freeTrialDays: 7,
                isBestValue: false
            ),
        ],
        defaultPlanID: "com.example.premiumbricks.monthly"
    )
}
