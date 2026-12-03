import SwiftUI

struct PaywallView: View {
    @StateObject private var viewModel: PaywallViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
        // Respects the safe area, so its insets are the device's own, such as the home indicator's.
        GeometryReader { window in
            scrollingContent
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if pinsFooter {
                        footer(bottomOverlap: min(14, window.safeAreaInsets.bottom))
                            .background(Theme.background)
                    }
                }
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

    private var scrollingContent: some View {
        GeometryReader { proxy in
            ScrollView {
                PaywallContentLayout(minimumHeight: proxy.size.height) {
                    PaywallHeaderView(title: configuration.title, subtitle: configuration.subtitle)

                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(configuration.features) { feature in
                            FeatureRow(feature: feature)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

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

                    if pinsFooter == false {
                        footer(bottomOverlap: 0)
                            .padding(.bottom, 10)
                    }
                }
            }
        }
        // The artwork runs up under the status bar, as in the mockup.
        .ignoresSafeArea(edges: .top)
    }

    /// Keeps the purchase button on screen at standard text sizes, where `PaywallContentLayout` shrinks the
    /// artwork so the plans fit above it. At accessibility sizes a pinned footer would cover most of the
    /// screen, so it scrolls after the plans instead.
    private var pinsFooter: Bool {
        dynamicTypeSize.isAccessibilitySize == false
    }

    private var configuration: PaywallConfiguration {
        viewModel.configuration
    }

    private func footer(bottomOverlap: CGFloat) -> PaywallFooterView {
        PaywallFooterView(
            callToAction: viewModel.callToAction,
            state: viewModel.state,
            onPurchase: purchase,
            onRestore: restore,
            onShowLegalDocument: viewModel.showLegalDocument,
            bottomOverlap: bottomOverlap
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

/// iPhone SE size (375 × 667): the artwork shrinks so the plans fit above the purchase button.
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
