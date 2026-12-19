# Phone test 0.17

Install the debug APK over the previous TimeCraft phone build to preserve the local login-attempt history. The app allows up to five started login attempts in a rolling 24-hour window; cancelled attempts count too. Xiaomi may impose its own independent limits.

Select the paired band and the Mi Fitness region used by the account. Start one Xiaomi login. If the first successful source-list response has no `list` field or has a null `list`, the app makes one additional source-list request to the selected regional server in the same authenticated session. It does not sign in again or scan other regions. Other errors and unexpected list types do not trigger this fallback.

If retrieval fails, report the displayed stage, error and, if present, the fixed `pole list: brak` or `pole list: null` category. Do not share passwords, session tokens, keys or raw server responses.

This is an experimental compatibility check. It uses synthetic tests; the regional request's POST-body transport and successful Band 10 key retrieval have not been verified against a real Xiaomi account or device. A 0.16 `brak listy opasek` message alone does not establish whether the response qualifies for the fallback.
