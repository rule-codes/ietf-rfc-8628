public import Byte
public import IETF_RFC_6749
internal import IETF_RFC_8259

extension IETF.RFC.`8628`.User {

    public struct Code: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`8628`.Grammar.check(rawValue, parameter: "user_code")
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8628`.User.Code {

    public static let alphabet: [Character] = Array("BCDFGHJKLMNPQRSTVWXZ")

    static let letters: [UInt8] = Array("BCDFGHJKLMNPQRSTVWXZ".utf8)

    public static let length = 8

    public init(drawing bytes: some Swift::Sequence<Byte>) throws(IETF.RFC.`6749`.Error) {
        let alphabet = Self.alphabet
        let limit = 256 - 256 % alphabet.count
        let half = Self.length / 2
        var count = 0
        var drawn = ""
        for byte in bytes where Int(byte.bitPattern) < limit {
            if count == half { drawn.unicodeScalars.append("-") }
            drawn.unicodeScalars.append(Unicode.Scalar(Self.letters[Int(byte.bitPattern) % alphabet.count]))
            count += 1
            if count == Self.length { break }
        }
        guard count == Self.length else {
            throw .invalidParameter("user_code", reason: "needs \(Self.length) bytes below \(limit) to draw from")
        }
        try self.init(drawn)
    }

    public var normalized: String {
        var kept = ""
        for byte in rawValue.utf8 {
            switch byte {
            case 0x61...0x7A: kept.unicodeScalars.append(Unicode.Scalar(byte - 0x20))
            case 0x41...0x5A, 0x30...0x39: kept.unicodeScalars.append(Unicode.Scalar(byte))
            default: continue
            }
        }
        return kept
    }

    public func matches(_ entered: String) -> Bool {
        do throws(IETF.RFC.`6749`.Error) {
            let normalized = self.normalized
            let given = try Self(entered).normalized
            return !normalized.isEmpty && given == normalized
        } catch {
            return false
        }
    }
}

extension IETF.RFC.`8628`.User.Code: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`8628`.User.Code {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
