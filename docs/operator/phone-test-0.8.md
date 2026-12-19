# Phone test 0.8 — device-list response diagnostics

On 0.7, the owner reported a paired Band 10 and a failure at
`odpowiedź listy opasek; błąd: nieobsługiwana odpowiedź`. The transport returned,
but that message does not distinguish decryption, server errors or response
structure. No actual response body or account credentials were captured. The
MIT-licensed `huami-token` implementation also accepts a JSON string in each
device's `detail`, and AstroBox accepts a quoted encrypted body; 0.7 did neither.
Version 0.8 accepts these formats, but the cause on the owner's phone is not yet
confirmed.

Install `dist/TimeCraft_Phone_Test_0.8.apk` over the previous debug build, repeat
the Xiaomi account login and press Continue. If it fails, report only the line
starting `Nie udało się pobrać klucza. Etap:`. Version 0.8 uses fixed categories
and may display a bounded numeric server status; it never includes response
text, account IDs, device addresses, keys, cookies or full URLs in that line.

This contains a compatibility fix and diagnostic instrumentation, not a confirmed
end-to-end fix. Do not send passwords,
verification codes, device keys or screenshots containing them. Do not reset or
unbind the band. Unit tests use synthetic responses and do not verify Xiaomi or
the physical device.
