#if (os(macOS) || os(Linux)) && !DEBUG
    import Subtraction
    import Benchmark
    import Testing

    extension Allocations {
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let larger: Swift.UInt = 7
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let smaller: Swift.UInt = 3

        @Test
        func `Subtraction.Signed.exact(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)`() {
            Self.record("Subtraction.Signed.exact(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)", expected: 0) {
                do throws(Subtraction.Error) {
                    Benchmark.consume(
                        try Subtraction.Signed.exact(
                            lhsMagnitude: Self.larger,
                            lhsPolarity: .positive,
                            rhsMagnitude: Self.smaller,
                            rhsPolarity: .negative
                        )
                    )
                } catch {}
            }
        }

        @Test
        func `Subtraction.Signed.saturating(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)`() {
            Self.record("Subtraction.Signed.saturating(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)", expected: 0) {
                Benchmark.consume(
                    Subtraction.Signed.saturating(
                        lhsMagnitude: Self.larger,
                        lhsPolarity: .positive,
                        rhsMagnitude: Self.smaller,
                        rhsPolarity: .negative
                    )
                )
            }
        }
    }
#endif
