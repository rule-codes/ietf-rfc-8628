public import IETF_RFC_6749
internal import IETF_RFC_8259

extension IETF.RFC.`8628`.Device {

    public struct Code: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`8628`.Grammar.check(rawValue, parameter: "device_code")
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8628`.Device.Code: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`8628`.Device.Code {

    public func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }
}

extension IETF.RFC.`8628`.Device.Code {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
