import Foundation

/// Everything the paywall displays. Keeping it as data means it could come from remote config,
/// which is how paywall A/B tests usually swap copy, plans and the default selection.
nonisolated struct PaywallConfiguration: Sendable {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource
    let features: [PaywallFeature]
    let plans: [SubscriptionPlan]
    /// The plan selected when the paywall opens.
    let defaultPlanID: SubscriptionPlan.ID
    let termsOfUseURL: URL
    let privacyPolicyURL: URL

    func url(for document: LegalDocument) -> URL {
        switch document {
        case .termsOfUse: termsOfUseURL
        case .privacyPolicy: privacyPolicyURL
        }
    }
}
