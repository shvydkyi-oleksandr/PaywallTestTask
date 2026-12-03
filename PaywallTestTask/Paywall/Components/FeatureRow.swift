import SwiftUI

struct FeatureRow: View {
    let feature: PaywallFeature

    @ScaledMetric(relativeTo: .subheadline) private var iconSize = 32.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At accessibility sizes the icon moves above the text, so long words get the full width.
        layout {
            Image(decorative: feature.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .foregroundStyle(.tint)
                .background(.tint.opacity(0.1), in: RoundedRectangle(cornerRadius: iconSize / 4))

            VStack(alignment: .leading, spacing: 2) {
                Text(feature.title)
                    .font(.subheadline.weight(.semibold))

                Text(feature.subtitle)
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
                    .accessibilityIdentifier("feature.subtitle")
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var layout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
        } else {
            AnyLayout(HStackLayout(spacing: 12))
        }
    }
}

#Preview {
    FeatureRow(feature: PaywallConfiguration.premiumBricks.features[0])
}
