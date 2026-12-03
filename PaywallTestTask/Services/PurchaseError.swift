import Foundation

nonisolated enum PurchaseError: LocalizedError, Equatable, Sendable {
    /// The user closed the store sheet. Not shown as an error.
    case cancelled
    case paymentFailed
    case nothingToRestore

    // LocalizedError is nonisolated, while Xcode 26 isolates the generated symbols.
    var errorDescription: String? {
        switch self {
        case .cancelled:
            String(localized: "error.purchaseCancelled")
        case .paymentFailed:
            String(localized: "error.paymentFailed")
        case .nothingToRestore:
            String(localized: "error.nothingToRestore")
        }
    }
}
