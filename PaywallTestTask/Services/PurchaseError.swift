import Foundation

nonisolated enum PurchaseError: LocalizedError, Equatable, Sendable {
    /// The user closed the store sheet. Not shown as an error.
    case cancelled
    case paymentFailed
    case nothingToRestore

    var errorDescription: String? {
        switch self {
        case .cancelled:
            String(localized: .errorPurchaseCancelled)
        case .paymentFailed:
            String(localized: .errorPaymentFailed)
        case .nothingToRestore:
            String(localized: .errorNothingToRestore)
        }
    }
}
