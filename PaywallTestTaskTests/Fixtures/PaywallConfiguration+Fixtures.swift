import Foundation
@testable import PaywallTestTask

extension PaywallConfiguration {
    /// The Premium Bricks copy with a custom set of plans.
    static func fixture(plans: [SubscriptionPlan]) -> PaywallConfiguration {
        let base = PaywallConfiguration.premiumBricks

        return PaywallConfiguration(
            title: base.title,
            subtitle: base.subtitle,
            features: base.features,
            plans: plans,
            defaultPlanID: plans[0].id,
            termsOfUseURL: base.termsOfUseURL,
            privacyPolicyURL: base.privacyPolicyURL
        )
    }
}
