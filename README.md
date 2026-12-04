# subtraction

Use this package when you need the difference of two integers and must choose what happens if it doesn't fit: the wrapped value with an overflow flag, a thrown error, or a value clamped to the type's bounds. It also subtracts sign-magnitude pairs (an unsigned magnitude with a `Polarity`). Start from `Subtraction`; use `Subtraction.Signed` for sign-magnitude operands, `Subtraction.Predecessor` to step to the previous value and `Subtraction.Retreat` to move a value backward by a count. For the sum of two values, use the sibling package swift-addition instead.

## Laws

- `Subtraction.reporting` returns the two's-complement wrapped difference, and flags overflow exactly when the mathematical difference is outside `Value`'s range. `Subtraction.exact` throws exactly when that flag is set; otherwise it returns the difference.
- `Subtraction.saturating` returns the true difference when it fits. When it doesn't, it returns `.max` if `Value` is signed and the right operand is negative, and `.min` otherwise; for an unsigned `Value` that is zero.
- `Subtraction.Signed` is `Addition.Signed` with the right operand's polarity flipped, so it follows the same rules: a zero magnitude always has polarity `.positive`, even when both operands are zero or they cancel.
- In `Subtraction.Signed`, operands with the same polarity never overflow. The result is the difference of the magnitudes, with the left polarity when the left magnitude is at least the right one, and the opposite of the right polarity otherwise. Operands with opposite polarities overflow when the sum of the magnitudes exceeds `Storage.max`. In that case `Subtraction.Signed.saturating` clamps the magnitude to `.max` and keeps the left polarity.
- `Subtraction.Predecessor` and `Subtraction.Retreat` are `Subtraction` with a right operand of 1 and of the count: they report, throw and saturate as `Subtraction.reporting`, `Subtraction.exact` and `Subtraction.saturating` do.
