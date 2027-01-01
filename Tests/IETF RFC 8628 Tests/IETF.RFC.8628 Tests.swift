import IETF_RFC_8628
import Testing

enum `IETF.RFC.8628 Tests` {}

extension `IETF.RFC.8628 Tests` {
    @Suite struct `RFC Example` {}
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.8628 Tests` {

    static let device = "GmRhmhcxhwAzkoEqiMEg_DnyEysNkuNhszIySk9eS"

    static let client = "1406020730"

    static func response(
        expiresIn: Duration = .seconds(1800),
        interval: Duration = .seconds(5)
    ) throws -> IETF.RFC.`8628`.Authorization.Response {
        try IETF.RFC.`8628`.Authorization.Response(
            device: .init(device),
            user: .init("WDJB-MJHT"),
            verification: IETF.RFC.`3986`.URI("https://example.com/device"),
            complete: IETF.RFC.`3986`.URI("https://example.com/device?user_code=WDJB-MJHT"),
            expiresIn: expiresIn,
            interval: interval
        )
    }
}

extension `IETF.RFC.8628 Tests`.`RFC Example` {

    @Test
    func `section 3.1 request reads its client`() throws {
        let request = try IETF.RFC.`8628`.Authorization.Request(body: "client_id=1406020730")
        #expect(request.clientID?.rawValue == `IETF.RFC.8628 Tests`.client)
        #expect(request.scope == nil)
        #expect(request.body == "client_id=1406020730")
    }

    @Test
    func `section 3.1 request reads its scope`() throws {
        let request = try IETF.RFC.`8628`.Authorization.Request(body: "client_id=1406020730&scope=read")
        #expect(request.scope?.description == "read")
    }

    @Test
    func `a user code prints as the server issued it`() throws {
        let code = try IETF.RFC.`8628`.User.Code("WDJB-MJHT")
        #expect(code.description == "WDJB-MJHT")
    }

    @Test
    func `section 3.2 response reads every member`() throws {
        let text = """
            {"device_code":"GmRhmhcxhwAzkoEqiMEg_DnyEysNkuNhszIySk9eS","user_code":"WDJB-MJHT",\
            "verification_uri":"https://example.com/device",\
            "verification_uri_complete":"https://example.com/device?user_code=WDJB-MJHT",\
            "expires_in":1800,"interval":5}
            """
        let response = try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: text))
        #expect(response == (try `IETF.RFC.8628 Tests`.response()))
    }

    @Test
    func `section 3.4 token request writes the device code grant`() throws {
        let request = try IETF.RFC.`8628`.Token.Request(
            deviceCode: .init(`IETF.RFC.8628 Tests`.device),
            clientID: .init(`IETF.RFC.8628 Tests`.client)
        )
        #expect(
            request.body
                == "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code&device_code=GmRhmhcxhwAzkoEqiMEg_DnyEysNkuNhszIySk9eS&client_id=1406020730"
        )
        #expect(try IETF.RFC.`8628`.Token.Request(body: request.body) == request)
    }

    @Test
    func `section 3.5 names four error codes`() throws {
        let codes = IETF.RFC.`8628`.Token.Error.Code.allCases.map(\.rawValue)
        #expect(codes == ["authorization_pending", "slow_down", "access_denied", "expired_token"])
        for code in IETF.RFC.`8628`.Token.Error.Code.allCases {
            #expect(IETF.RFC.`8628`.Token.Error.Code(try code.error()) == code)
        }
    }
}

extension `IETF.RFC.8628 Tests`.Unit {

    @Test
    func `a response written and read back is equal`() throws {
        let response = try `IETF.RFC.8628 Tests`.response()
        #expect(try IETF.RFC.`8628`.Authorization.Response(decoding: response.encoded()) == response)
    }

    @Test
    func `a response without an interval polls every five seconds`() throws {
        let text = #"{"device_code":"a","user_code":"B","verification_uri":"https://example.com/device","expires_in":600}"#
        let response = try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: text))
        #expect(response.interval == .seconds(5))
        #expect(response.complete == nil)
    }

    @Test
    func `slow down adds five seconds and the other codes keep the interval`() {
        #expect(IETF.RFC.`8628`.Token.Error.Code.slowDown.interval(after: .seconds(5)) == .seconds(10))
        #expect(IETF.RFC.`8628`.Token.Error.Code.authorizationPending.interval(after: .seconds(5)) == .seconds(5))
        #expect(IETF.RFC.`8628`.Token.Error.Code.accessDenied.isFinal)
        #expect(IETF.RFC.`8628`.Token.Error.Code.expiredToken.isFinal)
        #expect(!IETF.RFC.`8628`.Token.Error.Code.slowDown.isFinal)
    }

    @Test
    func `a drawn user code is eight letters of the base-20 set, shown in two halves`() throws {
        let code = try IETF.RFC.`8628`.User.Code(drawing: (0..<8).map { Byte(bitPattern: UInt8($0)) })
        #expect(code.rawValue == "BCDF-GHJK")
        #expect(code.normalized == "BCDFGHJK")
    }

    @Test
    func `an entered user code matches whatever its case and punctuation`() throws {
        let code = try IETF.RFC.`8628`.User.Code("WDJB-MJHT")
        #expect(code.matches("wdjbmjht"))
        #expect(code.matches("WDJB MJHT"))
        #expect(code.matches("wdjb-mjht"))
        #expect(!code.matches("WDJB-MJHX"))
        #expect(!code.matches(""))
    }

    @Test
    func `a token request with another grant is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`8628`.Token.Request(body: "grant_type=authorization_code&device_code=a")
        }
    }
}

extension `IETF.RFC.8628 Tests`.`Edge Case` {

    @Test
    func `drawing skips bytes that would bias the alphabet and needs eight that do not`() throws {
        let bytes: [UInt8] = [255, 240, 0, 1, 2, 3, 4, 5, 6, 7]
        let code = try IETF.RFC.`8628`.User.Code(drawing: bytes.map(Byte.init(bitPattern:)))
        #expect(code.rawValue == "BCDF-GHJK")
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`8628`.User.Code(drawing: [240, 241, 0].map(Byte.init(bitPattern:)))
        }
    }

    @Test
    func `a response without expires_in, or with zero, is refused`() {
        let missing = #"{"device_code":"a","user_code":"B","verification_uri":"https://example.com/device"}"#
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("expires_in")) {
            try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: missing))
        }
        let zero = #"{"device_code":"a","user_code":"B","verification_uri":"https://example.com/device","expires_in":0}"#
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: zero))
        }
    }

    @Test
    func `a repeated parameter is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("client_id")) {
            try IETF.RFC.`8628`.Authorization.Request(body: "client_id=a&client_id=b")
        }
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("device_code")) {
            try IETF.RFC.`8628`.Token.Request(
                deviceCode: .init("a"),
                extensions: [.init(name: "device_code", value: "b")]
            )
        }
    }

    @Test
    func `an empty device code or user code is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`8628`.Device.Code("") }
        #expect(throws: IETF.RFC.`6749`.Error.self) { try IETF.RFC.`8628`.User.Code("") }
    }

    @Test
    func `slowing down has no interval past the longest duration`() {
        let slowing = IETF.RFC.`8628`.Token.Error.Code.slowing
        let longest = Duration(attoseconds: .max)
        #expect(IETF.RFC.`8628`.Token.Error.Code.slowDown.interval(after: longest - slowing) == longest)
        #expect(IETF.RFC.`8628`.Token.Error.Code.slowDown.interval(after: longest) == nil)
        #expect(IETF.RFC.`8628`.Token.Error.Code.authorizationPending.interval(after: longest) == longest)
    }

    @Test
    func `a response holds whole seconds up to the largest JSON integer`() throws {
        let most = try `IETF.RFC.8628 Tests`.response(expiresIn: .seconds(Int64.max), interval: .zero)
        #expect(most.json["expires_in"]?.number?.int64 == .max)
        #expect(most.json["interval"]?.number?.int64 == 0)
        let reason = "must be a whole number of seconds, more than zero, that fits in 64 bits"
        for refused in [Duration.zero, .seconds(-1), .milliseconds(1_500), .seconds(Int64.max) + .seconds(1)] {
            #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("expires_in", reason: reason)) {
                try `IETF.RFC.8628 Tests`.response(expiresIn: refused, interval: .zero)
            }
        }
    }

    @Test(arguments: [Duration.seconds(-1), .milliseconds(1_500), .seconds(Int64.max) + .seconds(1)])
    func `an interval that is no whole number of seconds from zero is refused`(interval: Duration) {
        let reason = "must be a whole number of seconds, not negative, that fits in 64 bits"
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("interval", reason: reason)) {
            try `IETF.RFC.8628 Tests`.response(interval: interval)
        }
    }

    @Test
    func `only a wait or a slower pace keeps the client polling, and other codes are not of this grant`() throws {
        #expect(!IETF.RFC.`8628`.Token.Error.Code.authorizationPending.isFinal)
        let foreign = try IETF.RFC.`6749`.Token.Error(code: .init("invalid_grant"))
        #expect(IETF.RFC.`8628`.Token.Error.Code(foreign) == nil)
        #expect(try IETF.RFC.`8628`.Token.Error.Code.slowDown.error(description: "wait").description == "wait")
    }

    @Test(arguments: [
        (#"{"device_code":1,"user_code":"B","verification_uri":"https://a.example","expires_in":9}"#, "device_code", "must be a JSON string"),
        (#"{"device_code":"a","user_code":"B","verification_uri":"a b","expires_in":9}"#, "verification_uri", "must be a URI"),
        (
            #"{"device_code":"a","user_code":"B","verification_uri":"https://a.example","verification_uri_complete":"a b","expires_in":9}"#,
            "verification_uri_complete", "must be a URI"
        ),
        (
            #"{"device_code":"a","user_code":"B","verification_uri":"https://a.example","expires_in":-1}"#,
            "expires_in", "must be a JSON integer, not negative"
        ),
        (
            #"{"device_code":"a","user_code":"B","verification_uri":"https://a.example","expires_in":9,"interval":"5"}"#,
            "interval", "must be a JSON integer, not negative"
        ),
    ])
    func `a response names the member it cannot read`(text: String, name: String, reason: String) {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter(name, reason: reason)) {
            try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: text))
        }
    }

    @Test
    func `a response that is no JSON object, or misses a code, is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.notAnObject) {
            try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: "[]"))
        }
        #expect(throws: IETF.RFC.`6749`.Error.self) {
            try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: "{"))
        }
        let null = #"{"device_code":null,"user_code":"B","verification_uri":"https://a.example","expires_in":9}"#
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("device_code")) {
            try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: null))
        }
    }

    @Test
    func `members a response does not define are kept, and may not repeat a defined one`() throws {
        let text = """
            {"device_code":"a","user_code":"B","verification_uri":"https://a.example",\
            "expires_in":9,"interval":null,"verification_uri_complete":null,"message":"hi"}
            """
        let response = try IETF.RFC.`8628`.Authorization.Response(decoding: [Byte](utf8: text))
        #expect(response.extensions == ["message": .string("hi")])
        #expect(response.interval == .seconds(5))
        #expect(response.complete == nil)
        #expect(response.json["message"] == .string("hi"))
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("interval")) {
            try IETF.RFC.`8628`.Authorization.Response(
                device: .init("a"),
                user: .init("B"),
                verification: IETF.RFC.`3986`.URI("https://a.example"),
                expiresIn: .seconds(9),
                extensions: ["interval": .string("5")]
            )
        }
    }

    @Test
    func `requests write every parameter in order, and read them back`() throws {
        let request = try IETF.RFC.`8628`.Authorization.Request(
            clientID: .init("app"),
            scope: .init("read write"),
            extensions: [.init(name: "audience", value: "a&b")]
        )
        #expect(request.body == "client_id=app&scope=read+write&audience=a%26b")
        #expect(try IETF.RFC.`8628`.Authorization.Request(body: request.body) == request)
        #expect(try IETF.RFC.`8628`.Authorization.Request().body.isEmpty)
        #expect(try IETF.RFC.`8628`.Authorization.Request(body: "client_id=&scope=read").clientID == nil)
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("scope")) {
            try IETF.RFC.`8628`.Authorization.Request(extensions: [.init(name: "scope", value: "read")])
        }
        let token = try IETF.RFC.`8628`.Token.Request(
            deviceCode: .init("a"),
            extensions: [.init(name: "audience", value: "b")]
        )
        #expect(token.body == "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code&device_code=a&audience=b")
        #expect(try IETF.RFC.`8628`.Token.Request(body: token.body) == token)
    }

    @Test
    func `a token request needs its grant and its device code`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("grant_type")) {
            try IETF.RFC.`8628`.Token.Request(body: "device_code=a")
        }
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("device_code")) {
            try IETF.RFC.`8628`.Token.Request(body: "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code")
        }
    }

    @Test
    func `a code holds visible ASCII and spaces only`() throws {
        #expect(try IETF.RFC.`8628`.Device.Code(" ~").rawValue == " ~")
        for refused in ["a\u{1F}", "a\u{7F}", "é"] {
            #expect(
                throws: IETF.RFC.`6749`.Error.invalidParameter("device_code", reason: "must contain only VSCHAR characters")
            ) { try IETF.RFC.`8628`.Device.Code(refused) }
        }
    }

    @Test
    func `a user code is compared by its letters and digits alone`() throws {
        #expect(try IETF.RFC.`8628`.User.Code("@AZ[`az{/09:").normalized == "AZAZ09")
        let marks = try IETF.RFC.`8628`.User.Code("--")
        #expect(!marks.matches("--"))
        #expect(try !IETF.RFC.`8628`.User.Code("A").matches("é"))
    }

    @Test
    func `every byte below 240 draws the letter of its remainder by twenty, and the ninth is left alone`() throws {
        let alphabet = IETF.RFC.`8628`.User.Code.alphabet
        #expect(String(alphabet) == "BCDFGHJKLMNPQRSTVWXZ")
        for byte in UInt8.min...239 {
            let code = try IETF.RFC.`8628`.User.Code(drawing: Array(repeating: Byte(bitPattern: byte), count: 9))
            let half = String(repeating: alphabet[Int(byte) % 20], count: 4)
            #expect(code.rawValue == half + "-" + half)
        }
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("user_code", reason: "needs 8 bytes below 240 to draw from")) {
            try IETF.RFC.`8628`.User.Code(drawing: Array(repeating: Byte(bitPattern: 0), count: 7))
        }
    }
}
