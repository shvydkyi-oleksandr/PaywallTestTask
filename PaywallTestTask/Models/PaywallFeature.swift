import Foundation

/// One benefit row on the paywall.
nonisolated struct PaywallFeature: Identifiable, Sendable {
    let id: String
    /// The name of a template image in the asset catalog.
    let iconName: String
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource
}
