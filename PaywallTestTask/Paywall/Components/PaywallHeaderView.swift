import SwiftUI

/// The hero artwork, then the title and subtitle on its faded lower edge.
///
/// Offered less height than it needs, the artwork shrinks and the text keeps its size; see `PaywallContentLayout`.
struct PaywallHeaderView: View {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource

    /// The artwork is 390 × 270 points, but its bottom 48 points are only a fade into the background,
    /// which is where the mockup places the title. Showing just the top 222 points, and drawing the rest
    /// of the fade behind the text, keeps the text off the image: the accessibility audit otherwise
    /// measures the text's contrast against the artwork and fails it.
    private static let visibleArtworkAspectRatio = 390.0 / 222.0
    /// The artwork's color where it's cropped, which the fade continues from.
    private static let fadeStart = Color(red: 252 / 255, green: 252 / 255, blue: 253 / 255)
    private static let fadeHeight = 33.0

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .aspectRatio(Self.visibleArtworkAspectRatio, contentMode: .fit)
                .overlay(alignment: .top) {
                    // Fill, not fit: the frame is shorter than the artwork, so fitting would shrink it.
                    // Filling keeps the full width and the clip removes the faded bottom.
                    Image(decorative: "PaywallHero")
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .frame(maxWidth: .infinity)
                .background {
                    // Extends the artwork's white background across the screen when the artwork is
                    // narrower, as when it shrinks on short screens.
                    LinearGradient(
                        stops: [
                            .init(color: .white, location: 0.94),
                            .init(color: Self.fadeStart, location: 1),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }

            VStack(spacing: 2) {
                Text(title)
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                LinearGradient(colors: [Self.fadeStart, Theme.background], startPoint: .top, endPoint: .bottom)
                    .frame(height: Self.fadeHeight)
            }
        }
    }
}

#Preview {
    PaywallHeaderView(title: .paywallTitle, subtitle: .paywallSubtitle)
        .background(Theme.background)
}
