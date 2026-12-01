import Addition
import Polarity

extension Subtraction {
    public enum Error: Swift::Error, Hashable, Sendable {
        case overflow
    }
}
