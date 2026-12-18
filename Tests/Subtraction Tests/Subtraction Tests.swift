import Addition
import Polarity
import Subtraction
import Testing

private let polarities: [Polarity] = [.negative, .positive]

private func forEveryPair<Value: FixedWidthInteger>(
    of _: Value.Type,
    _ body: (Value, Value, Int) -> Void
) {
    for lhs in Value.min...Value.max {
        for rhs in Value.min...Value.max {
            body(lhs, rhs, Int(lhs) - Int(rhs))
        }
    }
}

private func fits<Value: FixedWidthInteger>(_ oracle: Int, in _: Value.Type) -> Bool {
    (Int(Value.min)...Int(Value.max)).contains(oracle)
}

@Test
func `Reporting returns the wrapped difference and flags overflow exactly when the difference is out of range`() {
    forEveryPair(of: UInt8.self) { lhs, rhs, oracle in
        let reported = Subtraction.reporting(lhs, rhs)
        #expect(reported.value == lhs &- rhs)
        #expect(reported.overflow == !fits(oracle, in: UInt8.self))
    }
    forEveryPair(of: Int8.self) { lhs, rhs, oracle in
        let reported = Subtraction.reporting(lhs, rhs)
        #expect(reported.value == lhs &- rhs)
        #expect(reported.overflow == !fits(oracle, in: Int8.self))
    }
}

@Test
func `Exact throws exactly when the difference is out of range and otherwise returns the difference`() {
    forEveryPair(of: UInt8.self) { lhs, rhs, oracle in
        do throws(Subtraction.Error) {
            let result = try Subtraction.exact(lhs, rhs)
            #expect(fits(oracle, in: UInt8.self))
            #expect(Int(result) == oracle)
        } catch {
            #expect(!fits(oracle, in: UInt8.self))
            #expect(error == .overflow)
        }
    }
    forEveryPair(of: Int8.self) { lhs, rhs, oracle in
        do throws(Subtraction.Error) {
            let result = try Subtraction.exact(lhs, rhs)
            #expect(fits(oracle, in: Int8.self))
            #expect(Int(result) == oracle)
        } catch {
            #expect(!fits(oracle, in: Int8.self))
            #expect(error == .overflow)
        }
    }
}

@Test
func `Saturating returns the true difference when it fits, else the maximum for a signed value and a negative right operand, else the minimum`() {
    forEveryPair(of: UInt8.self) { lhs, rhs, oracle in
        #expect(Subtraction.saturating(lhs, rhs) == (fits(oracle, in: UInt8.self) ? UInt8(oracle) : .zero))
    }
    forEveryPair(of: Int8.self) { lhs, rhs, oracle in
        let expected: Int8 = fits(oracle, in: Int8.self) ? Int8(oracle) : (rhs < 0 ? .max : .min)
        #expect(Subtraction.saturating(lhs, rhs) == expected)
    }
}

@Test
func `Signed subtraction is signed addition with the right operand's polarity flipped`() throws {
    for lhs in UInt8.min...UInt8.max {
        for rhs in UInt8.min...UInt8.max {
            for lhsPolarity in polarities {
                for rhsPolarity in polarities {
                    let subtracted = Subtraction.Signed.saturating(
                        lhsMagnitude: lhs,
                        lhsPolarity: lhsPolarity,
                        rhsMagnitude: rhs,
                        rhsPolarity: rhsPolarity
                    )
                    let added = Addition.Signed.saturating(
                        lhsMagnitude: lhs,
                        lhsPolarity: lhsPolarity,
                        rhsMagnitude: rhs,
                        rhsPolarity: rhsPolarity.opposite
                    )
                    #expect(subtracted.polarity == added.polarity && subtracted.magnitude == added.magnitude)
                    if subtracted.magnitude == 0 { #expect(subtracted.polarity == .positive) }
                }
            }
        }
    }
}

@Test
func `Signed subtraction of equal polarities never overflows and gives the difference of the magnitudes`() throws {
    for lhs in UInt8.min...UInt8.max {
        for rhs in UInt8.min...UInt8.max {
            for polarity in polarities {
                let result = try Subtraction.Signed.exact(
                    lhsMagnitude: lhs,
                    lhsPolarity: polarity,
                    rhsMagnitude: rhs,
                    rhsPolarity: polarity
                )
                #expect(result.magnitude == (lhs >= rhs ? lhs - rhs : rhs - lhs))
                if lhs > rhs { #expect(result.polarity == polarity) }
                if lhs < rhs { #expect(result.polarity == polarity.opposite) }
            }
        }
    }
}

@Test
func `Signed subtraction of opposite polarities overflows when the magnitudes sum past the maximum, and saturating clamps keeping the left polarity`() {
    for lhs in UInt8.min...UInt8.max {
        for rhs in UInt8.min...UInt8.max {
            for lhsPolarity in polarities {
                let overflows = Int(lhs) + Int(rhs) > Int(UInt8.max)
                let saturated = Subtraction.Signed.saturating(
                    lhsMagnitude: lhs,
                    lhsPolarity: lhsPolarity,
                    rhsMagnitude: rhs,
                    rhsPolarity: lhsPolarity.opposite
                )
                #expect(saturated.magnitude == (overflows ? UInt8.max : lhs + rhs))
                if saturated.magnitude != 0 { #expect(saturated.polarity == lhsPolarity) }
                do throws(Subtraction.Error) {
                    let exact = try Subtraction.Signed.exact(
                        lhsMagnitude: lhs,
                        lhsPolarity: lhsPolarity,
                        rhsMagnitude: rhs,
                        rhsPolarity: lhsPolarity.opposite
                    )
                    #expect(!overflows)
                    #expect(exact.magnitude == saturated.magnitude)
                } catch {
                    #expect(overflows)
                    #expect(error == .overflow)
                }
            }
        }
    }
}

@Test
func `full width subtraction handles signed zero and extreme bounds`() throws {
    let cancellation = try Subtraction.Signed.exact(
        lhsMagnitude: UInt.max,
        lhsPolarity: .negative,
        rhsMagnitude: UInt.max,
        rhsPolarity: .negative
    )
    #expect(cancellation.magnitude == 0)
    #expect(cancellation.polarity == .positive)
    for lhs: Polarity in [.negative, .positive] {
        for rhs: Polarity in [.negative, .positive] {
            let zero = try Subtraction.Signed.exact(
                lhsMagnitude: UInt.zero,
                lhsPolarity: lhs,
                rhsMagnitude: UInt.zero,
                rhsPolarity: rhs
            )
            #expect(zero.magnitude == 0 && zero.polarity == .positive)
        }
    }
    #expect(Subtraction.saturating(Int.min, 1) == Int.min)
    #expect(Subtraction.saturating(Int.max, -1) == Int.max)
    #expect(try Subtraction.exact(Int.min, Int.min) == 0)
    #expect(throws: Subtraction.Error.overflow) { try Subtraction.exact(UInt.zero, 1) }
}
