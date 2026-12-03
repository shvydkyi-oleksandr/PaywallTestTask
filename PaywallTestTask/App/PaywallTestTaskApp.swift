import SwiftUI

@main
struct PaywallTestTaskApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                // The hero artwork has a white background baked in, so the app stays in light mode.
                .preferredColorScheme(.light)
        }
    }
}
