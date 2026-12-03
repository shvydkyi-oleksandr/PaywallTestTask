import SwiftUI

struct PaywallView: View {
    @StateObject private var viewModel: PaywallViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var minimumHeightForPinnedFooter: CGFloat = 720

    init(
        configuration: PaywallConfiguration,
        purchaseService: any PurchaseService,
        analytics: any AnalyticsService,
        onDismiss: @escaping () -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: PaywallViewModel(
                configuration: configuration,
                purchaseService: purchaseService,
                analytics: analytics,
                onDismiss: onDismiss
            )
        )
    }

    var body: some View {
        GeometryReader { viewport in
            let pinsFooter = viewport.size.height >= minimumHeightForPinnedFooter
                && !dynamicTypeSize.isAccessibilitySize

            paywallContent(pinsFooter: pinsFooter)
        }
        .overlay(alignment: .topTrailing) {
            CloseButton(action: viewModel.close)
                .padding(.trailing, 8)
        }
        .background(Theme.background)
        .disabled(viewModel.isBusy)
        .onAppear(perform: viewModel.paywallAppeared)
        .alert(
            Text(viewModel.alert?.title ?? ""),
            isPresented: $viewModel.isShowingAlert,
            presenting: viewModel.alert
        ) { _ in
            Button(.alertOk, role: .cancel) {}
        } message: { alert in
            Text(alert.message)
        }
    }

    /// On short screens, scrolling reveals the prices before the purchase button.
    private func paywallContent(pinsFooter: Bool) -> some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    PaywallHeaderView(title: configuration.title, subtitle: configuration.subtitle)

                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(configuration.features) { feature in
                            FeatureRow(feature: feature)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    // Takes up any extra height, so the plans stay next to the button on tall screens.
                    Spacer(minLength: 32)

                    VStack(spacing: 10) {
                        ForEach(configuration.plans) { plan in
                            PlanCard(
                                plan: plan,
                                detail: viewModel.detail(for: plan),
                                isSelected: plan == viewModel.selectedPlan
                            ) {
                                viewModel.select(plan)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.horizontalPadding)
                    .frame(maxWidth: Theme.contentMaxWidth)

                    if pinsFooter == false {
                        footer()
                            .frame(maxWidth: Theme.contentMaxWidth)
                            .padding(.bottom, 24)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        // The artwork runs up under the status bar, as in the mockup.
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if pinsFooter {
                footer()
                    .frame(maxWidth: Theme.contentMaxWidth)
                    .frame(maxWidth: .infinity)
                    .background(Theme.background)
            }
        }
    }

    private var configuration: PaywallConfiguration {
        viewModel.configuration
    }

    private func footer() -> PaywallFooterView {
        PaywallFooterView(
            callToAction: viewModel.callToAction,
            state: viewModel.state,
            onPurchase: purchase,
            onRestore: restore,
            onShowLegalDocument: viewModel.showLegalDocument
        )
    }

    private func purchase() {
        Task {
            await viewModel.purchaseSelectedPlan()
        }
    }

    private func restore() {
        Task {
            await viewModel.restorePurchases()
        }
    }
}

#Preview("English") {
    makePreviewPaywall()
}

#Preview("Ukrainian") {
    makePreviewPaywall()
        .environment(\.locale, Locale(identifier: "uk_UA"))
}

#Preview("Largest text size") {
    makePreviewPaywall()
        .environment(\.dynamicTypeSize, .accessibility5)
}

/// iPhone SE size (375 × 667): the plans and footer scroll together.
/// Pick an iPhone SE in the canvas device menu to include the status bar.
#Preview("Small screen") {
    makePreviewPaywall()
        .frame(width: 375, height: 667)
}

/// The paywall with the mock store, in light mode as the app shows it.
private func makePreviewPaywall() -> some View {
    PaywallView(
        configuration: .premiumBricks,
        purchaseService: MockPurchaseService(),
        analytics: ConsoleAnalyticsService(),
        onDismiss: {}
    )
    .preferredColorScheme(.light)
}
