import Foundation
import Testing
@testable import PaywallTestTask

@MainActor
struct PaywallViewModelTests {
    let purchaseService = StubPurchaseService()
    let analytics = SpyAnalyticsService()
    let dismissCounter = CallCounter()
    let sut: PaywallViewModel

    let monthlyPlan: SubscriptionPlan
    let yearlyPlan: SubscriptionPlan

    init() throws {
        let configuration = PaywallConfiguration.premiumBricks
        monthlyPlan = try #require(configuration.plans.first { $0.period == .month })
        yearlyPlan = try #require(configuration.plans.first { $0.period == .year })

        let dismissCounter = dismissCounter
        sut = PaywallViewModel(
            configuration: configuration,
            purchaseService: purchaseService,
            analytics: analytics,
            onDismiss: { dismissCounter.record() }
        )
    }

    // MARK: - Plans

    @Test func opensWithTheConfiguredDefaultPlan() {
        #expect(sut.selectedPlan == monthlyPlan, "The first mockup frame has Monthly selected.")
        #expect(sut.state == .idle)
    }

    @Test(arguments: [
        (BillingPeriod.month, CallToAction.startFreeTrial),
        (BillingPeriod.year, CallToAction.continue),
    ])
    func callToActionFollowsSelectedPlan(period: BillingPeriod, expected: CallToAction) throws {
        let plan = try #require(sut.configuration.plans.first { $0.period == period })

        sut.select(plan)

        #expect(sut.callToAction == expected)
    }

    @Test func selectingAPlanTracksIt() {
        sut.select(yearlyPlan)

        #expect(sut.selectedPlan == yearlyPlan)
        #expect(analytics.events == [.planSelected(planID: yearlyPlan.id)])
    }

    @Test func reselectingTheSelectedPlanIsNotTracked() {
        sut.select(monthlyPlan)

        #expect(analytics.events.isEmpty)
    }

    @Test func monthlyPlanDetailShowsFreeTrial() {
        #expect(sut.detail(for: monthlyPlan) == .freeTrial(days: 7, period: .month))
    }

    @Test func yearlyPlanDetailShowsMonthlyPriceAndCalculatedSavings() throws {
        let expectedPrice = try #require(Decimal(string: "10.8325"), "$129.99 / 12")
        let savings = try #require(sut.savings(for: yearlyPlan))

        // $129.99 against 12 × $14.99 saves 27.7%.
        #expect(abs(savings - 0.27735) < 0.0001)
        #expect(sut.detail(for: yearlyPlan) == .monthlyEquivalent(
            price: expectedPrice,
            currencyCode: "USD",
            savings: savings
        ))
    }

    @Test func yearlyPlanHasNoSavingsWithoutAMonthlyPlan() {
        let sut = PaywallViewModel(
            configuration: .fixture(plans: [yearlyPlan]),
            purchaseService: purchaseService,
            analytics: analytics,
            onDismiss: {}
        )

        #expect(sut.detail(for: yearlyPlan) == .monthlyEquivalent(
            price: yearlyPlan.monthlyEquivalentPrice,
            currencyCode: "USD",
            savings: nil
        ))
    }

    // MARK: - Purchase

    @Test func successfulPurchaseShowsSuccessAndTracksIt() async {
        await sut.purchaseSelectedPlan()

        #expect(sut.state == .success(.purchase))
        #expect(sut.alert?.title == String(localized: .alertPurchaseSucceededTitle))
        #expect(sut.alert?.message == String(localized: .alertPurchaseSucceededTrialMessage(7)))
        #expect(purchaseService.purchasedPlanIDs == [monthlyPlan.id])
        #expect(analytics.events == [
            .purchaseStarted(planID: monthlyPlan.id),
            .purchaseCompleted(planID: monthlyPlan.id),
        ])
    }

    @Test func failedPurchaseShowsTheError() async {
        purchaseService.purchaseError = .paymentFailed

        await sut.purchaseSelectedPlan()

        let expectedMessage = String(localized: .errorPaymentFailed)
        #expect(sut.state == .failure(.purchase, message: expectedMessage))
        #expect(sut.alert?.title == String(localized: .alertPurchaseFailedTitle))
    }

    @Test func cancelledPurchaseReturnsToIdleWithoutAnAlert() async {
        purchaseService.purchaseError = .cancelled

        await sut.purchaseSelectedPlan()

        #expect(sut.state == .idle)
        #expect(sut.alert == nil)
        #expect(analytics.events.last == .purchaseCancelled(planID: monthlyPlan.id))
    }

    // The time limit turns a stuck held purchase into a failure instead of a hang.
    @Test(.timeLimit(.minutes(1)))
    func controlsAreIgnoredWhilePurchasing() async {
        purchaseService.holdsPurchase = true
        let purchase = Task { await sut.purchaseSelectedPlan() }

        while sut.isBusy == false {
            await Task.yield()
        }

        sut.select(yearlyPlan)
        await sut.purchaseSelectedPlan()
        await sut.restorePurchases()
        sut.close()

        #expect(sut.selectedPlan == monthlyPlan, "Selection is locked during a purchase.")
        #expect(purchaseService.purchasedPlanIDs == [monthlyPlan.id], "A second tap must not start another purchase.")
        #expect(purchaseService.restoreCallCount == 0)
        #expect(dismissCounter.count == 0)

        purchaseService.finishPurchase()
        await purchase.value

        #expect(sut.state == .success(.purchase))
    }

    // MARK: - Restore

    @Test func restoreWithNothingToRestoreShowsTheError() async {
        purchaseService.restoreError = .nothingToRestore

        await sut.restorePurchases()

        let expectedMessage = String(localized: .errorNothingToRestore)
        #expect(sut.state == .failure(.restore, message: expectedMessage))
        #expect(sut.alert?.title == String(localized: .alertRestoreFailedTitle))
    }

    @Test func successfulRestoreShowsSuccess() async {
        await sut.restorePurchases()

        #expect(sut.state == .success(.restore))
        #expect(analytics.events == [.restoreStarted, .restoreCompleted])
    }

    // MARK: - Dismissal

    @Test(arguments: [
        (LegalDocument.termsOfUse, String(localized: .footerTermsOfUse)),
        (LegalDocument.privacyPolicy, String(localized: .footerPrivacyPolicy)),
    ])
    func legalDocumentShowsAndDismissesItsPlaceholder(
        document: LegalDocument,
        expectedTitle: String
    ) {
        sut.showLegalDocument(document)

        #expect(sut.alert?.title == expectedTitle)
        #expect(sut.alert?.message == String(localized: .alertLegalDocumentPlaceholder))
        #expect(analytics.events == [.legalDocumentTapped(document)])

        sut.isShowingAlert = false

        #expect(sut.alert == nil)
        #expect(sut.state == .idle)
        #expect(dismissCounter.count == 0)
    }

    @Test func dismissingTheSuccessAlertClosesThePaywall() async {
        await sut.purchaseSelectedPlan()

        sut.isShowingAlert = false

        #expect(sut.state == .idle)
        #expect(dismissCounter.count == 1)
    }

    @Test func dismissingAnErrorAlertKeepsThePaywallOpen() async {
        purchaseService.purchaseError = .paymentFailed
        await sut.purchaseSelectedPlan()

        sut.isShowingAlert = false

        #expect(sut.state == .idle)
        #expect(dismissCounter.count == 0)
    }

    @Test func closeTracksAndDismisses() {
        sut.close()

        #expect(analytics.events == [.paywallClosed])
        #expect(dismissCounter.count == 1)
    }
}
