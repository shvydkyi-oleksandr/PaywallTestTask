import SwiftUI

/// Restore Purchases, Terms of Use and Privacy Policy.
struct PaywallFooterLinks: View {
    let axis: Axis
    let isRestoring: Bool
    let onRestore: () -> Void
    let onShowLegalDocument: (LegalDocument) -> Void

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

            Button(LegalDocument.termsOfUse.title) {
                onShowLegalDocument(.termsOfUse)
            }

            Button(LegalDocument.privacyPolicy.title) {
                onShowLegalDocument(.privacyPolicy)
            }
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
}

#Preview {
    PaywallFooterLinks(axis: .horizontal, isRestoring: false, onRestore: {}, onShowLegalDocument: { _ in })
}
