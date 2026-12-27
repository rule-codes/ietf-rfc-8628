internal import IETF_RFC_6749

extension IETF.RFC.`8628` {
    enum Grammar {}
}

extension IETF.RFC.`8628`.Grammar {

    static func check(_ value: String, parameter: String) throws(IETF.RFC.`6749`.Error) {
        guard !value.isEmpty else {
            throw .invalidParameter(parameter, reason: "must not be empty")
        }
        guard value.utf8.allSatisfy({ 0x20...0x7E ~= $0 }) else {
            throw .invalidParameter(parameter, reason: "must contain only VSCHAR characters")
        }
    }

    static func seconds(_ duration: Duration, parameter: String, allowsZero: Bool) throws(IETF.RFC.`6749`.Error) {
        let positive = allowsZero ? duration >= .zero : duration > .zero
        guard positive, duration <= .seconds(Int64.max), duration.attoseconds.isMultiple(of: 1_000_000_000_000_000_000) else {
            throw .invalidParameter(
                parameter,
                reason: allowsZero
                    ? "must be a whole number of seconds, not negative, that fits in 64 bits"
                    : "must be a whole number of seconds, more than zero, that fits in 64 bits"
            )
        }
    }

    static func uri(_ value: String, parameter: String) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`3986`.URI {
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(value)
        } catch {
            throw .invalidParameter(parameter, reason: "must be a URI")
        }
    }
}
