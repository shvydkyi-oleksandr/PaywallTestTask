# Premium Bricks Paywall

A subscription paywall for a fictional monthly LEGO crate, built from the Figma mockup for the Mobile Engineer test task.

<p>
  <img src="docs/paywall-monthly.png" width="260" alt="Paywall with the Monthly plan selected">
  <img src="docs/paywall-yearly.png" width="260" alt="Paywall with the Yearly plan selected">
  <img src="docs/paywall-ukrainian.png" width="260" alt="Paywall in Ukrainian">
</p>

## Running it

- Open `PaywallTestTask.xcodeproj` in Xcode 26 or later and run the `PaywallTestTask` scheme on an iPhone simulator. Developed with Xcode 27.2.
- **Built and tested with Xcode 26.0.1** in [GitHub Actions](https://github.com/shvydkyi-oleksandr/PaywallTestTask/actions/workflows/xcode-26.yml): every push builds the app and runs the unit and UI tests on an iPhone simulator.
- The app supports iOS 16 and later. It has no third-party dependencies.
- **Verified on iPhone 8 Plus running iOS 16.7.16**. The app launched and displayed the Ukrainian paywall.
- The paywall is the first screen at launch.

Purchases are simulated: nothing talks to the App Store, and each purchase or restore takes 1.5 seconds.

### Reaching each state

| State | How to see it |
| --- | --- |
| Loading and disabled | Tap the main button or Restore Purchases. A spinner replaces the label and every control is disabled until it finishes. |
| Success | Tap Start Free Trial or Continue. An alert confirms it, and dismissing it closes the paywall to a placeholder screen. |
| Error | Tap Restore Purchases on a fresh launch: there is nothing to restore yet. To make purchases fail too, add `-MockPurchaseFails YES` under Edit Scheme → Run → Arguments. |
| Restore success | Buy a plan, tap Show Paywall Again on the placeholder screen, then tap Restore Purchases. |

Monthly shows "Start Free Trial". Yearly shows "Continue". Terms of Use and Privacy Policy each show a simulated in-app alert. Analytics events appear in the Xcode console.

To see the Ukrainian version, set Edit Scheme → Run → Options → App Language to Ukrainian, or switch the simulator's language.

## Architecture

MVVM with protocol-based services. It's widely known, fits a one-screen task without extra layers, and keeps the logic in a view model that can be unit tested.

```
PaywallTestTask/
├── App/            Entry point, root view, placeholder for the rest of the app
├── Paywall/        PaywallView, PaywallViewModel, purchase state types
│   └── Components/ Header, feature row, plan card, footer, close button
├── Models/         SubscriptionPlan, PaywallFeature, PaywallConfiguration (+ the mockup's data)
├── Services/       PurchaseService + MockPurchaseService, AnalyticsService + ConsoleAnalyticsService
├── DesignSystem/   Shared measurements, colors and button styles
└── Localizable.xcstrings   All user-facing text, in English and Ukrainian
```

- **`PaywallViewModel`** owns the selected plan and a `PurchaseState` (`idle`, `loading`, `success`, `failure`). It derives the button title and plan details, including the yearly plan's monthly equivalent and savings. Views display that state and forward taps. It uses `ObservableObject` for iOS 16 support.
- **`PurchaseService`** is the seam for the store. The app uses a mock; a RevenueCat or StoreKit implementation could replace it without touching the view model. A cancelled store sheet is handled as "no alert", the way StoreKit reports it.
- **`AnalyticsService`** receives paywall impressions, plan selections, purchase and restore outcomes, legal taps, and close events. The view model sends them with Firebase/Mixpanel-style names and parameters.
- **`PaywallConfiguration`** holds the copy, features, plans and default plan as data rather than in the views, so it could come from remote config for paywall A/B tests.

### Localization

- **One String Catalog.** `Localizable.xcstrings` contains both languages and translator comments. The views use generated symbols such as `Text(.paywallTitle)`. The nonisolated `LocalizedError` implementation looks up its three keys directly for Xcode 26 compatibility.
- **Ukrainian translation.** It uses Ukrainian plural forms for the trial length ("1 день", "3 дні", "7 днів").
- **Prices and percentages** are formatted with the screen's locale and passed into the translated sentence, so each language controls the word order.
- **Layout adapts to longer text.** Each plan card first tries the mockup's layout. If the detail line doesn't fit beside the price, as happens with Ukrainian prices ("129,99 USD"), the price moves up beside the plan name. At accessibility text sizes everything stacks. English keeps the mockup's layout, and Ukrainian still fits on a 390×844 screen.

### Accessibility

- **Audited in both languages.** A UI test runs Apple's accessibility audit (`performAccessibilityAudit()`) on the paywall in English and in Ukrainian. It checks contrast, Dynamic Type support, clipped text, labels and tap-target sizes.
- **Slightly darker colors than the mockup**, so small text passes the 4.5:1 contrast ratio: secondary text uses iOS's high-contrast grey, and the footer links and the "Best Value" badge use darker shades of the mockup's blue and green.
- **Dynamic Type.** The plan card uses a custom `Layout` to rearrange the same views as text grows. At accessibility sizes the benefit icons and the badge move above or below their text. The close glyph keeps a size that fits its circle and supports the large content viewer.
- **Audit filters.** The tests filter the badge's Dynamic Type report and clipping reports for the badge, plan detail, and feature subtitle. These elements were spot-checked at the largest text size.
- **VoiceOver.** The title is a heading, the plan cards announce which one is selected, and the purchase and restore buttons announce when they're busy.
- **Previews** show the paywall and the plan cards in English, in Ukrainian and at the largest text size, and the paywall at iPhone SE size.

## Tests

- 22 unit tests (Swift Testing) cover plan selection, button titles, calculated savings, purchase and restore outcomes, duplicate taps during a purchase, dismissing legal and purchase alerts, and the simulated store's rules.
- 9 UI tests (XCTest) that run the app: the paywall is the launch screen, the button follows the selected plan, the loading state disables every control, purchase and restore succeed, both error states are reachable, the app runs in Ukrainian, and the accessibility audit passes in both languages. Each test sets the app's language, so the results don't depend on the simulator's settings.

Both test targets require iOS 17 or later. Use an installed iPhone simulator from the destinations list.

Both suites passed with Xcode 27.2 (27B52) on an iPhone 18 Pro Max simulator running iOS 27.2 (24B8117). GitHub Actions runs them again with Xcode 26.0.1 on every push.

```bash
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask -showdestinations
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask \
  -destination 'platform=iOS Simulator,name=iPhone 17e' -parallel-testing-enabled NO test
```

## What was clear, and the assumptions I made

The task itself was clear: one screen, simulated store actions, the states, and the README. The mockup left some decisions open:

- **Yearly savings.** The mockup says "Save 30%". At $129.99 per year versus 12 × $14.99 ($179.88), the saving is 27.7%. The app calculates it from the displayed prices and rounds it down to "Save 27%".
- **Default plan:** Monthly, as in the first mockup frame ("Paywall 1").
- **Close button and the screen behind the paywall:** the paywall is the app's first screen, so closing it, or subscribing, shows a small placeholder standing in for the rest of the app, with a button to open the paywall again.
- **After a successful purchase:** an alert confirms it, then the paywall closes.
- **Light mode only:** the hero artwork has a white background baked in, so the app, launch screen included, stays light.
- **Portrait only on iPhone,** as most paywalls are: in landscape the hero would fill the screen.
- **Hero image and icons.** The assets come from Figma. The catalog contains 2× and 3× hero PNGs and template SVG icons, with SwiftUI drawing the tinted backgrounds.
- **Prices** are formatted for the app's locale, for example "14,99 USD" in Ukrainian. In production they would come from the store as display prices.
- **Short Ukrainian footer links:** "Умови" and "Конфіденційність" instead of the full "Умови використання" and "Політика конфіденційності", so the three links still fit on one line. The catalog comments tell translators to keep these short.
- **Small screens and larger text.** The purchase button stays pinned at every standard text size. When the content doesn't fit, as on an iPhone SE or with larger text, the hero artwork shrinks first to keep the plans in view (on an iPhone SE both prices stay visible); whatever still doesn't fit scrolls under the button. At accessibility text sizes a pinned footer would cover most of the screen, so it scrolls after the plans instead.
- **Xcode 26 support.** The project uses the classic project format. Swift 6.2 isolates some generated string symbols to the main actor, so the preset and legal titles resolve on that actor.

## How I used AI

I used Claude Code during development and Codex for the final review, fixes, and verification.

- **Delegated:** reading the task, measuring the layout from Figma (the file was view-only, so this was done from screenshots), the project setup, the code, the tests, the Ukrainian translation, and checking every state on the simulator against the mockup.
- **Checked myself.** I reviewed the architecture, code, and tests, compared simulator screens with the mockup, checked the Ukrainian wording, and opened the Ukrainian paywall on an iPhone 8 Plus running iOS 16.7.16.
- **Where it got things wrong, caught and fixed before submitting:**
  - Converting the project for Xcode 26 left Xcode 27's version number in the file (`objectVersion = 110`), which Xcode 26 would reject. Xcode 27 also restores that number whenever it saves the project.
  - The first layout was about 25pt taller than the mockup, so the Monthly card ended up under the footer. Comparing simulator screenshots with the mockup at the same 390×844 size showed where the extra space was.
  - Making the footer scroll at accessibility sizes broke the standard layout: the renewal text was cut off and the links stacked vertically. It only showed up in a screenshot, not in any test.
  - The first Ukrainian version didn't fit the screen: wider prices pushed both plan details onto two lines. Shortening the translation wasn't enough, so the plan card now adapts its layout to the text.
  - The accessibility audit found 18 issues on the first run: low contrast, plus every text in the plan cards reported as not scaling because the first adaptive layout swapped views as text grew. Fixing those took a custom layout, darker colors, and keeping the subtitle off the hero image, whose colors the audit was measuring the text against.
  - Cropping the hero to keep it away from the subtitle first shrank the artwork instead of cropping it. A screenshot caught it; the audit didn't.
  - A later change let the footer scroll on short screens so the prices would show first. On an iPhone SE, and at larger text sizes on a 390×844 iPhone, that pushed the purchase button off the screen. A review on the SE simulator caught it: the button is pinned again, and the hero shrinks to make room.
  - The Figma connector couldn't read a view-only file, so I exported the hero image and icons by hand.
  - The Xcode 26 CI build found actor-isolation errors around generated localization symbols that the Xcode 27 build accepted. Codex adjusted the main-actor lookups and kept the `LocalizedError` descriptions nonisolated.
