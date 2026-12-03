import Foundation

/// A legal document represented by a demo alert.
nonisolated enum LegalDocument: String, Hashable, Sendable {
    case termsOfUse
    case privacyPolicy

    @MainActor var title: LocalizedStringResource {
        switch self {
        case .termsOfUse: .footerTermsOfUse
        case .privacyPolicy: .footerPrivacyPolicy
        }
    }
}
