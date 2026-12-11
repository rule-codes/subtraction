import Subtraction
import Testing

enum `Subtraction.Retreat Tests` {}

extension `Subtraction.Retreat Tests` {
    @Suite
    struct `Retreat checks and saturates backward movement by a count` {

        @Test
        func `Retreat reports and throws underflow as subtraction overflow`() {
            let report = Subtraction.Retreat.reporting(UInt(2), by: 3)
            #expect(report.value == UInt.max)
            #expect(report.overflow)
            #expect(throws: Subtraction.Error.overflow) {
                try Subtraction.Retreat.exact(UInt(2), by: 3)
            }
        }

        @Test
        func `Exact and saturating retreat operations move backward by a count`() throws {
            #expect(try Subtraction.Retreat.exact(UInt(7), by: 3) == 4)
            #expect(Subtraction.Retreat.saturating(UInt(2), by: 3) == .zero)
        }
    }
}

extension `Subtraction.Retreat Tests` {
    @Suite
    struct `Predecessor and Retreat are subtraction of one and of the count` {

        @Test
        func `Predecessor and Retreat report, throw and saturate as subtraction does`() {
            agree(UInt8.self)
            agree(Int8.self)
        }

        private func agree<Value: FixedWidthInteger>(_: Value.Type) {
            for left in 0...255 {
                let value = Value(truncatingIfNeeded: left)
                expectSame(Subtraction.Predecessor.reporting(value), Subtraction.reporting(value, 1))
                #expect(Subtraction.Predecessor.saturating(value) == Subtraction.saturating(value, 1))
                #expect(outcome { () throws(Subtraction.Error) in try Subtraction.Predecessor.exact(value) } == outcome { () throws(Subtraction.Error) in try Subtraction.exact(value, 1) })
                for right in 0...255 {
                    let count = Value(truncatingIfNeeded: right)
                    expectSame(Subtraction.Retreat.reporting(value, by: count), Subtraction.reporting(value, count))
                    #expect(Subtraction.Retreat.saturating(value, by: count) == Subtraction.saturating(value, count))
                    #expect(
                        outcome { () throws(Subtraction.Error) in try Subtraction.Retreat.exact(value, by: count) } == outcome { () throws(Subtraction.Error) in try Subtraction.exact(value, count) }
                    )
                }
            }
        }

        private func outcome<Value>(
            _ body: () throws(Subtraction.Error) -> Value
        ) -> Result<Value, Subtraction.Error> {
            do throws(Subtraction.Error) {
                return .success(try body())
            } catch {
                return .failure(error)
            }
        }

        private func expectSame<Value: FixedWidthInteger>(
            _ lhs: (value: Value, overflow: Bool),
            _ rhs: (value: Value, overflow: Bool)
        ) {
            #expect(lhs.value == rhs.value && lhs.overflow == rhs.overflow)
        }
    }
}
