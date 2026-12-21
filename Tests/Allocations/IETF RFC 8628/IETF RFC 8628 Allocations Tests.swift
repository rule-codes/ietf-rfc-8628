#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_3986
    import IETF_RFC_6749
    import IETF_RFC_8259
    import IETF_RFC_8628
    import Testing

    extension Allocations {

        fileprivate static func made<Value, Failure: Swift.Error>(_ make: () throws(Failure) -> Value) -> Value {
            do throws(Failure) {
                return try make()
            } catch {
                preconditionFailure("the fixture is not valid: \(error)")
            }
        }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let device = made { try IETF.RFC.`8628`.Device.Code("GmRhmhcxhwAzkoEqiMEg_DnyEysNkuNhszIySk9eS") }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let user = made { try IETF.RFC.`8628`.User.Code("WDJB-MJHT") }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let authorizationRequest = made {
            try IETF.RFC.`8628`.Authorization.Request(
                body: "client_id=1406020730&scope=read"
            )
        }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let tokenRequest = made {
            try IETF.RFC.`8628`.Token.Request(
                body:
                    "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code&device_code=GmRhmhcxhwAzkoEqiMEg_DnyEysNkuNhszIySk9eS&client_id=1406020730"
            )
        }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let authorizationResponse = made {
            try IETF.RFC.`8628`.Authorization.Response(
                device: Self.device,
                user: Self.user,
                verification: IETF.RFC.`3986`.URI("https://example.com/device"),
                expiresIn: .seconds(1800)
            )
        }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let authorizationBytes = Self.authorizationResponse.encoded()

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let drawn: [Byte] = (0..<8).map { Byte(bitPattern: UInt8($0)) }

        // SAFETY: made once at first use and never mutated afterwards.
        nonisolated(unsafe) static let tokenError = made { try IETF.RFC.`8628`.Token.Error.Code.slowDown.error() }

        @Test
        func `hand counted authorization request`() {
            Self.record("IETF.RFC.8628.Authorization.Request.parameters", expected: 3) {
                Benchmark.consume(Self.authorizationRequest.parameters)
            }
            Self.record("IETF.RFC.8628.Authorization.Request.body", expected: 5) {
                Benchmark.consume(Self.authorizationRequest.body)
            }
            Self.record("IETF.RFC.8628.Authorization.Request.init(body:)", expected: 5) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`8628`.Authorization.Request(body: "client_id=1406020730&scope=read"))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `hand counted token request`() {
            Self.record(
                "IETF.RFC.8628.Token.Request.init(deviceCode:clientID:extensions:)",
                expected: 0
            ) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`8628`.Token.Request(deviceCode: Self.device))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.8628.Token.Request.parameters", expected: 3) {
                Benchmark.consume(Self.tokenRequest.parameters)
            }
            Self.record("IETF.RFC.8628.Token.Request.body", expected: 4) {
                Benchmark.consume(Self.tokenRequest.body)
            }
            Self.record("IETF.RFC.8628.Token.Request.init(body:)", expected: 7) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(
                        try IETF.RFC.`8628`.Token.Request(
                            body:
                                "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code&device_code=GmRhmhcxhwAzkoEqiMEg_DnyEysNkuNhszIySk9eS&client_id=1406020730"
                        )
                    )
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `hand counted authorization response`() {
            Self.record(
                "IETF.RFC.8628.Authorization.Response.init(device:user:verification:complete:expiresIn:interval:extensions:)",
                expected: 0
            ) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(
                        try IETF.RFC.`8628`.Authorization.Response(
                            device: Self.device,
                            user: Self.user,
                            verification: Self.authorizationResponse.verification,
                            expiresIn: .seconds(1800)
                        )
                    )
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.8628.Authorization.Response.json", expected: 8) {
                Benchmark.consume(Self.authorizationResponse.json)
            }
            Self.record("IETF.RFC.8628.Authorization.Response.encoded()", expected: 8) {
                Benchmark.consume(Self.authorizationResponse.encoded())
            }
            Self.record("IETF.RFC.8628.Authorization.Response.init(decoding:)", expected: 185) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`8628`.Authorization.Response(decoding: Self.authorizationBytes))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `hand counted device code`() {
            Self.record("IETF.RFC.8628.Device.Code.description", expected: 0) {
                Benchmark.consume(Self.device.description)
            }
            Self.record("IETF.RFC.8628.Device.Code.parameter(_:)", expected: 0) {
                Benchmark.consume(Self.device.parameter("device_code"))
            }
        }

        @Test
        func `hand counted user code`() {
            Self.record("IETF.RFC.8628.User.Code.init(drawing:)", expected: 8) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try IETF.RFC.`8628`.User.Code(drawing: Self.drawn))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.8628.User.Code.normalized", expected: 0) {
                Benchmark.consume(Self.user.normalized)
            }
            Self.record("IETF.RFC.8628.User.Code.matches(_:)", expected: 0) {
                Benchmark.consume(Self.user.matches("wdjb mjht"))
            }
            Self.record("IETF.RFC.8628.User.Code.description", expected: 0) {
                Benchmark.consume(Self.user.description)
            }
        }

        @Test
        func `hand counted token error code`() {
            Self.record("IETF.RFC.8628.Token.Error.Code.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`8628`.Token.Error.Code(Self.tokenError))
            }
            Self.record("IETF.RFC.8628.Token.Error.Code.interval(after:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`8628`.Token.Error.Code.slowDown.interval(after: .seconds(5)))
            }
        }
    }
#endif
