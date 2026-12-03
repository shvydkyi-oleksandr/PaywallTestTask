/// Where the paywall is in a purchase or restore.
///
/// The controls are disabled while the state is `loading`; `success` and `failure` show an alert.
nonisolated enum PurchaseState: Equatable, Sendable {
    case idle
    case loading(PurchaseOperation)
    case success(PurchaseOperation)
    case failure(PurchaseOperation, message: String)

    var isLoading: Bool {
        switch self {
        case .loading: true
        case .idle, .success, .failure: false
        }
    }
}
