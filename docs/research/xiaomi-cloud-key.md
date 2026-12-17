# Fetching the Band 10 auth key from the Xiaomi cloud (2026-12-17)

Question: how does our own Android parent app (Kotlin, minSdk 29) obtain a **Xiaomi Smart
Band 10's 16-byte Bluetooth auth key** — the value Mi Fitness stores per paired device, which
`band10-bt-protocol.md` §2 feeds into `AUTH LOGIN` — from the Xiaomi cloud after the parent logs
into *their* Xiaomi account? The band stays paired with Mi Fitness; we never unpair or reset it.

Legend: **[V]** verified in a named source I read · **[I]** inference · **[?]** unknown. Nothing here
was tested against Xiaomi's servers; I contacted no server and used no account.

Sources (read-only; only *facts* reproduced in our own words, no code copied):
- **HT** = `huami-token` (argrento), Codeberg, **MIT** — has a real Mi Fitness login + device-key
  path (`huami_token/xiaomi.py`, `mi_crypto.py`, `models.py`, `constants.py`). Cloned to
  `tmp/ref/huami-token/`.
- **AB** = AstroBox-NG-Module-Account (`src/xiaomi.rs`), **AGPL-3.0** — a second, independent
  implementation of the same flow incl. 2FA/WebView and region inference. `tmp/ref/AstroBox-NG-Module-Account/`.
- **GB** = Gadgetbridge wiki *Huami/Xiaomi server pairing*; **PM** = PiotrMachowski/Xiaomi-cloud-tokens-extractor.
- **Vectors** = `tools/cloud_vectors.py` in this repo (stdlib Python; run it to reproduce every value below).

---

## 0. Verdict

Two independent open projects (HT, AB) implement the **same** three-step Xiaomi account login against
service id **`miothealth`**, then one **encrypted POST** that returns the bound wearables with the
16-byte key in `detail.auth_key`. HT is **MIT**, so its facts are safe to reuse; AB (AGPL) only
corroborates. The signing is RC4-drop1024 + SHA-1, reproduced byte-for-byte in `tools/cloud_vectors.py`.

**Recommended login:** a Xiaomi **WebView / Custom Tab** of `account.xiaomi.com` so the parent types
the password only on Xiaomi's own page; we capture the resulting cookies/redirect (§1.4). A
username+password POST (§1.2) is simpler to code and is what HT/AB do, but it puts the password through
our app and breaks whenever 2FA triggers — so make the WebView the primary path and the direct POST a fallback.

---

## 1. Login (get `userId`, `ssecurity`, `serviceToken`, `cUserId`)

Service id **`sid = miothealth`** for Mi Fitness / wearables. `[V HT][V AB]` (`passportapi` is only
used for the profile/coreInfo call. `[V AB]`)

### 1.1 Step 1 — `GET https://account.xiaomi.com/pass/serviceLogin` `[V HT][V AB]`
Query `sid=miothealth&_json=true&_locale=en_US`; cookies `userId=<email/account>`, `deviceId=<id>`
(HT uses `deviceId = "an_" + md5(username)`; AB a random 6-char id). The JSON body is prefixed with the
literal `&&&START&&&` which must be stripped. `[V HT][V AB]` It returns `_sign`, `qs`, `callback`.
If it returns an authenticated session already (no `_sign`), skip step 2. `[V AB]`

### 1.2 Step 2 — `POST https://account.xiaomi.com/pass/serviceLoginAuth2` `[V HT][V AB]`
Form fields: `user`, `hash = MD5(password).hex().upper()`, `_sign`, `qs`, `callback`, `sid=miothealth`,
`_json=true` (AB pins `callback=https://sts-hlth.io.mi.com/healthapp/sts`,
`qs=%3Fsid%3Dmiothealth%26_json%3Dtrue`). `[V AB]` On success `code=0` and the body carries
`ssecurity`, `nonce`, `userId`, `cUserId`, `location`, `psecurity`, `securityStatus`,
and (when extra verification is needed) `notificationUrl`. `[V HT][V AB]` Some of these may instead
arrive as response **headers** (`passToken`, `cUserId`, `userId`) or in an `Extension-Pragma` JSON
(`ssecurity`, `psecurity`, `nonce`) — read both. `[V AB]` Vector: `MD5("hunter2").upper() =
2AB96390C7DBE3439DE74D0C9B0B1767`. `[V Vectors]`

### 1.3 Step 3 — follow `location` to mint `serviceToken` `[V HT][V AB]`
Append `&clientSign=<urlenc>` where `clientSign = base64(SHA1("nonce=<nonce>&<ssecurity>"))`. `[V HT]`
`GET` it; the response **Set-Cookie / headers** carry `serviceToken` (sometimes `<sid>_serviceToken`)
and may refresh `userId`/`cUserId`. `[V HT][V AB]` Vector: `clientSign(1234567890, ssecurity0..15) =
pMkGr1LYMffzqBI8/aqPbd9+1ag=`. `[V Vectors]`
`passToken` from step 2 is long-lived and lets us re-mint `serviceToken` later without a new password
(`refresh_mi_account_token`: replay serviceLogin with `userId/passToken/deviceId` cookies → STS). `[V AB]`

### 1.4 2-factor / captcha / "verify in browser" — the WebView route (preferred) `[V AB]`
When step 2 returns a non-zero `securityStatus` and a **`notificationUrl`**, that URL is Xiaomi's own
verification page (SMS/email/authenticator/captcha). Open it in an Android **WebView/Custom Tab**; the
parent completes it on `account.xiaomi.com`. On success Xiaomi redirects to the **STS callback**
(`https://sts-hlth.io.mi.com/healthapp/sts`, or a regional `*.hlth.io.mi.com/.../sts` host — match
with "host ends `.io.mi.com` and contains `sts`/`hlth` and path has `/sts`"). `[V AB]` That STS response's
headers carry **`serviceToken`** (+ `userId`, `passportsecurity_ph`/`_slh`); combined with `ssecurity`
and `cUserId` from step 2 you have a full session — AB's `complete_2fa_login_with_sts_url`. `[V AB]`
Password-only-on-Xiaomi's-page is therefore **feasible**: host the whole flow in a WebView, let the
parent type the password into Xiaomi's form, intercept the redirect to `.../healthapp/sts`
(`shouldOverrideUrlLoading`) and read `serviceToken` + the WebView cookies (`passToken`, `userId`,
`cUserId`, `deviceId`) via `CookieManager`; derive `ssecurity` by one scripted `serviceLogin` replay
with those cookies (AB's `fetch_2fa_session_with_cookie`). `[I, built from V pieces]` QR login on a
second device is **[?]** — not seen in either project. `cUserId`/`passToken` live under `.xiaomi.com`,
`serviceToken` under the STS host — read cookies for both domains. `[V AB]`

---

## 2. The key API (one paragraph)

`POST https://hlth.io.mi.com/app/v1/source/get_source_list` with encrypted form body
`data = {"page_size":50,"status":1}` (status **1** = bound wearables carrying the key; 2 = phones/apps).
`[V HT]` It returns (after RC4 decryption) `result.list[]`, each `{name, model, detail{…}}` where
**`detail.auth_key`** is the 16-byte key as 32 hex chars, alongside `detail.mac` (and, per AB's struct,
`detail.encrypt_key`, `detail.token`, `detail.beaconkey`, `detail.irq_key`, `detail.sn`, `detail.fw_ver`).
`[V HT][V AB]` (HT's simpler `models.Device` also reads `macAddress` + `additionalInfo.auth_key` for the
status-2 shape. `[V HT]`) Signing (`mi_crypto.py`, re-derived in `tools/cloud_vectors.py`):
`nonce = base64(8 random bytes ‖ int32_be(unixMillis/60000))`;
`signedNonce = base64(SHA256(b64dec(ssecurity) ‖ b64dec(nonce)))` (this is both the RC4 key and the HMAC key);
`rc4_hash__ = base64(SHA1("POST&<path>&<k=v ASCII-sorted>&<signedNonce>"))` over the **plaintext** params;
add `rc4_hash__`, then **RC4-drop1024**-encrypt every param value (one cipher, keys consumed ASCII-sorted,
each value base64'd); `signature = base64(SHA1(...))` recomputed over the **encrypted** params; append
`signature` and `_nonce`. The signing path strips the service `pathPrefix` (empty for this endpoint, so
path = `/app/v1/source/get_source_list`). `[V HT]` Headers: `region_tag: <region>`,
`User-Agent: Android-12-9.8.348i-google-Pixel 4`, `Accept-Encoding: gzip`; cookies `cUserId`,
`serviceToken`, `locale=en_us`. `[V HT]` AB adds `HandleParams: true` and `sdkVersion` cookie. `[V AB]`
The **response body** is base64 of RC4-drop1024 ciphertext under the same `signedNonce`. `[V HT]`
**Region:** the device list lives on the **base** host `hlth.io.mi.com`; regional calls use
`<region>.hlth.io.mi.com` (`sg/de/ru/us/i2`, `cn` = bare host). Infer region from the account's
`coreInfo.region` (ISO country → region map). `[V HT][V AB]`
Worked vector (fixed ssecurity=00..0f, nonce `oKGio6SlpqcBmU6A`): `signedNonce =
37dA60xtZ4KP0smNvnI/+M+EySwREJ229BJKOFgeNAc=`, `data` ciphertext `gzVVDK/FD5BLM+1bapSsN4JFVsdn8oRQPvBu`,
`rc4_hash__ = xCX8L4025huHhDtRy8TA3eduFLw=`, `signature = QP13fuCnnxSon86KT8a2NnJlGfA=`; a sample
response decrypts back to `detail.auth_key = 000102030405060708090a0b0c0d0e0f`. `[V Vectors]`

---

## 3. Projects that do this today (2026)

| Project | License | Scope | Status |
|---|---|---|---|
| **huami-token** (argrento, Codeberg) | **MIT** | Explicit `xiaomi` subcommand: `miothealth` login + `get_source_list` → `detail.auth_key`. Commit "add Xiaomi Mi Fitness login and device key retrieval" 2026-02-24. | Current; the cleanest reusable reference. `[V]` |
| **AstroBox-NG-Module-Account** | AGPL-3.0 | Same flow + 2FA/WebView STS, region inference, token refresh, watchface APIs. | Current; app shell closed-source. Facts only (AGPL). `[V]` |
| **PiotrMachowski/Xiaomi-cloud-tokens-extractor** | MIT | The widely-used extractor; retrieves BLE `encrypt_key` for associated devices. Mi-Home-centric; wearable field naming differs. | GB links to it; verify it still covers Mi Fitness wearables. `[V GB]` / `[?]` band-10 coverage |
| **Gadgetbridge** (wiki) | AGPL-3.0 | Does **not** log in itself; points users at the extractor or Mi Fitness logs. Key field may be `encrypt_key`/`token`/`authKey`/`huamiAuthKey`. | Current. `[V GB]` |

**Breakage reports:** SSL-pinning on Mi Fitness defeats passive traffic capture, pushing everyone to the
account-login route (2026 write-ups). `[V web]` 2FA is the main break point — a login that returns
`notificationUrl`/null `ssecurity` and is parsed as a plain success throws **"invalid type: null"**
(the error our owner saw in AstroBox); handle the 2FA branch explicitly. `[I, matches AB code]`

---

## 4. Risks

- **ToS / account:** asking a parent for Xiaomi credentials and driving an undocumented endpoint is not
  Xiaomi-authorised; Notify ships commercially doing this, but **legal review is required before launch**
  (same conclusion as `phone-backup-routes.md` §6). The WebView route (password only on Xiaomi's page)
  is the least bad posture. `[V]/[?]`
- **Account lock:** repeated failed `serviceLoginAuth2` (wrong hash, missed 2FA, hammering) can trigger
  Xiaomi risk-control/captcha and temporary lockout. Back off on non-zero `code`, never retry a password
  blindly, cache `passToken` and refresh `serviceToken` instead of re-logging in. `[I]`
- **Key changes:** unpairing in Mi Fitness or a hard reset invalidates the key (and a reset changes the
  MAC), so the app must detect `AUTH LOGIN` failure and re-fetch. Advise *uninstall*, not *unpair*. `[V GB]`
- **Region mismatch:** calling the wrong `*.hlth.io.mi.com` returns an empty/err list; derive region
  from `coreInfo.region`, and remember the list endpoint is the **base** host. `[V HT]`
- **Rate limits / fragility:** undocumented signing can change without notice; pin nothing we can't
  re-derive, log the server `code`/`message`, and keep the local-pairing fallback (`band10-bt-protocol.md`
  §3) for parents who decline the login. `[I]`
