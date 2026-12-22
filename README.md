# subtraction

Use this package when you need the difference of two integers and must choose what happens if it doesn't fit: the wrapped value with an overflow flag, a thrown error, or a value clamped to the type's bounds.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/subtraction", branch: "main")`
- `.product(name: "Subtraction", package: "subtraction")`

## Products

- `Subtraction` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Subtraction

- `Subtraction` (enum)
- `Subtraction.Error` (enum)
- `Subtraction.Predecessor` (enum)
- `Subtraction.Retreat` (enum)
- `Subtraction.Signed` (enum)
