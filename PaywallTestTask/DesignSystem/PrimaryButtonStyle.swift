import SwiftUI

/// The full-width filled button from the mockup.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: Theme.primaryButtonHeight)
            .background(.tint, in: RoundedRectangle(cornerRadius: Theme.buttonCornerRadius))
            .opacity(opacity(isPressed: configuration.isPressed))
    }

    private func opacity(isPressed: Bool) -> Double {
        if isPressed {
            0.8
        } else if isEnabled {
            1
        } else {
            0.6
        }
    }
}
