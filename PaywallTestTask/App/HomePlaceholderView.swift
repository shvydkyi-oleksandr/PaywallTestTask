import SwiftUI

/// Stands in for the rest of the app after the paywall closes.
struct HomePlaceholderView: View {
    let isSubscribed: Bool
    let onShowPaywall: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: isSubscribed ? "checkmark.seal.fill" : "shippingbox")
                .font(.largeTitle)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            Text(isSubscribed ? .homeSubscribedTitle : .homeFreeTitle)
                .font(.title2.bold())

            Text(.homeNote)
                .foregroundStyle(Theme.secondaryText)

            Button(.homeShowPaywall, action: onShowPaywall)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("home.showPaywallButton")
        }
        .multilineTextAlignment(.center)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}

#Preview {
    HomePlaceholderView(isSubscribed: false, onShowPaywall: {})
}
