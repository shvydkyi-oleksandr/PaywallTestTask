/// What the main button offers, which depends on the selected plan.
nonisolated enum CallToAction: Equatable, Sendable {
    /// "Start Free Trial", for a plan with a trial.
    case startFreeTrial
    /// "Continue", for a plan without one.
    case `continue`
}
