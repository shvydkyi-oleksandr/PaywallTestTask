import SwiftUI

/// The plan name, with the badge when the plan is the best value.
struct PlanNameRow: View {
    let name: LocalizedStringResource
    let isBestValue: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // At accessibility sizes the badge moves under the name, so neither gets cut off.
        // AnyLayout keeps the same views, so the switch doesn't replace them.
        layout {
            Text(name)
                .font(.headline)

            if isBestValue {
                BestValueBadge()
            }
        }
    }

    private var layout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        } else {
            AnyLayout(HStackLayout(spacing: 6))
        }
    }
}

#Preview {
    PlanNameRow(name: .planYearlyName, isBestValue: true)
}
