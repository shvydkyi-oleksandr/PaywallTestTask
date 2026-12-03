# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Take-home test task for a Junior/Middle iOS role: a single subscription **paywall screen** for a fictional product, "Premium Bricks" (a monthly LEGO crate). The target effort is about 1–2 hours, so keep the scope tight: no extra screens or features beyond the paywall. It is submitted as a public GitHub repository.

Requirements from the task:

- SwiftUI, iOS 16+, Xcode 26+. One screen, and it is the first thing the user sees at launch.
- Purchase, Restore Purchases, Terms of Use and Privacy Policy are **simulated**. Do not add StoreKit or RevenueCat; stubs (a state change, an alert, a `print`) are enough.
- Loading, disabled, error and success states, every one of them reachable from a running build.
- Use any architecture, preferably a widely known one.
- No third-party dependencies. If one is ever added, use SPM only and justify it in the README.
- `README.md` in the repository root with:
  - the architecture and why it was chosen
  - what was clear and unclear in the task and mockup, with the assumptions made
  - (optional, encouraged) how AI was used: what was delegated, what was checked by hand, where AI got it wrong

Before submitting, confirm the app builds and runs on a simulator, the paywall is the launch screen, and every state can be reached.

## Design (from the Figma mockup)

The mockup has two frames that differ only in which plan is selected.

- Hero image of LEGO models with a close (✕) button at the top right. Title "Premium Bricks"; subtitle "A curated crate of LEGO pieces, delivered to your door every month."
- Four feature rows, each with an icon, a title and a subtitle:
  - 500+ curated pieces: Hand-picked for each build set
  - Free shipping, monthly: New crate at your door every month
  - Exclusive build guides: Step-by-step in the companion app
  - Cancel anytime: No questions, no fees
- Two plan cards with radio-style selection; the selected card has a blue border and a filled check:
  - **Yearly**: $129.99, green "BEST VALUE" badge, "$10.83 / month | Save 30%"
  - **Monthly**: $14.99, "7-day free trial, then billed monthly"
- Main button: **"Start Free Trial"** when Monthly (the plan with a trial) is selected, **"Continue"** when Yearly is selected.
- Small print: "Auto-renews at the price above until canceled in Settings. Cancel at least 24h before renewal."
- Footer links: Restore Purchases · Terms of Use · Privacy Policy.

The mockup does not specify what the close button does, which plan is selected by default, how error and success are shown, or the layout at large Dynamic Type sizes. The decisions made are listed in the README.

The app calculates the yearly saving from the displayed prices. $129.99 against 12 × $14.99 gives 27.7%, which the shared `.savings` format style rounds down to 27%.

## Architecture

MVVM with protocol-based services. The README's Architecture section is written for reviewers; this is the working summary.

- `RootView` (in `App/`) starts on `PaywallView`. Closing the paywall or subscribing switches to `HomePlaceholderView`, which can reopen it. `RootView` keeps one `MockPurchaseService` for the session, so a restore after a purchase succeeds.
- `PaywallViewModel` is an `ObservableObject` (`@Observable` needs iOS 17). It owns the selected plan and `PurchaseState` (`idle`, `loading`, `success`, `failure`, each with a `PurchaseOperation` of purchase or restore), and derives `callToAction`, `detail(for:)` (a `PlanDetail` case that the view formats), `savings(for:)` and the `alert`. Ignore all input while `isBusy`. Dismissing the alert drives the flow through the `isShowingAlert` setter: after success the paywall closes; after failure it returns to idle.
- `PurchaseService` and `AnalyticsService` are protocols. `MockPurchaseService` waits 1.5 seconds; purchases fail when launched with `-MockPurchaseFails YES`, and restore fails until something has been bought. `PurchaseError.cancelled` returns to idle without an alert.
- `PaywallConfiguration.premiumBricks` holds the copy, features, plans, and default plan. Terms and Privacy show localized demo alerts and emit `legal_document_tapped`.
- `PaywallView` pins `PaywallFooterView` with `safeAreaInset` at every standard text size, so the purchase button is always on screen; at accessibility sizes the footer scrolls after the plans. The footer uses `fixedSize(vertical:)` to preserve the intended `ViewThatFits` link layout, and its links' tap areas overlap the home indicator's inset by up to 14 points (`bottomOverlap`, none on an iPhone SE).
- `PaywallContentLayout` stacks the scrolling content and fills the visible height, putting spare height above the plans. When the content doesn't fit (iPhone SE, larger text), it offers the header less height, which shrinks the hero artwork down to 100 points before anything scrolls under the footer.
- `PlanCard` lays out its name row, detail and price with `PlanCardLayout`, a custom `Layout` that picks the first arrangement that fits: the mockup's (price centered on the right, detail on one line), price beside the plan name with a full-width detail (used for Ukrainian), or fully stacked (accessibility sizes).
- `PaywallHeaderView` crops the hero to its top 222 of 270 points (`scaledToFill` in a shorter frame, clipped) and draws the rest of the fade behind the title. Text must not overlap the image's frame: the accessibility audit measures text contrast against the artwork and fails it.
- Check layout changes on a 390×844 simulator (iPhone 17e) in both languages: at the default text size everything fits without scrolling. Launch in Ukrainian with `xcrun simctl launch <device> com.oleksandrshvydkyi.PaywallTestTask.PaywallTestTask -AppleLanguages '(uk)' -AppleLocale uk_UA`. Also check an iPhone SE (375×667), where the artwork shrinks so the button and both prices stay on screen, and the largest accessibility size (`xcrun simctl ui <device> content_size accessibility-extra-extra-extra-large`, then reset to `large`).
- The app is locked to light mode because the hero PNG has a white background baked in: the app target sets `INFOPLIST_KEY_UIUserInterfaceStyle = Light`, which also keeps the launch screen light. iPhone supports portrait only. Previews set `.preferredColorScheme(.light)` themselves, and use `.environment(\.locale, Locale(identifier: "uk_UA"))` for Ukrainian, which switches catalog strings too.
- UI tests find elements by accessibility identifier: `paywall.primaryButton`, `paywall.restoreButton`, `paywall.closeButton`, `home.showPaywallButton`, and each plan's product ID. They launch with an explicit `-AppleLanguages`, so they don't depend on the simulator's language.

## Accessibility

- Two UI tests run `performAccessibilityAudit()` on the paywall, in English and Ukrainian. They ignore three issues that were checked by hand at the largest text size and don't happen: `.dynamicType` on `plan.bestValueBadge`, and `.textClipped` on `plan.bestValueBadge`, `plan.detail` and `feature.subtitle`. Keep those identifiers. Don't widen the filter; fix new issues instead.
- Use `Theme.secondaryText`, `Theme.linkText` and `Theme.badgeBackground` instead of `.secondary`, `.tint` text or `.green`: the system colors fail the 4.5:1 contrast ratio for small text on this background.
- When a component changes arrangement with text size, keep the same views: use a `Layout` or `AnyLayout` rather than `ViewThatFits`, which swaps views and makes the audit report them as not scaling. The footer's link row is the one `ViewThatFits`, and it passes.

## Localization

- All user-facing text lives in `PaywallTestTask/Localizable.xcstrings` (English source, Ukrainian translation). Use generated symbols for view strings. `PurchaseError.errorDescription` uses catalog keys directly because Swift 6.2 isolates the generated symbols in this target. Analytics names and log messages stay in code.
- To add a string, add a key with `"extractionState" : "manual"`, a translator comment, and both `en` and `uk` values, then use the symbol Xcode generates at build time: `paywall.title` becomes `.paywallTitle`, and a key with format specifiers becomes a function with unlabeled arguments, such as `.planDetailFreeTrialMonthly(days)`. Use positional specifiers (`%1$@`, `%2$@`) when a string has more than one argument. Ukrainian strings with counts need plural variations (`one`, `few`, `many`, `other`).
- Format prices and percentages in Swift with the view's `@Environment(\.locale)` and pass them in as `%@` arguments; see `PlanDetailText`.
- Keep Ukrainian copy short where space is tight: the footer links must share one line, and the screen must fit 390×844.
- The project's `knownRegions` includes `uk`. Unit tests use localized strings for alert assertions. UI tests launch an explicit language and assert the displayed copy.

## Build settings that affect code

- The app targets iOS 16.0; both test targets target iOS 17.0, because Xcode 27's XCTest and Swift Testing libraries need it. All targets use Swift 6 language mode. Put iOS 17+ APIs behind `#available` checks, for example `@Observable`, `Button(_:systemImage:action:)`, the `.circle`/`.rect` shape shortcuts, the zero-parameter `onChange(of:) { }` closure, `sensoryFeedback()` and `ContentUnavailableView`. `scrollBounceBehavior()` needs iOS 16.4. Load asset images by name (`Image("PaywallHero")`): the generated `ImageResource` symbols need iOS 17.
- The app target sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` with approachable concurrency, so app code is main-actor isolated by default. Value types used from tests are marked `nonisolated`. The test targets have no default isolation, so tests and stubs that touch app types are `@MainActor`.
- The `PaywallTestTask`, `PaywallTestTaskTests` and `PaywallTestTaskUITests` folders are synchronized with their targets, so new files placed there are included automatically without editing the project file.
- Unit tests use Swift Testing (`import Testing`), with stubs in `PaywallTestTaskTests/Fixtures`; UI tests use XCTest.

## Xcode 26 compatibility

The task requires Xcode 26+, but the project was created in Xcode 27. To keep it openable in Xcode 26:

- `PaywallTestTask.xcodeproj/project.pbxproj` is in the classic format (Project Format "Xcode 16.0", converted with `xcodebuild -convert-project "Xcode 16.0"`) with `objectVersion = 77` set by hand. Do not convert it back to Xcode 27's `project.xcproj` format.
- Xcode 27 rewrites `objectVersion` to `110` whenever it saves the project file. That happens when a build setting, target or package changes, but has also happened while the project was simply open in Xcode as files changed on disk. Before committing, always check with `grep objectVersion PaywallTestTask.xcodeproj/project.pbxproj` and set `objectVersion = 77;` again if needed, or Xcode 26 will refuse to open the project.
- `.github/workflows/xcode-26.yml` runs on every push: it fails if `objectVersion` isn't 77, then builds the app and runs the unit and UI tests with Xcode 26.0.1 on an iPhone simulator.
- Code must compile with Xcode 26's toolchain (iOS 26 SDK, Swift 6.2). Do not use iOS 27 SDK APIs, Xcode 27-only APIs such as `@ContentBuilder` or `alert(_:item:)`, or newer Swift language features, even behind `#available`: an availability check cannot make an older SDK recognize a declaration it does not have.

## Commands

There is one scheme, `PaywallTestTask`. No linter or formatter is configured. Use a simulator with a unique name: several simulators on this machine are named "iPhone 18 Pro", which makes that destination ambiguous.

```bash
# Build
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' build

# All tests (unit and UI)
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' test

# Unit tests only
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' test -only-testing:PaywallTestTaskTests

# One Swift Testing test: Target/Suite/function(), with the parentheses
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' test -only-testing:'PaywallTestTaskTests/PaywallViewModelTests/opensWithTheConfiguredDefaultPlan()'
```
