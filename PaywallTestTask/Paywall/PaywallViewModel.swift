import Combine
import Foundation

/// Drives the paywall: plan selection, the purchase and restore flows, and analytics.
///
/// Uses `ObservableObject` because `@Observable` needs iOS 17 and the app supports iOS 16.
final class PaywallViewModel: ObservableObject {
    let configuration: PaywallConfiguration

    @Published private(set) var selectedPlan: SubscriptionPlan
    @Published private(set) var state = PurchaseState.idle
    @Published private var legalAlert: PaywallAlert?

    private let purchaseService: any PurchaseService
    private let analytics: any AnalyticsService
    private let onDismiss: () -> Void

    init(
        configuration: PaywallConfiguration,
        purchaseService: any PurchaseService,
        analytics: any AnalyticsService,
        onDismiss: @escaping () -> Void
    ) {
        precondition(!configuration.plans.isEmpty, "A paywall needs at least one plan.")
        self.configuration = configuration
        self.selectedPlan = configuration.plans.first { $0.id == configuration.defaultPlanID }
            ?? configuration.plans[0]
        self.purchaseService = purchaseService
        self.analytics = analytics
        self.onDismiss = onDismiss
    }

    // MARK: - Derived state

    /// True while a purchase or restore is running. The view disables its controls then.
    var isBusy: Bool {
        state.isLoading
    }

    var callToAction: CallToAction {
        selectedPlan.hasFreeTrial ? .startFreeTrial : .continue
    }

    func detail(for plan: SubscriptionPlan) -> PlanDetail {
        if let days = plan.freeTrialDays {
            return .freeTrial(days: days, period: plan.period)
        }

        guard plan.period.months > 1 else {
            return .billed(plan.period)
        }

        return .monthlyEquivalent(
            price: plan.monthlyEquivalentPrice,
            currencyCode: plan.currencyCode,
            savings: savings(for: plan)
        )
    }

    /// The fraction saved compared with paying for the monthly plan over the same period.
    func savings(for plan: SubscriptionPlan) -> Double? {
        guard
            plan.period.months > 1,
            let monthlyPlan = configuration.plans.first(where: {
                $0.period == .month && $0.currencyCode == plan.currencyCode
            })
        else {
            return nil
        }

        let fullPrice = monthlyPlan.price * Decimal(plan.period.months)
        guard fullPrice > 0 else { return nil }

        let fraction = 1 - plan.price / fullPrice
        guard fraction > 0 else { return nil }
        return NSDecimalNumber(decimal: fraction).doubleValue
    }

    var alert: PaywallAlert? {
        switch state {
        case .success(.purchase):
            PaywallAlert(title: String(localized: .alertPurchaseSucceededTitle), message: purchaseSuccessMessage)
        case .success(.restore):
            PaywallAlert(
                title: String(localized: .alertRestoreSucceededTitle),
                message: String(localized: .alertRestoreSucceededMessage)
            )
        case .failure(.purchase, let message):
            PaywallAlert(title: String(localized: .alertPurchaseFailedTitle), message: message)
        case .failure(.restore, let message):
            PaywallAlert(title: String(localized: .alertRestoreFailedTitle), message: message)
        case .idle:
            legalAlert
        case .loading:
            nil
        }
    }

    /// Bound to the alert. When the alert is dismissed, SwiftUI sets this to false, which moves the flow on.
    var isShowingAlert: Bool {
        get { alert != nil }
        set {
            if !newValue {
                dismissAlert()
            }
        }
    }

    private var purchaseSuccessMessage: String {
        if let days = selectedPlan.freeTrialDays {
            String(localized: .alertPurchaseSucceededTrialMessage(days))
        } else {
            String(localized: .alertPurchaseSucceededMessage)
        }
    }

    // MARK: - Intents

    func paywallAppeared() {
        analytics.track(.paywallShown)
    }

    func select(_ plan: SubscriptionPlan) {
        guard !isBusy, plan != selectedPlan else { return }
        selectedPlan = plan
        analytics.track(.planSelected(planID: plan.id))
    }

    func purchaseSelectedPlan() async {
        guard !isBusy else { return }

        let plan = selectedPlan
        analytics.track(.purchaseStarted(planID: plan.id))
        state = .loading(.purchase)

        do {
            try await purchaseService.purchase(plan)
            analytics.track(.purchaseCompleted(planID: plan.id))
            state = .success(.purchase)
        } catch PurchaseError.cancelled {
            // Backing out of the store sheet is a choice, not an error, so no alert.
            analytics.track(.purchaseCancelled(planID: plan.id))
            state = .idle
        } catch {
            analytics.track(.purchaseFailed(planID: plan.id, reason: String(describing: error)))
            state = .failure(.purchase, message: error.localizedDescription)
        }
    }

    func restorePurchases() async {
        guard !isBusy else { return }

        analytics.track(.restoreStarted)
        state = .loading(.restore)

        do {
            try await purchaseService.restorePurchases()
            analytics.track(.restoreCompleted)
            state = .success(.restore)
        } catch {
            analytics.track(.restoreFailed(reason: String(describing: error)))
            state = .failure(.restore, message: error.localizedDescription)
        }
    }

    func showLegalDocument(_ document: LegalDocument) {
        guard state == .idle, legalAlert == nil else { return }

        analytics.track(.legalDocumentTapped(document))
        legalAlert = PaywallAlert(
            title: String(localized: document.title),
            message: String(localized: .alertLegalDocumentPlaceholder)
        )
    }

    func close() {
        guard !isBusy else { return }
        analytics.track(.paywallClosed)
        onDismiss()
    }

    /// After success the paywall closes, as it would once the user is subscribed. After a failure it returns to idle.
    func dismissAlert() {
        switch state {
        case .success:
            state = .idle
            onDismiss()
        case .failure:
            state = .idle
        case .idle:
            legalAlert = nil
        case .loading:
            break
        }
    }
}
