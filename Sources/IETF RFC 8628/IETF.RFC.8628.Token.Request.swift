public import IETF_RFC_6749
internal import WHATWG_URL_Form_Encoding

extension IETF.RFC.`8628`.Token {

    public struct Request: Hashable, Sendable {

        public let deviceCode: IETF.RFC.`8628`.Device.Code

        public let clientID: IETF.RFC.`6749`.Client.Identifier?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            deviceCode: IETF.RFC.`8628`.Device.Code,
            clientID: IETF.RFC.`6749`.Client.Identifier? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            for parameter in extensions where Self.names.contains(parameter.name) {
                throw .repeatedParameter(parameter.name)
            }
            self.deviceCode = deviceCode
            self.clientID = clientID
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`8628`.Token.Request {

    public static let grantType = "urn:ietf:params:oauth:grant-type:device_code"

    static let names: Set<String> = ["grant_type", "device_code", "client_id"]

    public static let contentType = "application/x-www-form-urlencoded"

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [
            IETF.RFC.`6749`.Parameter(name: "grant_type", value: Self.grantType),
            deviceCode.parameter("device_code"),
        ]
        if let clientID {
            parameters.append(.init(name: "client_id", value: clientID.rawValue))
        }
        return parameters + extensions
    }

    public var body: String {
        WHATWG.Form_URL_Encoded.serialize(parameters.map { ($0.name, $0.value) })
    }

    public init(body: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`8628`.Form(decoding: body, defined: Self.names)
        let grantType = try form.required("grant_type")
        guard grantType == Self.grantType else {
            throw .invalidParameter("grant_type", reason: "must be '\(Self.grantType)', found '\(grantType)'")
        }
        try self.init(
            deviceCode: IETF.RFC.`8628`.Device.Code(form.required("device_code")),
            clientID: form.defined["client_id"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Client.Identifier(value)
            },
            extensions: form.extensions
        )
    }
}
