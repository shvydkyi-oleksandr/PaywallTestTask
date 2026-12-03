# Premium Bricks Paywall

A subscription paywall for a fictional monthly LEGO crate, built from the Figma mockup for the Mobile Engineer test task.

<p>
  <img src="docs/paywall-monthly.png" width="260" alt="Paywall with the Monthly plan selected">
  <img src="docs/paywall-yearly.png" width="260" alt="Paywall with the Yearly plan selected">
  <img src="docs/paywall-ukrainian.png" width="260" alt="Paywall in Ukrainian">
</p>

## Running it

- Open `PaywallTestTask.xcodeproj` in Xcode 26 or later and run the `PaywallTestTask` scheme on an iPhone simulator. Developed with Xcode 27.2.
- The app supports iOS 16 and later. It has no third-party dependencies.
- The paywall is the first screen at launch.

Purchases are simulated: nothing talks to the App Store, and each purchase or restore takes 1.5 seconds.

### Reaching each state

| State | How to see it |
| --- | --- |
| Loading and disabled | Tap the main button or Restore Purchases. A spinner replaces the label and every control is disabled until it finishes. |
| Success | Tap Start Free Trial or Continue. An alert confirms it, and dismissing it closes the paywall to a placeholder screen. |
| Error | Tap Restore Purchases on a fresh launch: there is nothing to restore yet. To make purchases fail too, add `-MockPurchaseFails YES` under Edit Scheme → Run → Arguments. |
| Restore success | Buy a plan, tap Show Paywall Again on the placeholder screen, then tap Restore Purchases. |

Plan selection changes the main button: Monthly has a free trial ("Start Free Trial"), Yearly doesn't ("Continue"). Analytics events print to the Xcode console.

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

- **`PaywallViewModel`** owns the selected plan and a `PurchaseState` (`idle`, `loading`, `success`, `failure`). It works out what the views show: the button title, each plan's secondary line, and the yearly plan's monthly price and savings (the plan's advertised figure, or one calculated from the prices). Views only display that state and forward taps. It's an `ObservableObject`, because `@Observable` needs iOS 17.
- **`PurchaseService`** is the seam for the store. The app uses a mock; a RevenueCat or StoreKit implementation could replace it without touching the view model. A cancelled store sheet is handled as "no alert", the way StoreKit reports it.
- **`AnalyticsService`** receives events (paywall shown, plan selected, purchase started, completed, cancelled or failed, restore, legal link, close) with Firebase/Mixpanel-style names and parameters. The view model sends them; views never do.
- **`PaywallConfiguration`** holds the copy, features, plans and default plan as data rather than in the views, so it could come from remote config for paywall A/B tests.

### Localization

- **One String Catalog.** All user-facing text is in `Localizable.xcstrings`, with a comment for translators on every string. Xcode generates a symbol for each key, so the code reads `Text(.paywallTitle)` and a missing or misspelled key fails to compile instead of showing up on screen.
- **Ukrainian translation.** It uses Ukrainian plural forms for the trial length ("1 день", "3 дні", "7 днів").
- **Prices and percentages** are formatted with the screen's locale and passed into the translated sentence, so each language controls the word order.
- **Layout adapts to longer text.** Each plan card first tries the mockup's layout. If the detail line doesn't fit beside the price, as happens with Ukrainian prices ("129,99 USD"), the price moves up beside the plan name. At accessibility text sizes everything stacks. English keeps the mockup's layout, and Ukrainian still fits on a 390×844 screen.

### Accessibility

- **Audited in both languages.** A UI test runs Apple's accessibility audit (`performAccessibilityAudit()`) on the paywall in English and in Ukrainian. It checks contrast, Dynamic Type support, clipped text, labels and tap-target sizes.
- **Slightly darker colors than the mockup**, so small text passes the 4.5:1 contrast ratio: secondary text uses iOS's high-contrast grey, and the footer links and the "Best Value" badge use darker shades of the mockup's blue and green.
- **Every text size works.** The plan card uses a custom `Layout` to choose its arrangement, so the same views move rather than being swapped out as text grows. At accessibility sizes the benefit icons and the badge move above or below their text. The close button's ✕ stops growing at a size that still fits its circle, and a long press shows it enlarged.
- **Three audit reports are ignored, each checked by hand at the largest text size:** the badge is reported as not scaling (it does), and two lines that fill the width are reported as possibly clipped (they wrap). Any other issue fails the test.
- **Previews** show the paywall and the plan cards in English, in Ukrainian and at the largest text size, and the paywall at iPhone SE size.

## Tests

- 18 unit tests (Swift Testing): for the view model, default selection, button titles, prices, advertised and calculated savings, purchase success, failure and cancellation, restore, ignoring taps during a purchase, and alert dismissal; and the savings percentage format.
- 7 UI tests (XCTest) that run the app: the paywall is the launch screen, the button follows the selected plan, the success and both error states are reachable, the app runs in Ukrainian, and the accessibility audit passes in both languages. Each test sets the app's language, so the results don't depend on the simulator's settings.

```bash
xcodebuild -project PaywallTestTask.xcodeproj -scheme PaywallTestTask -destination 'platform=iOS Simulator,name=iPhone 17e' test
```

## What was clear, and the assumptions I made

The task itself was clear: one screen, simulated store actions, the states, and the README. The mockup left some decisions open:

- **"Save 30%" doesn't match the prices.** $129.99 a year against 12 × $14.99 = $179.88 saves 27.7%. The app shows the mockup's 30%, set as an advertised figure on the yearly plan, as a marketing team or remote config would set it. Without that figure the app calculates the saving and rounds it down (27%). Worth checking with the team before release: a paywall that states more than the real saving is a problem for App Review and for customers, so either the figure or a price may need to change.
- **Default plan:** Monthly, as in the first mockup frame ("Paywall 1").
- **Close button and the screen behind the paywall:** the paywall is the app's first screen, so closing it, or subscribing, shows a small placeholder standing in for the rest of the app, with a button to open the paywall again.
- **After a successful purchase:** an alert confirms it, then the paywall closes.
- **Light mode only:** the hero artwork has a white background baked in, so the screen doesn't switch to dark mode.
- **Hero image and icons:** exported from Figma. The hero is a single 3x PNG, which iOS scales down on 2x screens. The icons are template SVGs placed inside their 32-point square exactly as in Figma; SwiftUI draws the tinted square behind them, so they follow the app's tint color.
- **Terms of Use and Privacy Policy** open placeholder `example.com` pages in Safari.
- **Prices** are formatted for the app's locale, for example "14,99 USD" in Ukrainian. In production they would come from the store as display prices.
- **Short Ukrainian footer links:** "Умови" and "Конфіденційність" instead of the full "Умови використання" and "Політика конфіденційності", so the three links still fit on one line. The catalog comments tell translators to keep these short.
- **Small and large screens:** at standard text sizes the button area stays pinned at the bottom and the rest scrolls if needed. At accessibility text sizes the pinned area would cover most of the screen, so it scrolls with the content instead. On wide layouts, such as landscape, the content width is capped.
- **Xcode 26 support:** the project was created in Xcode 27, whose new project file format Xcode 26 can't open, so it was converted to the classic format. The test targets are set to iOS 17, because Xcode 27's XCTest and Swift Testing libraries require it. The app itself targets iOS 16.

## How I used AI

I used Claude Code throughout.

- **Delegated:** reading the task, measuring the layout from Figma (the file was view-only, so this was done from screenshots), the project setup, the code, the tests, the Ukrainian translation, and checking every state on the simulator against the mockup.
- **Checked myself:** everything. I reviewed the architecture, the code and the tests; ran the app on the simulator in English and Ukrainian and went through every state; compared the screen with the mockup; checked the Ukrainian wording; and made the product decisions, such as keeping the mockup's "Save 30%".
- **Where it got things wrong, caught and fixed before submitting:**
  - Converting the project for Xcode 26 left Xcode 27's version number in the file (`objectVersion = 110`), which Xcode 26 would reject. Xcode 27 also restores that number whenever it saves the project.
  - The first layout was about 25pt taller than the mockup, so the Monthly card ended up under the footer. Comparing simulator screenshots with the mockup at the same 390×844 size showed where the extra space was.
  - Making the footer scroll at accessibility sizes broke the standard layout: the renewal text was cut off and the links stacked vertically. It only showed up in a screenshot, not in any test.
  - The first Ukrainian version didn't fit the screen: wider prices pushed both plan details onto two lines. Shortening the translation wasn't enough, so the plan card now adapts its layout to the text.
  - The accessibility audit found 18 issues on the first run: low contrast, plus every text in the plan cards reported as not scaling because the first adaptive layout swapped views as text grew. Fixing those took a custom layout, darker colors, and keeping the subtitle off the hero image, whose colors the audit was measuring the text against.
  - Cropping the hero to keep it away from the subtitle first shrank the artwork instead of cropping it. A screenshot caught it; the audit didn't.
  - The Figma connector couldn't read a view-only file, so I exported the hero image and icons by hand.
