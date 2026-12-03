import OSLog

/// Logs events to the Xcode console instead of sending them anywhere.
final class ConsoleAnalyticsService: AnalyticsService {
    private let logger = Logger(subsystem: "PaywallTestTask", category: "Analytics")

    func track(_ event: AnalyticsEvent) {
        let parameters = event.parameters
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: ", ")
        logger.notice("\(event.name, privacy: .public) \(parameters, privacy: .public)")
    }
}
