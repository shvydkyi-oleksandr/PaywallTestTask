import Foundation
import Testing
@testable import PaywallTestTask

struct SavingsFormatStyleTests {
    @Test(arguments: [
        (0.3, "30%"),
        (0.27735, "27%"),
        (0.299, "29%"),
        (0.5, "50%"),
    ])
    func showsAWholePercentRoundedDown(fraction: Double, expected: String) {
        let style = FloatingPointFormatStyle<Double>.Percent.savings.locale(Locale(identifier: "en_US"))

        #expect(fraction.formatted(style) == expected)
    }
}
