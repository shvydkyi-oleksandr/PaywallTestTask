import SwiftUI

/// Shared design values, measured from the Figma mockup.
enum Theme {
    /// The light grouped background (#F2F2F7). The hero artwork fades into this color.
    static let background = Color(red: 242 / 255, green: 242 / 255, blue: 247 / 255)
    static let cardBackground = Color.white

    /// Secondary text. iOS's own secondary gray is a touch too light for small text on `background`
    /// (about 3.1:1); this is its high-contrast variant (#6C6C70), which passes the 4.5:1 that the
    /// accessibility audit requires on both the gray background and the white cards.
    static let secondaryText = Color(red: 108 / 255, green: 108 / 255, blue: 112 / 255)

    /// Small link text. The system blue (#007AFF) gives about 3.6:1 on `background`, too low for 12-point
    /// text; this darker blue gives about 4.8:1.
    static let linkText = Color(red: 0 / 255, green: 102 / 255, blue: 214 / 255)

    /// The "Best Value" badge. White text on the mockup's bright green fails contrast (about 2.2:1);
    /// this darker green gives about 5:1.
    static let badgeBackground = Color(red: 28 / 255, green: 125 / 255, blue: 54 / 255)

    static let horizontalPadding = 16.0
    static let cardCornerRadius = 12.0
    static let buttonCornerRadius = 14.0
    static let primaryButtonHeight = 50.0

    /// Keeps content readable on wide layouts, such as landscape.
    static let contentMaxWidth = 500.0
}
