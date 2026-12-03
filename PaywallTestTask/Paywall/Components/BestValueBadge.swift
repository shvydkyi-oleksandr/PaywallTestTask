import SwiftUI

struct BestValueBadge: View {
    var body: some View {
        Text(.planBadgeBestValue)
            .font(.caption2.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Theme.badgeBackground, in: Capsule())
            .accessibilityIdentifier("plan.bestValueBadge")
    }
}

#Preview {
    BestValueBadge()
}
