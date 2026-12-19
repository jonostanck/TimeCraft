# Phone test 0.6 — Xiaomi login diagnostics

This debug-signed APK adds a visible status line to the Xiaomi login screen. It
reports whether the page finished loading, the account session cookies are
present (names only), a main-frame HTTP/network/TLS error, or whether the app
blocked a main-frame navigation. It does not display URLs, cookie values, the
verification code, the password, account identifiers, or the band key.

Install over 0.5 and retry the same account verification. If the screen goes
black, note whether the status line and the bottom Continue button remain
visible, and share only the status text and any numeric HTTP/network error code.
Do not share screenshots containing account details, verification codes, keys,
URLs, or cookies. Do not reset or unbind the band.

This is diagnostic instrumentation, not a confirmed fix. Android WebView or
the server may still retain site data if the process is killed before cleanup;
this build is not ready for public release.
