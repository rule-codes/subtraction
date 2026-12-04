import Subtraction
import Testing

enum `Subtraction.Predecessor Tests` {}

extension `Subtraction.Predecessor Tests` {
    @Suite
    struct `Predecessor checks and saturates movement to the previous value` {

        @Test
        func `Predecessor reports and throws at the least value`() {
            let report = Subtraction.Predecessor.reporting(UInt.zero)
            #expect(report.value == UInt.max)
            #expect(report.overflow)
            #expect(throws: Subtraction.Error.overflow) {
                try Subtraction.Predecessor.exact(UInt.zero)
            }
        }

        @Test
        func `Exact and saturating predecessor operations select the previous value`() throws {
            #expect(try Subtraction.Predecessor.exact(UInt(42)) == 41)
            #expect(Subtraction.Predecessor.saturating(UInt.zero) == .zero)
        }
    }
}
