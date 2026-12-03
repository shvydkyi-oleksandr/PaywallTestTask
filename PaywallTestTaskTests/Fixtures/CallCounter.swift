/// Counts calls to a closure, such as the paywall's dismiss callback.
@MainActor
final class CallCounter {
    private(set) var count = 0

    func record() {
        count += 1
    }
}
