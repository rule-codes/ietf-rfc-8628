# ietf-rfc-8628

An independent implementation of IETF RFC 8628. Not affiliated with, endorsed by or certified by the IETF.

Use this package when a command line or another device signs a person in with the OAuth 2.0 device authorization grant, or when a server reads that grant's messages.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8628", branch: "main")`
- `.product(name: "IETF RFC 8628", package: "ietf-rfc-8628")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 8628` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_8628

- `IETF.RFC.8628` (enum)
- `IETF.RFC.8628.Authorization` (enum)
- `IETF.RFC.8628.Authorization.Request` (struct)
- `IETF.RFC.8628.Authorization.Response` (struct)
- `IETF.RFC.8628.Device` (enum)
- `IETF.RFC.8628.Device.Code` (struct)
- `IETF.RFC.8628.Token` (enum)
- `IETF.RFC.8628.Token.Error` (enum)
- `IETF.RFC.8628.Token.Error.Code` (enum)
- `IETF.RFC.8628.Token.Request` (struct)
- `IETF.RFC.8628.User` (enum)
- `IETF.RFC.8628.User.Code` (struct)
