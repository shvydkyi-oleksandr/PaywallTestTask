import SwiftUI

/// Restore Purchases, Terms of Use and Privacy Policy.
struct PaywallFooterLinks: View {
    let axis: Axis
    let isRestoring: Bool
    let onRestore: () -> Void
    let onOpenLegalDocument: (LegalDocument) -> Void

    var body: some View {
        layout {
            Button(action: onRestore) {
                ZStack {
                    Text(.footerRestorePurchases)
                        .opacity(isRestoring ? 0 : 1)

                    if isRestoring {
                        ProgressView()
                    }
                }
            }
            .accessibilityLabel(Text(isRestoring ? .footerRestoringPurchases : .footerRestorePurchases))
            .accessibilityIdentifier("paywall.restoreButton")

            Button(.footerTermsOfUse, action: openTermsOfUse)

            Button(.footerPrivacyPolicy, action: openPrivacyPolicy)
        }
        .buttonStyle(FooterLinkButtonStyle())
        .font(.caption)
    }

    private var layout: AnyLayout {
        switch axis {
        case .horizontal: AnyLayout(HStackLayout(spacing: 24))
        case .vertical: AnyLayout(VStackLayout(spacing: 0))
        }
    }

    private func openTermsOfUse() {
        onOpenLegalDocument(.termsOfUse)
    }

    private func openPrivacyPolicy() {
        onOpenLegalDocument(.privacyPolicy)
    }
}

#Preview {
    PaywallFooterLinks(axis: .horizontal, isRestoring: false, onRestore: {}, onOpenLegalDocument: { _ in })
}
