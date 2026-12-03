import Foundation

extension PaywallConfiguration {
    /// The content from the Figma mockup. Immutable and `Sendable`, so it needs no actor isolation.
    nonisolated static let premiumBricks = PaywallConfiguration(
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
                isBestValue: true,
                // The mockup's figure. The prices alone give 27.7% (129.99 against 12 × 14.99).
                advertisedSavings: 0.3
            ),
            SubscriptionPlan(
                id: "com.example.premiumbricks.monthly",
                period: .month,
                price: Decimal(1_499) / 100,
                currencyCode: "USD",
                freeTrialDays: 7,
                isBestValue: false,
                advertisedSavings: nil
            ),
        ],
        defaultPlanID: "com.example.premiumbricks.monthly",
        termsOfUseURL: placeholderURL("https://example.com/terms"),
        privacyPolicyURL: placeholderURL("https://example.com/privacy")
    )

    private nonisolated static func placeholderURL(_ string: String) -> URL {
        guard let url = URL(string: string) else {
            fatalError("Invalid placeholder URL: \(string)")
        }
        return url
    }
}
