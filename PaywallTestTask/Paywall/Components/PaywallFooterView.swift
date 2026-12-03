import SwiftUI

/// The pinned bottom area: the main button, the renewal terms and the footer links.
struct PaywallFooterView: View {
    let callToAction: CallToAction
    let state: PurchaseState
    let onPurchase: () -> Void
    let onRestore: () -> Void
    let onOpenLegalDocument: (LegalDocument) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button(action: onPurchase) {
                ZStack {
                    Text(callToActionTitle)
                        .opacity(isPurchasing ? 0 : 1)

                    if isPurchasing {
                        ProgressView()
                            .tint(.white)
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityLabel(Text(isPurchasing ? .footerPurchasing : callToActionTitle))
            .accessibilityIdentifier("paywall.primaryButton")

            Text(.footerRenewalTerms)
                .font(.caption2)
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)

            // Stacks the links when larger text sizes no longer fit them on one line.
            ViewThatFits {
                footerLinks(axis: .horizontal)
                footerLinks(axis: .vertical)
            }
            // The mockup puts the link text just above the home indicator, so the lower part of
            // each link's 44-point tap area overlaps that inset, as the system's own bottom bars do.
            .padding(.bottom, -14)
        }
        .padding(.horizontal, Theme.horizontalPadding)
        .padding(.top, 16)
        // Always take the full natural height. If squeezed, the renewal text would truncate and
        // ViewThatFits would fall back to stacking the links even when they fit side by side.
        .fixedSize(horizontal: false, vertical: true)
    }

    private var isPurchasing: Bool {
        state == .loading(.purchase)
    }

    private var callToActionTitle: LocalizedStringResource {
        switch callToAction {
        case .startFreeTrial: .footerStartFreeTrial
        case .continue: .footerContinue
        }
    }

    private func footerLinks(axis: Axis) -> PaywallFooterLinks {
        PaywallFooterLinks(
            axis: axis,
            isRestoring: state == .loading(.restore),
            onRestore: onRestore,
            onOpenLegalDocument: onOpenLegalDocument
        )
    }
}

#Preview {
    PaywallFooterView(
        callToAction: .startFreeTrial,
        state: .idle,
        onPurchase: {},
        onRestore: {},
        onOpenLegalDocument: { _ in }
    )
    .background(Theme.background)
}
