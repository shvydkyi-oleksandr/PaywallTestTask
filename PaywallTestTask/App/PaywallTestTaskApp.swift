import SwiftUI

@main
struct PaywallTestTaskApp: App {
    var body: some Scene {
        WindowGroup {
            // The app stays in light mode because the hero artwork has a white background baked in.
            // The target sets UIUserInterfaceStyle to Light, which also keeps the launch screen light.
            RootView()
        }
    }
}
