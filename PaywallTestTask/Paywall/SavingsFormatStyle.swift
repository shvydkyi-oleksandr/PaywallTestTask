import Foundation

extension FormatStyle where Self == FloatingPointFormatStyle<Double>.Percent {
    /// A whole-number percentage, rounded down so a calculated saving is never overstated: 0.277 shows as "27%".
    nonisolated static var savings: Self {
        .percent.precision(.fractionLength(0)).rounded(rule: .down)
    }
}
