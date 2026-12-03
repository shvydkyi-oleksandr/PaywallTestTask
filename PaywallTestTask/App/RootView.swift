import SwiftUI

/// Opens on the paywall. Closing it, or subscribing, shows a placeholder for the rest of the app.
struct RootView: View {
    @State private var isShowingPaywall = true
    // Kept for the whole session, so a purchase can be restored after reopening the paywall.
    @State private var purchaseService = MockPurchaseService()
    @State private var analytics = ConsoleAnalyticsService()

    var body: some View {
        if isShowingPaywall {
            PaywallView(
                configuration: .premiumBricks,
                purchaseService: purchaseService,
                analytics: analytics,
                onDismiss: hidePaywall
            )
        } else {
            HomePlaceholderView(
                isSubscribed: purchaseService.hasActiveSubscription,
                onShowPaywall: showPaywall
            )
        }
    }

    private func hidePaywall() {
        isShowingPaywall = false
    }

    private func showPaywall() {
        isShowingPaywall = true
    }
}

#Preview {
    RootView()
}
