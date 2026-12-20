public import IETF_RFC_6749
internal import WHATWG_URL_Form_Encoding

extension IETF.RFC.`8628`.Authorization {

    public struct Request: Hashable, Sendable {

        public let clientID: IETF.RFC.`6749`.Client.Identifier?

        public let scope: IETF.RFC.`6749`.Scope?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            clientID: IETF.RFC.`6749`.Client.Identifier? = nil,
            scope: IETF.RFC.`6749`.Scope? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            for parameter in extensions where Self.names.contains(parameter.name) {
                throw .repeatedParameter(parameter.name)
            }
            self.clientID = clientID
            self.scope = scope
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`8628`.Authorization.Request {

    static let names: Set<String> = ["client_id", "scope"]

    public static let contentType = "application/x-www-form-urlencoded"

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters: [IETF.RFC.`6749`.Parameter] = []
        if let clientID {
            parameters.append(.init(name: "client_id", value: clientID.rawValue))
        }
        if let scope {
            parameters.append(scope.parameter("scope"))
        }
        return parameters + extensions
    }

    public var body: String {
        WHATWG.Form_URL_Encoded.serialize(parameters.map { ($0.name, $0.value) })
    }

    public init(body: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`8628`.Form(decoding: body, defined: Self.names)
        try self.init(
            clientID: form.defined["client_id"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Client.Identifier(value)
            },
            scope: form.defined["scope"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            },
            extensions: form.extensions
        )
    }
}
