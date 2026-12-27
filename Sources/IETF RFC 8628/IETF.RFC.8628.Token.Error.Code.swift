public import IETF_RFC_6749

extension IETF.RFC.`8628`.Token.Error {

    @frozen public enum Code: String, Hashable, CaseIterable {

        case authorizationPending = "authorization_pending"

        case slowDown = "slow_down"

        case accessDenied = "access_denied"

        case expiredToken = "expired_token"
    }
}

extension IETF.RFC.`8628`.Token.Error.Code {

    public init?(_ error: IETF.RFC.`6749`.Token.Error) {
        self.init(rawValue: error.code.rawValue)
    }

    public func error(description: String? = nil) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Token.Error {
        try IETF.RFC.`6749`.Token.Error(
            code: IETF.RFC.`6749`.Token.Error.Code(rawValue),
            description: description
        )
    }

    public var isFinal: Bool {
        switch self {
        case .authorizationPending, .slowDown: false
        case .accessDenied, .expiredToken: true
        }
    }

    public static let slowing: Duration = .seconds(5)

    public func interval(after interval: Duration) -> Duration? {
        guard self == .slowDown else { return interval }
        let (attoseconds, overflow) = interval.attoseconds.addingReportingOverflow(Self.slowing.attoseconds)
        return overflow ? nil : Duration(attoseconds: attoseconds)
    }
}
