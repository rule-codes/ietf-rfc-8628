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

    public static let length = 8

    public init(drawing bytes: some Swift::Sequence<Byte>) throws(IETF.RFC.`6749`.Error) {
        let alphabet = Self.alphabet
        let limit = 256 - 256 % alphabet.count
        var drawn: [Character] = []
        for byte in bytes where Int(byte.bitPattern) < limit {
            drawn.append(alphabet[Int(byte.bitPattern) % alphabet.count])
            if drawn.count == Self.length { break }
        }
        guard drawn.count == Self.length else {
            throw .invalidParameter("user_code", reason: "needs \(Self.length) bytes below \(limit) to draw from")
        }
        let half = Self.length / 2
        try self.init(String(drawn[..<half]) + "-" + String(drawn[half...]))
    }

    public var normalized: String {
        var kept: [UInt8] = []
        for byte in rawValue.utf8 {
            switch byte {
            case 0x61...0x7A: kept.append(byte - 0x20)
            case 0x41...0x5A, 0x30...0x39: kept.append(byte)
            default: continue
            }
        }
        return String(decoding: kept, as: UTF8.self)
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
