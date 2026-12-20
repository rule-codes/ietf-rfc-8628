public import IETF_RFC_3986
public import IETF_RFC_6749
public import IETF_RFC_8259

extension IETF.RFC.`8628`.Authorization {

    public struct Response: Hashable, Sendable {

        public let deviceCode: IETF.RFC.`8628`.Device.Code

        public let userCode: IETF.RFC.`8628`.User.Code

        public let verification: IETF.RFC.`3986`.URI

        public let verificationComplete: IETF.RFC.`3986`.URI?

        public let expiresIn: Duration

        public let interval: Duration

        public let extensions: IETF.RFC.`8259`.Object

        public init(
            deviceCode: IETF.RFC.`8628`.Device.Code,
            userCode: IETF.RFC.`8628`.User.Code,
            verification: IETF.RFC.`3986`.URI,
            verificationComplete: IETF.RFC.`3986`.URI? = nil,
            expiresIn: Duration,
            interval: Duration = Self.interval,
            extensions: IETF.RFC.`8259`.Object = [:]
        ) throws(IETF.RFC.`6749`.Error) {
            for key in extensions.keys where Self.names.contains(key) {
                throw .repeatedParameter(key)
            }
            try IETF.RFC.`8628`.Grammar.seconds(expiresIn, parameter: "expires_in", allowsZero: false)
            try IETF.RFC.`8628`.Grammar.seconds(interval, parameter: "interval", allowsZero: true)
            self.deviceCode = deviceCode
            self.userCode = userCode
            self.verification = verification
            self.verificationComplete = verificationComplete
            self.expiresIn = expiresIn
            self.interval = interval
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`8628`.Authorization.Response {

    public static let interval: Duration = .seconds(5)

    static let names: Set<String> = [
        "device_code", "user_code", "verification_uri", "verification_uri_complete", "expires_in", "interval",
    ]

    public static let contentType = "application/json;charset=UTF-8"

    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = [
            "device_code": deviceCode.json,
            "user_code": userCode.json,
            "verification_uri": .string(verification.value),
            "expires_in": .number(IETF.RFC.`8259`.Number(Int(expiresIn.components.seconds))),
            "interval": .number(IETF.RFC.`8259`.Number(Int(interval.components.seconds))),
        ]
        if let verificationComplete {
            object["verification_uri_complete"] = .string(verificationComplete.value)
        }
        for (key, value) in extensions {
            object[key] = value
        }
        return object
    }

    public func encoded() -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`6749`.Error) {
        guard let expiresIn = try Self.seconds(object, "expires_in") else { throw .missingParameter("expires_in") }
        try self.init(
            deviceCode: IETF.RFC.`8628`.Device.Code(Self.required(object, "device_code")),
            userCode: IETF.RFC.`8628`.User.Code(Self.required(object, "user_code")),
            verification: IETF.RFC.`8628`.Grammar.uri(Self.required(object, "verification_uri"), parameter: "verification_uri"),
            verificationComplete: Self.string(object, "verification_uri_complete").map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`8628`.Grammar.uri(value, parameter: "verification_uri_complete")
            },
            expiresIn: expiresIn,
            interval: Self.seconds(object, "interval") ?? Self.interval,
            extensions: IETF.RFC.`8259`.Object(object.filter { !Self.names.contains($0.key) })
        )
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`6749`.Error) {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(bytes.map { Byte(bitPattern: $0) })
        } catch {
            throw .invalidJSON(error)
        }
        guard let object = value.object else { throw .notAnObject }
        try self.init(json: object)
    }

    static func string(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`6749`.Error) -> String? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let string = value.string else {
            throw .invalidParameter(name, reason: "must be a JSON string")
        }
        return string
    }

    static func required(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`6749`.Error) -> String {
        guard let string = try string(object, name) else { throw .missingParameter(name) }
        return string
    }

    static func seconds(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`6749`.Error) -> Duration? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let seconds = value.number?.int64, seconds >= 0 else {
            throw .invalidParameter(name, reason: "must be a JSON integer, not negative")
        }
        return .seconds(seconds)
    }
}
