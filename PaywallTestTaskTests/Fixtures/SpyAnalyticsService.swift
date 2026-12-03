@testable import PaywallTestTask

/// Records tracked events instead of sending them.
@MainActor
final class SpyAnalyticsService: AnalyticsService {
    private(set) var events: [AnalyticsEvent] = []

    func track(_ event: AnalyticsEvent) {
        events.append(event)
    }
}
