nonisolated enum AnalyticsEvent: Equatable, Sendable {
    case paywallShown
    case planSelected(planID: String)
    case purchaseStarted(planID: String)
    case purchaseCompleted(planID: String)
    case purchaseCancelled(planID: String)
    case purchaseFailed(planID: String, reason: String)
    case restoreStarted
    case restoreCompleted
    case restoreFailed(reason: String)
    case legalDocumentTapped(LegalDocument)
    case paywallClosed

    /// The event name in the snake_case style analytics tools expect.
    var name: String {
        switch self {
        case .paywallShown: "paywall_shown"
        case .planSelected: "plan_selected"
        case .purchaseStarted: "purchase_started"
        case .purchaseCompleted: "purchase_completed"
        case .purchaseCancelled: "purchase_cancelled"
        case .purchaseFailed: "purchase_failed"
        case .restoreStarted: "restore_started"
        case .restoreCompleted: "restore_completed"
        case .restoreFailed: "restore_failed"
        case .legalDocumentTapped: "legal_document_tapped"
        case .paywallClosed: "paywall_closed"
        }
    }

    var parameters: [String: String] {
        switch self {
        case .planSelected(let planID), .purchaseStarted(let planID),
             .purchaseCompleted(let planID), .purchaseCancelled(let planID):
            ["plan_id": planID]
        case .purchaseFailed(let planID, let reason):
            ["plan_id": planID, "reason": reason]
        case .restoreFailed(let reason):
            ["reason": reason]
        case .legalDocumentTapped(let document):
            ["document": document.rawValue]
        case .paywallShown, .restoreStarted, .restoreCompleted, .paywallClosed:
            [:]
        }
    }
}
