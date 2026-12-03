/// The store operation a `PurchaseState` refers to.
nonisolated enum PurchaseOperation: Equatable, Sendable {
    case purchase
    case restore
}
