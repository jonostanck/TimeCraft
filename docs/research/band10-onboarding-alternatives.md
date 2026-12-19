# Band 10 onboarding alternatives

Research date: 2026-12-17. This is a source review, not a test on the owner's band. “Band 10” below means the regular Xiaomi Smart Band 10, not the 10 Pro or another generation.

## Best fit for TimeCraft

The shortest plausible path for an already-owned, cloud-bound band is an Android app that performs
Xiaomi account login, identifies the matching device, retrieves its key and uses direct SPP to install
the bundled face and companion app. No manual key entry or log export would be needed. This combines
separate implementations; **the complete path is not yet demonstrated in TimeCraft or on the owner's
firmware**. For a brand-new band, this cloud path does not create the initial binding: the separate local
bind is still an experiment. Do not promise that a new band needs neither Mi Fitness nor an account.

### A concrete Android WebView example

[Watch Companion](https://github.com/small2cats/watch-companion), GPL-3.0, commit
`4e4a86bab016f219a431b85f056348d7d9209e4d`, contains a previously missed Kotlin implementation of
the proposed Xiaomi page flow. Its [XiaomiLoginActivity](https://github.com/small2cats/watch-companion/blob/4e4a86bab016f219a431b85f056348d7d9209e4d/app/src/main/java/dev/alizard/watchcompanion/ui/xiaomi/XiaomiLoginActivity.kt)
opens `account.xiaomi.com` with `sid=miothealth`, reads `userId` and `passToken` from WebView cookies,
and returns them. Its [XiaomiAuthManager](https://github.com/small2cats/watch-companion/blob/4e4a86bab016f219a431b85f056348d7d9209e4d/app/src/main/java/dev/alizard/watchcompanion/data/xiaomi/XiaomiAuthManager.kt)
replays `serviceLogin`, reads `ssecurity`/`nonce`/`location`, computes `clientSign` and obtains
`serviceToken` from the STS response. This is **an implementation of the flow**, not evidence that it
currently succeeds for the owner's account, 2FA, region, Band 10 key or firmware. Its README describes
using a separate Gadgetbridge installation for the connection and face installation.

Its [device repository](https://github.com/small2cats/watch-companion/blob/4e4a86bab016f219a431b85f056348d7d9209e4d/app/src/main/java/dev/alizard/watchcompanion/data/xiaomi/XiaomiDeviceRepository.kt)
tries `healthapp/device/deviceinfo` and `app/v1/eco/api_proxy` and parses multiple nested formats and
key names. These are useful **candidate fallback shapes**, not proof that each returns the Band 10
Bluetooth authentication key. In particular TimeCraft's `CloudDevices` currently accepts only one
`detail.mac`/`detail.auth_key` shape and exact MAC: test real, redacted response structure and matching
against SPP before relying on it; handle empty, paginated and ambiguous results without guessing.

Do not copy the WebView implementation blindly: the inspected auth manager uses ordinary private
SharedPreferences for account tokens, constructs cookies across redirects without a strict destination
allowlist, and its login activity enables WebView debugging in debuggable builds and logs console
messages. TimeCraft should constrain navigation and each credential-bearing redirect, avoid credential
or page logging, fail closed on TLS, and encrypt retained secrets with Android Keystore. GPL-3.0 applies
if code is reused; consult licensing before incorporating it. Source inspection only; no real account
was accessed.

### Other implementations compared

| Project | Onboarding and installation | Relevance / limitation |
|---|---|---|
| [AstroBox NG](https://github.com/AstralSightStudios/AstroBox-NG) and [account module](https://github.com/AstralSightStudios/AstroBox-NG-Module-Account) | Implements Xiaomi account login and installer; [connection documentation](https://abdocs.lladlam.top/en/docs/astrobox/connect) lists Band 10 and account sync. | Closest existing end-to-end UX. Account module is AGPL-3.0. [A reported 10 Pro issue](https://github.com/AstralSightStudios/AstroBox-Public/issues/96) shows 2FA succeeding but device discovery failing for a regional account; not a regular Band 10 confirmation. TimeCraft cannot require AstroBox. |
| [OpenMemeBand](https://github.com/TouchTechClub/openmemeband) | Direct Android SPP, installation and two-way app messages; initial setup asks for Mi Fitness log export. | MIT, regular Band 10 tested by its author; strongest reusable transport/installer basis, but no cloud login or proven initial bind. |
| [minstall](https://github.com/HyperionD/minstall), commit `56f74ec801e5b1674d0f45ef49333f5cba9d985d` | Android/Linux installer for `.face`/`.rpk`, initial key from Mi Fitness exported logs or clipboard. | MIT, narrowly scoped installer, Android Keystore for remembered key; tested target is **Band 10 Pro**, not evidence for regular Band 10. README also states a personal/research-use disclaimer: check with the author before commercial reliance. |
| [Notify](https://www.mibandnotify.com/xiaomi-mi-band/) | Third-party app advertises its own connection and optional developer SDK. | Account sync without log export is a useful feasibility signal, but Notify is proprietary and the owner rejected making it a dependency. Its [terms](https://mibandnotify.com/terms.html) require separate review. |
| [Gadgetbridge](https://gadgetbridge.org/gadgets/wearables/xiaomi/) | Direct connection and installation after provisioning a key. | AGPL; its documented setup still depends on initial vendor pairing/key retrieval. |

The [AstroBox core local-bind implementation](https://github.com/AstralSightStudios/AstroBox-NG-Module-Core/blob/a7cf2f58dd184d1c7d37f92b101c2e9e53c6ff69/src/device/xiaomi/components/bind.rs)
implements `APP_LOCAL` and explicitly rejects devices requiring server PSK. It is not proof that a fresh
regular Band 10 on fw 3.2.8 offers or completes that mode. Investigate with a separate unowned band;
never reset the owner's band to obtain this evidence.

## Practical next tests

1. Implement a narrowly scoped experimental account-page flow without any log export or plaintext
   credential storage. Prove successful account session and refresh, including 2FA, without recording
   cookies, URLs containing tickets, response bodies, user ID, MAC or keys in logs.
2. Confirm which response fields represent the actual 16-byte Bluetooth key and the right band; with the
   owner's already-bound band, test auth and read-only battery/list operations before installation.
3. Use OpenMemeBand's documented upload and interconnect flows for face and RPK installation, with an
   explicit post-install check. Verify backup/restore separately; installation alone does not prove it.
4. On a separate never-bound unit, inspect the offered bind mode, then prove a complete local bind and
   reconnect only when the device can safely be used for that experiment.

## Finding

No reviewed project demonstrates initial activation of a factory-reset regular Band 10 without Xiaomi account/server pairing. This is a finding about the available evidence, not proof that such an implementation is impossible. [Gadgetbridge's Band 10 entry](https://gadgetbridge.org/gadgets/wearables/xiaomi/) marks the device mostly supported and requires a Xiaomi token; its [server-pairing guide](https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/) says Mi Fitness initial pairing is required and keys cannot currently be generated locally. [Freeband](https://github.com/cobanov/freeband) explicitly says brand-new pairing without Mi Fitness is not yet possible. Bluetooth pairing and subsequent independent authenticated communication should not be confused with initial activation.

## Independent implementations and evidence

- [Gadgetbridge](https://gadgetbridge.org/gadgets/wearables/xiaomi/) supports Band 10 after obtaining the key; its own documentation lists initial vendor pairing as a prerequisite. [Pairing guide](https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/) describes key retrieval options. Project license: [AGPL-3.0-or-later](https://codeberg.org/Freeyourgadget/Gadgetbridge/src/branch/master/LICENSE). The source documents device support but does not establish compatibility with every firmware version.
- [Freeband](https://github.com/cobanov/freeband) claims real Band 10 operation on iOS, extracts the existing Mi Fitness key from the local iOS Files folder and uses it for an independent connection. It explicitly requires initial Mi Fitness pairing and cautions that unpairing or factory reset changes the key. Its repository declares MIT. The README does not identify a regular Band 10 firmware version for its reported test, so applicability to the owner's firmware is unverified.
- [xiaomi-band-ios-export](https://github.com/artyomxx/xiaomi-band-ios-export) reports testing a regular Band 10 and extracts `encryptKey` from an already populated Mi Fitness iOS sandbox; it does not perform pairing. No license was identified in GitHub repository metadata; check the repository and obtain permission before reuse. No tested firmware version is stated in its README.
- [Tatum Robotics' Band 10 project](https://github.com/TatumRobotics/astrobox_miband_watch) describes authenticating with an existing key and using Bluetooth Classic SPP; its setup obtains the key from Mi Fitness. It gives a regular Band 10 example, but no verified firmware version in the README. GitHub repository metadata reports no license; do not assume reuse rights.

## Cloud and local key retrieval

[Gadgetbridge's pairing guide](https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/) describes both server and app-data extraction after the official bind. [Xiaomi Cloud Tokens Extractor](https://github.com/PiotrMachowski/Xiaomi-cloud-tokens-extractor) is an MIT-licensed independent cloud-device token tool, but its existence alone does not establish that the account's regular Band 10 wearable authentication key is returned or accepted on the owner's firmware. Do not equate an arbitrary Mi Home device token with a wearable auth key without device-specific evidence. The [Band Face Pack installation guide](https://github.com/hassan-xsf/band-face-pack/blob/main/INSTALL.md) recommends that extractor and gives a Band 10 **Pro** example; this is not a demonstrated regular Band 10 firmware result.

The local iOS cache routes above avoid supplying credentials to an additional cloud service, but still depend on prior official activation. Auth keys, account tokens, logs and app backups are sensitive; do not commit or share them. No account login, cloud request, device reset, pairing, or firmware test was performed during this research.

## Next evidence needed

Record the exact model and firmware, then verify any proposed extraction against an already-paired regular Band 10 and test authentication without disclosing the key. A claim of account-free initial binding needs a reproducible fresh/reset Band 10 activation with firmware version and independent evidence of successful subsequent authenticated operation. A reset or unbind may invalidate an existing key, so do not perform one merely to explore this question without the owner's authorization.
