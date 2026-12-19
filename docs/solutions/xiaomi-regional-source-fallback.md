# Xiaomi source-list fallback after phone test 0.16

The owner's 0.16 message `odpowiedź listy opasek; brak listy opasek` implies
that the app decrypted an object, read numeric `code: 0`, and found an object in
`result`, but `result.list` was absent, null, or not an array. This is not the
same as an empty array, and it does not prove that the account is wrong, that
the watch is absent from Xiaomi, or which response shape actually occurred.
The response itself was not retained. The existing synthetic missing-list
fixture reproduces the error category, not the owner's unknown response.

The original client follows the `huami-token` base health endpoint and sends
`region_tag`. Its CLI treats missing/null lists as no sources. The independently
reviewed `ha_miband` client uses the chosen regional health hostname, a distinct
per-parameter RC4 request form, and moves on when a list is missing or null.
Its published use is for broadcast `beaconkey`, not proof that its endpoint
returns the Band 10 wearable `auth_key` on this account or firmware.

Phone test 0.17 makes at most one extra source-list request to the selected
regional Xiaomi hostname, only when the base response has a missing or null
list. It reuses the authenticated session and generates a new nonce; it does
not log in again or probe every region. Unlike the upstream query-string form, this implementation puts encrypted
parameters and session security in the HTTPS POST body to avoid exposing them in
URLs. Whether the regional endpoint accepts this transport remains unverified.
Other server errors and malformed list
types do not trigger this fallback. Only a unique exact MAC and a 32-hex-digit
`auth_key` are accepted; a beacon key is not treated as an auth key. If the
regional response also lacks the list, only a fixed structural label (`brak`
or `null`) is shown. No account IDs, response values, cookies or keys are logged.

The regional wire format was adapted from `ha_miband` at commit
`01766976fe82d9149e5dc65061b952575185fb41` (Apache-2.0), which itself credits
Piotr Machowski's MIT-licensed Xiaomi-cloud-tokens-extractor. Both notices are
bundled in Android assets. The base format remains attributed to MIT-licensed
`huami-token` commit `1b32658519d1f35cd3c4345bb9ced3ba6881bb56`.

The fallback and vectors use synthetic data only. It is an evidence-based
compatibility experiment, not a confirmed fix or proof that Xiaomi returns the
watch key. No account, external login, or physical band was used for these tests.
