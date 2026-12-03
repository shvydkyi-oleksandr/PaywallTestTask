import SwiftUI

/// Arranges a plan card's three subviews (name row, detail, price) in the first arrangement that fits:
///
/// 1. The mockup's: name and a one-line detail on the left, price centered on the right.
/// 2. For longer text, such as Ukrainian prices: price beside the name, detail below at full width.
/// 3. For accessibility text sizes: everything stacked.
///
/// Uses `CGFloat` because the `Layout` API does. A `Layout` rather than `ViewThatFits`, so the same views move between arrangements instead of being
/// replaced. That keeps their identity as text grows, which the accessibility audit relies on.
struct PlanCardLayout: Layout {
    var horizontalSpacing: CGFloat = 8
    var verticalSpacing: CGFloat = 2
    var stackedSpacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, width: proposal.width).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arrangement = arrange(subviews, width: bounds.width)

        for (subview, frame) in zip(subviews, arrangement.frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    /// The frames for the name row, detail and price, plus the total size. `width` is nil when the
    /// parent asks for the ideal size.
    private func arrange(_ subviews: Subviews, width: CGFloat?) -> (frames: [CGRect], size: CGSize) {
        guard subviews.count == 3 else {
            assertionFailure("PlanCardLayout expects a name row, a detail and a price.")
            return ([], .zero)
        }

        let name = subviews[0].sizeThatFits(.unspecified)
        let detail = subviews[1].sizeThatFits(.unspecified)
        let price = subviews[2].sizeThatFits(.unspecified)
        let mockupWidth = max(name.width, detail.width) + horizontalSpacing + price.width

        // 1. The mockup's arrangement, also used for the ideal size.
        guard let width, width.isFinite else {
            return mockupArrangement(name: name, detail: detail, price: price, width: mockupWidth)
        }

        if mockupWidth <= width {
            return mockupArrangement(name: name, detail: detail, price: price, width: width)
        }

        // 2. Price beside the name, detail wrapping below.
        if name.width + horizontalSpacing + price.width <= width {
            let rowHeight = max(name.height, price.height)
            let wrappedDetail = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil))

            let frames = [
                CGRect(origin: CGPoint(x: 0, y: (rowHeight - name.height) / 2), size: name),
                CGRect(origin: CGPoint(x: 0, y: rowHeight + verticalSpacing), size: wrappedDetail),
                CGRect(origin: CGPoint(x: width - price.width, y: (rowHeight - price.height) / 2), size: price),
            ]
            return (frames, CGSize(width: width, height: rowHeight + verticalSpacing + wrappedDetail.height))
        }

        // 3. Everything stacked, each part wrapping to the available width.
        let proposal = ProposedViewSize(width: width, height: nil)
        var y: CGFloat = 0
        var frames: [CGRect] = []

        for subview in subviews {
            let size = subview.sizeThatFits(proposal)
            frames.append(CGRect(origin: CGPoint(x: 0, y: y), size: size))
            y += size.height + stackedSpacing
        }

        return (frames, CGSize(width: width, height: y - stackedSpacing))
    }

    private func mockupArrangement(name: CGSize, detail: CGSize, price: CGSize, width: CGFloat) -> (frames: [CGRect], size: CGSize) {
        let textHeight = name.height + verticalSpacing + detail.height
        let height = max(textHeight, price.height)
        let textTop = (height - textHeight) / 2

        let frames = [
            CGRect(origin: CGPoint(x: 0, y: textTop), size: name),
            CGRect(origin: CGPoint(x: 0, y: textTop + name.height + verticalSpacing), size: detail),
            CGRect(origin: CGPoint(x: width - price.width, y: (height - price.height) / 2), size: price),
        ]
        return (frames, CGSize(width: width, height: height))
    }
}
