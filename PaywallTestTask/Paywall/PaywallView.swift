import SwiftUI

struct PaywallView: View {
    @StateObject private var viewModel: PaywallViewModel
    @Environment(\.openURL) private var openURL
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

    private var configuration: PaywallConfiguration {
        viewModel.configuration
    }

    /// Keeps the button on screen at standard text sizes. At accessibility sizes a pinned footer would
    /// cover most of the screen, so it scrolls with the content instead.
    private var pinsFooter: Bool {
        dynamicTypeSize.isAccessibilitySize == false
    }

    private func footer() -> PaywallFooterView {
        PaywallFooterView(
            callToAction: viewModel.callToAction,
            state: viewModel.state,
            onPurchase: purchase,
            onRestore: restore,
            onOpenLegalDocument: open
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

    private func open(_ document: LegalDocument) {
        viewModel.legalDocumentOpened(document)
        openURL(configuration.url(for: document))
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

/// iPhone SE size (375 × 667), the smallest screen that runs iOS 16: the plans scroll under the pinned
/// button. A frame rather than the `.fixedLayout` preview trait, which needs iOS 17; it leaves out the
/// SE's status bar, so pick an iPhone SE in the canvas's device menu for an exact check.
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
