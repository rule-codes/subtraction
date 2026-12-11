import Addition
import Polarity

extension Subtraction {
    @frozen public enum Error: Swift::Error, Hashable, Sendable {
        case overflow
    }
}
