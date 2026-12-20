# ietf-rfc-8628

Use this package when a device without a good browser or keyboard, such as a command line, signs a person in with the OAuth 2.0 device authorization grant, or when a server reads that grant's messages. The client posts an `IETF.RFC.`8628`.Authorization.Request` to the device authorization endpoint and reads the `IETF.RFC.`8628`.Authorization.Response`: a device code, a user code, an address and a lifetime. It shows the user code and the address to the person, then polls the token endpoint with an `IETF.RFC.`8628`.Token.Request` until the token response of ietf-rfc-6749 arrives or a final `IETF.RFC.`8628`.Token.Error.Code` does. A server makes a user code with `IETF.RFC.`8628`.User.Code(drawing:)` from random bytes you supply and finds it again with `matches(_:)`. Malformed input throws `IETF.RFC.`6749`.Error`. The package has no random source of its own and makes no HTTP requests.

## Laws

- The authorization request writes `client_id` and then `scope`, each only when given, before the other `extensions` (section 3.1).
- The authorization response always writes `device_code`, `user_code`, `verification_uri`, `expires_in` and `interval`, and `verification_uri_complete` when given (section 3.2). A response read without `interval` polls every 5 seconds. `expires_in` must be a whole number of seconds above zero, `interval` a whole number of seconds not below zero; other values are refused as `invalidParameter`, and a missing `expires_in` as `missingParameter`.
- The token request writes `grant_type` as `urn:ietf:params:oauth:grant-type:device_code`, then `device_code`, then `client_id` when given, before the other `extensions` (section 3.4). Reading a token request with another `grant_type` is refused as `invalidParameter`.
- The four error codes of section 3.5 are `authorization_pending`, `slow_down`, `access_denied` and `expired_token`. `access_denied` and `expired_token` are final; after `slow_down` the client adds 5 seconds to its interval for every later request.
- A device code and a user code are non-empty VSCHAR text.
- `User.Code(drawing:)` draws 8 letters from the base-20 set `BCDFGHJKLMNPQRSTVWXZ` of section 6.1 and shows them in two halves joined by `-`, such as `WDJB-MJHT`. It skips each byte of 240 or more, so every letter is equally likely, and refuses fewer than 8 usable bytes.
- `matches(_:)` compares an entered code with the code in its `normalized` form: ASCII letters in upper case and digits, with every other character left out (section 6.1).
- A parameter that appears twice is refused as `repeatedParameter`, and so is an extension that uses a name the request writes itself.
- Writing a request or a response and reading it back gives an equal value.
