import SwiftUI

/// Small tinted text links with a full 44-point tap target.
struct FooterLinkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Theme.linkText)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed || !isEnabled ? 0.5 : 1)
    }
}
