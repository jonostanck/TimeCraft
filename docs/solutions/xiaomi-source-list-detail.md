# Xiaomi source-list detail formats

Phone probe 0.7 reported an unsupported device-list response after an HTTP
response was received. The actual body was not captured, so its root cause is
not established. Comparing the implementation with MIT-licensed huami-token
commit `1b32658519d1f35cd3c4345bb9ced3ba6881bb56` exposed a real mismatch:
that client accepts `detail` as either an object or a JSON-encoded string and
uses the source-level MAC if the detail has none. Our earlier parser accepted
only an object and threw on strings.

Probe 0.8 handles both representations and keeps strict unique MAC matching,
refusing conflicting addresses and duplicate matches. It also accepts a
JSON-quoted Base64 response body, a format handled by AstroBox's service client.
Tests cover both formats and ensure diagnostic output never prints response
values. The fixed request vector was independently checked against
`huami_token.mi_crypto.mi_encrypt_params` from the MIT project. Whether either
compatibility fix resolves the owner's real response remains unverified.
