import SwiftUI

/// The round close button over the hero artwork.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(.paywallClose, systemImage: "xmark")
                .labelStyle(.iconOnly)
                .font(.footnote.bold())
                // The circle has a fixed size, so the glyph stops growing before it would spill out.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(.black.opacity(0.25), in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // With the glyph capped, a long press at accessibility sizes shows it enlarged instead.
        .accessibilityShowsLargeContentViewer()
        .accessibilityIdentifier("paywall.closeButton")
    }
}

#Preview {
    CloseButton(action: {})
}
