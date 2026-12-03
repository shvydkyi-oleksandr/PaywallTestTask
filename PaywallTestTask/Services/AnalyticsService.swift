/// Where paywall events are sent. A Firebase or Mixpanel implementation could replace the console one.
protocol AnalyticsService {
    func track(_ event: AnalyticsEvent)
}
