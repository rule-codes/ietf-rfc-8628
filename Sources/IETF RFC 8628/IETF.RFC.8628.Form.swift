public import IETF_RFC_6749
internal import WHATWG_URL_Form_Encoding

extension IETF.RFC.`8628` {

    struct Form {

        var defined: [String: String]

        var extensions: [IETF.RFC.`6749`.Parameter]
    }
}

extension IETF.RFC.`8628`.Form {

    init(decoding text: String, defined names: Set<String>) throws(IETF.RFC.`6749`.Error) {
        var defined: [String: String] = [:]
        var extensions: [IETF.RFC.`6749`.Parameter] = []
        for (name, value) in WHATWG.Form_URL_Encoded.parse(text) where !value.isEmpty {
            if names.contains(name) {
                guard defined[name] == nil else { throw .repeatedParameter(name) }
                defined[name] = value
            } else {
                extensions.append(IETF.RFC.`6749`.Parameter(name: name, value: value))
            }
        }
        self.init(defined: defined, extensions: extensions)
    }

    func required(_ name: String) throws(IETF.RFC.`6749`.Error) -> String {
        guard let value = defined[name] else { throw .missingParameter(name) }
        return value
    }
}
