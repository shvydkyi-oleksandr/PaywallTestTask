import XCTest

/// Checks the task's requirements in the running app: the paywall is the launch screen, the loading, disabled,
/// success and error states can be reached, and the screen passes Apple's accessibility audit in both languages.
final class PaywallTestTaskUITests: XCTestCase {
    private let timeout = 5.0

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPaywallIsTheLaunchScreenAndButtonFollowsTheSelectedPlan() {
        let app = launchApp()

        let primaryButton = app.buttons["paywall.primaryButton"]
        XCTAssertTrue(primaryButton.waitForExistence(timeout: timeout))
        XCTAssertEqual(primaryButton.label, "Start Free Trial")

        app.buttons["com.example.premiumbricks.yearly"].tap()
        XCTAssertEqual(primaryButton.label, "Continue")
    }

    @MainActor
    func testPaywallIsLocalizedInUkrainian() {
        let app = launchApp(language: "uk", locale: "uk_UA")

        let primaryButton = app.buttons["paywall.primaryButton"]
        XCTAssertTrue(primaryButton.waitForExistence(timeout: timeout))
        XCTAssertEqual(primaryButton.label, "Спробувати безкоштовно")

        app.buttons["com.example.premiumbricks.yearly"].tap()
        XCTAssertEqual(primaryButton.label, "Продовжити")
    }

    @MainActor
    func testSuccessfulPurchaseClosesThePaywall() {
        let app = launchApp()

        app.buttons["paywall.primaryButton"].tap()

        let alert = app.alerts["Welcome to Premium Bricks!"]
        XCTAssertTrue(alert.waitForExistence(timeout: timeout))
        alert.buttons["OK"].tap()

        XCTAssertTrue(app.buttons["home.showPaywallButton"].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testPurchaseShowsLoadingAndDisablesTheControls() {
        let app = launchApp()

        let primaryButton = app.buttons["paywall.primaryButton"]
        XCTAssertTrue(primaryButton.waitForExistence(timeout: timeout))
        primaryButton.tap()

        // The simulated purchase takes 1.5 seconds, so these run while it's loading.
        XCTAssertEqual(primaryButton.label, "Purchasing")
        XCTAssertFalse(primaryButton.isEnabled)
        XCTAssertFalse(app.buttons["paywall.restoreButton"].isEnabled)
        XCTAssertFalse(app.buttons["paywall.closeButton"].isEnabled)
        XCTAssertFalse(app.buttons["com.example.premiumbricks.yearly"].isEnabled)
    }

    @MainActor
    func testRestoreAfterAPurchaseSucceeds() {
        let app = launchApp()

        app.buttons["paywall.primaryButton"].tap()
        let purchaseAlert = app.alerts["Welcome to Premium Bricks!"]
        XCTAssertTrue(purchaseAlert.waitForExistence(timeout: timeout))
        purchaseAlert.buttons["OK"].tap()

        let showPaywallButton = app.buttons["home.showPaywallButton"]
        XCTAssertTrue(showPaywallButton.waitForExistence(timeout: timeout))
        showPaywallButton.tap()

        app.buttons["paywall.restoreButton"].tap()

        XCTAssertTrue(app.alerts["Purchases Restored"].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testFailedPurchaseShowsAnError() {
        let app = launchApp(extraArguments: ["-MockPurchaseFails", "YES"])

        app.buttons["paywall.primaryButton"].tap()

        XCTAssertTrue(app.alerts["Purchase Failed"].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testRestoreWithoutAPurchaseShowsAnError() {
        let app = launchApp()

        app.buttons["paywall.restoreButton"].tap()

        XCTAssertTrue(app.alerts["Restore Failed"].waitForExistence(timeout: timeout))
    }

    // MARK: - Accessibility audit

    @MainActor
    func testPaywallPassesTheAccessibilityAudit() throws {
        let app = launchApp()
        XCTAssertTrue(app.buttons["paywall.primaryButton"].waitForExistence(timeout: timeout))

        try app.performAccessibilityAudit(for: .all, Self.ignoringKnownFalsePositives)
    }

    @MainActor
    func testUkrainianPaywallPassesTheAccessibilityAudit() throws {
        let app = launchApp(language: "uk", locale: "uk_UA")
        XCTAssertTrue(app.buttons["paywall.primaryButton"].waitForExistence(timeout: timeout))

        try app.performAccessibilityAudit(for: .all, Self.ignoringKnownFalsePositives)
    }

    /// Returns true for audit issues checked by hand at the largest accessibility text size and found
    /// not to happen. Everything else fails the test.
    ///
    /// - The badge is reported as not scaling, yet it grows with the text and moves under the plan name.
    /// - Single lines that fill the width at the default size are reported as possibly clipped, yet
    ///   they wrap onto more lines as the text grows.
    @MainActor
    private static func ignoringKnownFalsePositives(_ issue: XCUIAccessibilityAuditIssue) -> Bool {
        guard let identifier = issue.element?.identifier else { return false }

        switch issue.auditType {
        case .dynamicType:
            return identifier == "plan.bestValueBadge"
        case .textClipped:
            return ["plan.bestValueBadge", "plan.detail", "feature.subtitle"].contains(identifier)
        default:
            return false
        }
    }

    // MARK: - Helpers

    /// Launches with an explicit language, so the tests don't depend on the simulator's settings.
    @MainActor
    private func launchApp(
        language: String = "en",
        locale: String = "en_US",
        extraArguments: [String] = []
    ) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", locale] + extraArguments
        app.launch()
        return app
    }
}
