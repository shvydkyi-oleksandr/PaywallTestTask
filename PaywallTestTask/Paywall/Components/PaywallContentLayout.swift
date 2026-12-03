import SwiftUI

/// Stacks the paywall's scrolling content (the header, the benefits, the plans and, at accessibility text
/// sizes, the footer) and fills at least `minimumHeight`, the visible height of the scroll view.
///
/// - Spare height goes above the plans, so on tall screens they sit right above the purchase button.
/// - When the content is taller than the screen, as on an iPhone SE or at larger text sizes, the header is
///   offered less height. Its title keeps its size and its artwork shrinks, down to `minimumArtworkHeight`.
///   Only content that still doesn't fit scrolls under the pinned footer.
///
/// A `Layout` rather than a measured `@State` height, so the artwork has its final size in the first frame.
struct PaywallContentLayout: Layout {
    var minimumHeight: CGFloat
    var minimumArtworkHeight: CGFloat = 100
    var minimumSpacingAbovePlans: CGFloat = 24

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, width: proposal.width).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arrangement = arrange(subviews, width: bounds.width)

        for (subview, placement) in zip(subviews, arrangement.placements) {
            subview.place(
                at: CGPoint(x: bounds.midX, y: bounds.minY + placement.y),
                anchor: .top,
                proposal: placement.proposal
            )
        }
    }

    /// Where each subview goes and the height it's offered, plus the total size. `width` is nil when the
    /// parent asks for the ideal size.
    private func arrange(
        _ subviews: Subviews,
        width: CGFloat?
    ) -> (placements: [(y: CGFloat, proposal: ProposedViewSize)], size: CGSize) {
        guard subviews.count >= 3 else {
            assertionFailure("PaywallContentLayout expects a header, the benefits and the plans.")
            return ([], .zero)
        }

        let naturalHeight = ProposedViewSize(width: width, height: nil)
        let header = subviews[0]
        let sections = subviews.dropFirst().map { $0.sizeThatFits(naturalHeight) }
        let sectionsHeight = sections.reduce(0) { $0 + $1.height }

        // Offered no height at all, the header is just its title: the artwork is the part that gives way.
        let headerText = header.sizeThatFits(ProposedViewSize(width: width, height: 0)).height
        let naturalHeader = header.sizeThatFits(naturalHeight).height
        let smallestHeader = min(naturalHeader, headerText + minimumArtworkHeight)
        let roomForHeader = minimumHeight - sectionsHeight - minimumSpacingAbovePlans
        let headerProposal = ProposedViewSize(
            width: width,
            height: min(naturalHeader, max(smallestHeader, roomForHeader))
        )
        let headerSize = header.sizeThatFits(headerProposal)

        let spacingAbovePlans = max(minimumSpacingAbovePlans, minimumHeight - headerSize.height - sectionsHeight)

        var placements = [(y: CGFloat(0), proposal: headerProposal)]
        var y = headerSize.height

        for (index, size) in sections.enumerated() {
            // The sections are the benefits, the plans, then the footer; the spare height goes before the plans.
            if index == 1 {
                y += spacingAbovePlans
            }
            placements.append((y, ProposedViewSize(width: width, height: size.height)))
            y += size.height
        }

        let contentWidth = width ?? ([headerSize] + sections).map(\.width).max() ?? 0
        return (placements, CGSize(width: contentWidth, height: y))
    }
}
