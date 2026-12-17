# Band 10 Bluetooth protocol — implementation spec (miwear)

Target: **Xiaomi Smart Band 10**, Vela, firmware **3.2.8** (owner's band; the
reverse-engineered firmware dump analysed here is 3.2.1 of the same `o66`
model — treat FSM/string facts as "this model family", version-confirm on the
owner's band). Goal: let **our own Android app** talk directly to the band to
install our watchface and back up / restore the game save, with no Mi Fitness
and no Xiaomi account. This document is written so an implementer who has
never read a third-party project can build from it alone.

**Evidence tags on every claim**

- `[V]` verified — read in a named source (file/function) or computed here.
- `[I]` inferred — deduced from surrounding facts, not seen directly.
- `[?]` unknown — needs an on-band experiment (see §7).

**Sources referenced** (read-only, AGPL/other — only *facts* reproduced, in our
own words; no code copied):

- **GB** = Gadgetbridge (`…/service/devices/xiaomi/…`).
- **AB** = AstroBox-NG (`src/device/xiaomi/…`), protos in AstroBox-NG-Module-Pb.
- **ctl** = miwear-ctl (Redmi Watch 5 Android client).
- **band** = miwear-band (Band 9/10 RFCOMM client, C).
- **FINDINGS** = miwear-ble-protocol `docs/FINDINGS-3.59.1.md` (decompile notes
  of the official Xiaomi Health 3.59.1 app).
- **Bridge** = MiWearBridge (LSPosed interconnect notes).
- **fw** = reverse-engineered **o66** (Band 10) firmware strings/FSM names
  (miwear-o66gl-firmware-re). These are *strings and finite-state-machine
  names only* — strong evidence of what the band implements, not line-level
  logic.
- **Vectors** = `tools/bt_vectors.py` in this repo (run it to reproduce every
  hex value quoted below; `cryptography` is in `.venv`).

Everything here is for **interoperability on the owner's own band**. Nothing in
this document uses factory mode, firmware flashing, exploits or factory reset.

---

## 0. The stack in one picture

```
Android app
  │  BR/EDR SPP  (RFCOMM; UUID 00001101-…)     ← Band 10 uses this  [V]
  │  (BLE GATT service FE95 is the alternative path, see §1.2)
  ▼
L1 / SAR  "A5 A5" framing, seq/ack window, CRC-16/ARC        (§1.4)
  ▼
L2        channel u8 | opcode u8 | data                      (§1.6)
  ▼
PB        protobuf WearPacket { type, id, oneof payload }    (§4)
          — AES-128-CTR encrypted once the session is up     (§2.4)
```

The firmware's own layer names confirm this exactly: `SAR V2`, `SAR V2 TRANS`
(`L2 received channel: PB / MASS / OTA / NETWORK / LYRA`), `miwear-auth`,
`AUTH LOGIN`, `AUTH LOCAL BIND`, `AUTH PSK BIND`, `MASS DL/UL`. `[V fw]`

---

## 1. Transport

### 1.1 GATT vs SPP — what Band 10 actually uses

- **Band 10 connects over BR/EDR Classic SPP (RFCOMM), not BLE GATT, for the
  data protocol.** `[V GB]` GB's `MiBand10Coordinator` returns
  `getConnectionType() = BT_CLASSIC`, device-name regex
  `^Xiaomi Smart Band 10 [0-9A-F]{4}$`, bonding style REQUIRE_KEY, screen
  212×520. (Band 10 Pro likewise, name `… Pro XXXX`.) miwear-band (Band 9/10)
  and ctl (Redmi Watch 5) both open RFCOMM. `[V band][V ctl]`
- AstroBox uses **SPP by default on Android**, BLE only on iOS. `[V AB]` So for
  our Android parent app: **use SPP.**
- SPP service UUID `00001101-0000-1000-8000-00805F9B34FB`. `[V ctl]` Discover
  the RFCOMM channel over SDP; if SDP fails, miwear-band probes channels with
  preferred order `{1, 5}` then 1..30. `[V band]` AstroBox's emulator publishes
  fallback channels `[5, 1]`. `[V AB]`
- SPP is **exclusive / single-connection** — see §5. `[V ctl]`

### 1.2 BLE GATT (the alternative; our app will not use it, documented for completeness)

- Service **FE95**. `[V GB]` Characteristics:
  - `0050` firmware/protocol version, 3 bytes LE. Read it **after** subscribing
    to notifications — AstroBox uses this read as a gate so pairing/encryption
    settles before protocol packets are sent. `[V AB]` A version byte starting
    `0` means legacy V1; otherwise V2 (SAR). `[V GB]`
  - Legacy V1: `0051` notify, `0052` write, `0053` activity, `0055` mass,
    `0056/0057` OTA. `[V GB]`
  - **V2: `005E` notify (band→phone), `005F` write (phone→band).** `[V GB]`
    (GB notes 005E/005F on the Mi Band 9 Active; Band 10 uses V2 too.) `[I]`
- MTU: official app requests 512; writes are split into (MTU−3)-byte chunks and
  ATT boundaries carry **no protocol meaning** (the SAR framing does). `[V FINDINGS]`

### 1.3 Advertised name / discovery / bonding

- Name `Xiaomi Smart Band 10 XXXX` (XXXX = 4 hex). `[V GB]`
- A **bonded** band stops answering BR/EDR inquiry but keeps emitting LE
  advertisements (a reconnect beacon) from its public address. `[V AB]`
- First connect requires BR/EDR SSP pairing (the band shows a confirm prompt);
  host acts NoInputNoOutput, general bonding, no MITM. `[V AB]` If the user
  declines on the band → auth status `0x05`; if the link key is missing →
  `0x06` (re-pair once). `[V AB]`

### 1.4 V2 L1 ("A5 A5") frame — exact layout

```
offset 0  : A5 A5                      magic
offset 2  : u8   flags/type            low nibble = type; bit4 = frx; bits5-7 = 0
offset 3  : u8   seq                   8-bit, wraps
offset 4  : u16 LE  len                payload length
offset 6  : u16 LE  crc16              CRC-16/ARC over PAYLOAD ONLY
offset 8  : payload[len]
```
Header is 8 bytes. `[V GB (XiaomiSppPacketV2)][V AB (layer1.rs)][V fw (SAR V2)]`

- **CRC-16/ARC**: poly `0x8005`, reflected `0xA001`, init `0x0000`,
  refin=refout=true, xorout 0; computed over the payload only; empty payload →
  `0x0000`. `[V]` **Check values (Vectors):** `crc16("")=0x0000`,
  `crc16("123456789")=0xbb3d`.
- **Types:** `0 NAK`, `1 ACK`, `2 CMD` (session config), `3 DATA`. `[V fw
  (TYPE_NAK/ACK/CMD/DATA)][V GB][V AB]`
- CMD frames use seq 0 and sit outside the sliding window. `[V AB]`

### 1.5 Session config (CMD frames: L1 START)

CMD payload = `opcode u8` + TLVs. Opcodes: `1 START_REQ`, `2 START_RSP`,
`3 STOP_REQ`, `4 STOP_RSP`. `[V AB]` TLV = `key u8 | len u16 LE | value`:

| key | meaning        | our value          | firmware log echo `[V fw]` |
|-----|----------------|--------------------|-----------------------------|
| 1   | version 1.0.0  | `01 00 00`         | `->VERSION: V%d.%d.%d`      |
| 2   | MPS            | `00 FC` (64512)    | `->MPS: %d`                 |
| 3   | TX window      | `20 00` (32)       | `->TX_WIN: %d`              |
| 4   | send timeout   | `10 27` (10000 ms) | `->SEND_TIMEOUT: %d`        |
| 5   | device type    | optional (AB only) | `->DEVICE_TYPE: %d`         |
| 6   | device name    | optional           | `->DEVICE_NAME: [%s]`       |
| 7   | OS version     | optional           | `->OS_VERSION: V%d.%d.%d`   |

**Verified on the owner's band (fw 3.2.8, our own app, 2026-12-17):** V2, no version hello needed;
START_RSP: version 3.0.65, MPS 32768, window **3**, send timeout 16000 ms. Use the band's values, not ours.

TLV order is not significant. `[V AB]` The official app does **not** send keys
5–7; AstroBox does. `[V AB/FINDINGS]`

**START_REQ frame (Vectors):**
```
a5a5 02 00 1600 1d4d  01 010300010000 02020000fc 0302002000 0402001027
```
(CRC-16 over the 22-byte payload = `0x4d1d`.) The band replies START_RSP; GB
starts auth without validating the echoed values. `[V GB]`

**Version hello before START (SPP only).** GB sends a V1 "version" packet and
waits ≤5 s: if the reply's first byte ≥ 2 it's V2, on timeout it stays V1.
`[V GB]` AstroBox skips the wait and goes straight to L1 START. `[V AB]`
miwear-ctl / miwear-band send the version request first too. `[V band]`
*Practical:* send the version request, then START_REQ; Band 10 is V2.

### 1.6 L2 layer

```
channel u8 | opcode u8 | data
```
`[V AB (layer2.rs)][V fw]`

- **Channels:** `1 PB`, `2 MASS`, `3 voice`, `4 sensor`, `5 fitness/activity`,
  `6 OTA`, `7 network`, `8 Lyra`, `9 research`, `10 multimodal`. `[V AB][V fw
  (PB/MASS/OTA/NETWORK/LYRA)]`
- **Opcodes:** `1 plain`, `2 encrypted`, `3 read`. `[V AB]`
- Usage: auth = PB plain; normal PB = encrypted (op 2); **MASS = plain (op 1)**;
  activity encrypted. `[V GB][V ctl][V AB]`
- **OTA does not use channel 6 on recent firmware** — firmware images go through
  MASS (channel 2, data-type high-nibble 2). Channel 6 exists as a constant but
  is unused. `[V FINDINGS]` *We never send firmware; noted so nobody wires
  channel 6.*

### 1.7 Seq / ACK / window rules

- Go-back-N; the band accepts DATA strictly in order; seq is 8-bit, starts at 0
  after START, wraps. `[V GB][V AB][V fw]`
- ACK is cumulative; **ACK value = next expected seq** (everything before it is
  acknowledged). `[V GB][V fw (base/seqnum)]` NAK value = the seq the band next
  expects. `[V fw ("Data package seqnum error: got %d expect %d" → NAK)]`
- **You must ACK DATA frames** or the band's window stalls and it retransmits;
  channels 7 and 10 are never ACKed, and `frx` frames are not ACKed and do not
  consume a seq. `[V AB][V ctl ("ack every DATA except ch7/ch10")]`
- Retransmit the whole window when the oldest unacked frame ages out
  (send-timeout ≈ 10 s). `[V AB][V fw (SAR_SEND_TIMEOUT, Retrans/Retrans Max)]`
- AstroBox BLE window-by-write-length: ≤200→4, ≤300→8, ≤400→12, else 16; a
  length of 0 or ≥518 is treated as 182; per-window timeout ≈
  `floor(win·2/3·1.2 + 3)` s. `[V AB]` (SPP uses the negotiated TX window = 32.)

---

## 2. Authentication with an existing 16-byte key (`AUTH LOGIN`)

Used **every connection after binding** to bring up the encrypted session from
the stored 16-byte key (`persist.miwear_token_key`). The firmware FSM is
`MIWEAR_LOGIN_FSM`: `START → WAIT_APP_VERIFY → WAIT_APP_CONFIRM`. `[V fw]`

All auth messages ride **PB channel, plain (op 1)**, as `WearPacket` protobuf:
```
WearPacket { required Type type = 1; required uint32 id = 2;
             oneof payload { Account account = 3; … ErrorCode error_code = 100; } }
Type.ACCOUNT = 1          [V AB wear.proto]
```

### 2.1 Message 1 — AppVerify (phone → band), `type=1 id=26`

`Account.field30 = AppVerify { bytes app_random=1 (16B);
string app_device_id=2 (opt); bool check_dynamic_code=3 (opt) }`. `[V AB/FINDINGS]`
- `app_device_id` is **required for Wear-OS-class devices** and is the id you
  saved at bind time; send it. `[V GB/AB]` Firmware: `AUTH LOGIN: create
  app_device_id`, and the companion id is `miwear_token_key`-scoped. `[V fw]`

### 2.2 Message 1 reply — DeviceVerify (band → phone), `type=1 id=26`

`Account.field31 = DeviceVerify { bytes device_random=1 (16B);
bytes device_sign=2 (32B) }`. `[V AB/FINDINGS]`

### 2.3 Key derivation (KDF) — HKDF-SHA256

```
IKM  = authKey (16B)
salt = app_random ‖ device_random          (app first)  [V FINDINGS/GB/fw(hkdf)]
info = "miwear-auth"                                     [V fw ("miwear-auth")]
OKM  = HKDF-SHA256(IKM, salt, info, 40):
   [0:16]  decKey   (band→phone)
   [16:32] encKey   (phone→band)
   [32:36] decNonce
   [36:40] encNonce
```
`[V GB (computeAuthStep3Hmac + split)][V FINDINGS]`

**Vector** (authKey `000102…0f`, appRandom `a0a1…af`, devRandom `d0d1…df`):
```
decKey   = 764a3d896c9b66bc434b80c92107af32
encKey   = bba10dedac90337f8de7acc645fbbbb5
decNonce = 91878c56
encNonce = e1beb702
```

### 2.4 Signatures — **SOURCES DISAGREE; test both on the band**

- **Decompiled official app** (FINDINGS, line-by-line of `WearAuthV2`): the HKDF
  salt is `app_random‖device_random`, but **both** signatures are HMAC over
  `device_random ‖ app_random ‖ oob` (device first; oob appended, omitted when
  empty). `device_sign = HMAC(decKey, dev‖app‖oob)`,
  `app_sign = HMAC(encKey, dev‖app‖oob)`. `[V FINDINGS]`
- **Gadgetbridge**: `device_sign = HMAC(decKey, dev‖app)` (same order), but
  `app_sign = HMAC(encKey, app‖dev)` (app first). `[V GB]`

So **device_sign agrees** across both (with empty oob). **app_sign differs** —
this is the one byte-level disagreement in auth. **Vectors** show it:
```
device_sign (both)      = 5f42231b553e487a8f92927519eeae6af6ce548ec056a16bd1a4adb963190059
app_sign (official)     = 33f56a0ef7c7e7e2cc98a6536aa73f5b74a98802dde6d1ec21f53b6a9908a579
app_sign (Gadgetbridge) = d704981582874b747f8d13598e1206fde1ab84f7b33f834d6d3e484ab8e3ee27
```
*Recommendation:* verify the incoming `device_sign` with the official formula
(it is the one both agree on). For our outgoing `app_sign`, try the official
(`dev‖app`) order first; if the band answers `VERIFY_ERROR` (7), switch to GB's
(`app‖dev`) order. One cheap on-band A/B settles it (§7). The firmware compares
`app_confirm->app_sign` and logs `app sign mismatch`. `[V fw]`

### 2.5 Message 2 — AppConfirm (phone → band), `type=1 id=27`

`Account.field32 = AppConfirm { bytes app_sign=1;
bytes encrypt_companion_device=2 }`. `[V AB/FINDINGS]`
- `encrypt_companion_device` = **AES-128-CCM** (4-byte tag, 12-byte nonce =
  `encNonce ‖ 0x00·8`, no AAD) of a `CompanionDevice` protobuf. `[V FINDINGS]`
- `CompanionDevice { device_type enum=1 (ANDROID=0,IOS=1,VELA=2,OTHER=15);
  float system_version=2 (fixed32!) opt; string device_name=3;
  uint32 app_capability=4 opt; string region=5 opt; string server_prefix=6 opt }`.
  `[V AB/FINDINGS]` Firmware logs these exact fields: `phone_type`,
  `system_version [%f]`, `device_name`, `app_capability`. `[V fw]`
  **`system_version` must be a float (fixed32)** — ctl stresses this. `[V ctl]`
  Minimal values that work: type=ANDROID(0), name="TimeCraft", app_capability
  0xFFFFFFFF, no version/region (AstroBox sends exactly this). `[V AB]`

**CCM vector** (encKey, nonce `e1beb702‖0·8`): plaintext
`companion-device-sample` → `3f53a65337e70b8c85ecb2f86d1f8375ebb9bc86d996c3f4ff381b`.

### 2.6 Message 2 reply — DeviceConfirm (band → phone), `type=1 id=27`

`Account.field33 = DeviceConfirm { bool confirm_result=1; bytes capability=2;
bytes capability2=3; int64 capabilityV3=4 opt }`; or `Account.field3 =
error_code` on failure. `[V AB/FINDINGS]` After a positive confirm the session
is live: all later PB payloads are encrypted (§2.7). Firmware: `AUTH LOGIN:
ADMIN LOGIN SUCCESS`. `[V fw]`

### 2.7 Encryption of later traffic

- **V2 (Band 10): AES-128-CTR, IV = the 16-byte key itself, big-endian 128-bit
  counter, counter reset to IV at the start of every packet; no per-packet MAC,
  no counters carried on the wire.** Outbound uses encKey, inbound uses decKey.
  `[V ctl (Crypto.ctr(appKey/deviceKey))][V FINDINGS][V fw
  (miwear_session_crypto_ctr)]`
  - **Security note to carry forward:** IV fixed per key + no MAC ⇒ the first
    block's keystream is reused across packets (keystream reuse) and messages
    are unauthenticated. This is the band's own design, not ours to fix, but
    the parent app should treat the channel as confidential-but-malleable and
    put its own integrity check (e.g. HMAC) inside the save-backup payload.
  - **Vector:** `keystream_block0 = AES-ECB(encKey, encKey) =
    8bd22cf4d77cbf2136082137ea92f6b8`; `"TabulaRasa save\0"` →
    `dfb34e81bb1ded40456901448be493b8` (round-trips).
- **V1 (legacy only):** AES-CCM, 4-byte tag, nonce = `nonce4 ‖ 0u32 ‖ counter
  u32 LE`. `[V GB]` Not needed for Band 10.

### 2.8 Error codes (`Account.field3`)

`0 none, 1 HAVE_BOUND, 2 INFO_MISSING, 3 INVALID_PARAM, 4 NO_BOUND,
5 SERVER_ERROR, 6 CANCEL, 7 VERIFY_ERROR, 8 STATE_NOT_MATCH, 9 USER_CHANGED,
10 CONNECTION_REACH_LIMIT, 100 UNKNOWN`. `[V AB/FINDINGS]` Firmware emits
`NO_BOUND`, `HAVE_BOUND`, `receive APP error: %d`. `[V fw]`

---

## 3. First-time binding WITHOUT Mi Fitness / Xiaomi account

**This is the owner's core wish: buy band → our app installs our face, no
account.** Short answer: **the protocol supports a fully server-less bind
("APP_LOCAL" / local bind), and the Band 10 firmware implements it** — but we
have not yet *proven* a from-scratch local bind against a real fw-3.2.8 band, so
treat it as **feasible, prove-on-band**.

### 3.1 Does the band accept a phone-chosen key? — No; it's ECDH-derived

The phone does **not** pick the key. In local bind both sides do an **ECDH
(P-256)** and derive the key from the shared secret. There is **no Xiaomi
server signature in the APP_LOCAL path.** `[V AB (bind.rs)][V ctl (localBind)][V
fw]`

Firmware proof that Band 10 has three distinct bind/auth engines: `[V fw]`
- `AUTH LOCAL BIND` — FSM `MIWEAR_LOCAL_BIND_FSM`:
  `START → WAIT_BIND_START → WAIT_DID → WAIT_APP_VERIFY → WAIT_APP_CONFIRM →
  WAIT_USER_CONFIRM → WAIT_BIND_RESULT`. Mentions `Bind start V1` / `Bind start
  V2`, `oob mode`, `DYNAMIC_CODE`, `BUTTON`, `ecdh`, `miwear-bind`,
  `derived_key.{dev_key,app_key}`, `[app_device_id - token key] save`,
  `REG SUCCESS`. **← server-less bind exists on-device.**
- `AUTH PSK BIND` — FSM `MIWEAR_PSK_BIND_FSM` with `WAIT_SERVER_VERIFY`,
  `server_pub`, `server_sign`, `rand_server`, `Server sign verify failed`. This
  is the **account/cloud** path (needs a Xiaomi server). We avoid it.
- `AUTH LOGIN` — re-auth with the stored key (§2).

So the device offers both `verify_mode = APP_LOCAL (2)` and `SERVER_PSK (1)`;
which one a given unit *requires* is reported by the band in BindInfo (§3.3).
`[V AB]` Firmware config carries `verify = %d` and `oob = %d`. `[V fw]`

### 3.2 Local-bind message flow (server-less), all plain on PB after L1 START

FSM order above drives this. `[V AB/ctl]` IDs are `WearPacket.id`, type=ACCOUNT.

1. **BindStart** `id=17` (phone→band): `Account.field11 = BindStartV2 {
   bool check_dynamic_code=1 (=false); bytes hash_user_id=2 (=MD5(userId));
   string device_name=3; uint32 pid=4 opt }`. `[V AB/ctl]`
   Reply `id=17`: `field12 = BindInfoV2 { uint32 verify_mode=1
   (1 SERVER_PSK, 2 APP_LOCAL); string serial_number=2; bytes mac=3;
   string model=4; uint32 oob_mode=5 (0 none, 1 numeric-compare, 2 dynamic-code,
   3 button-confirm); bytes device_random=6; string did=7 }`; or `field3`
   error. `[V AB]` Firmware: `bind state`, `did len`, `oob mode %02x`. `[V fw]`
2. **AppVerify (ECDH pubkeys)** `id=18` (phone→band): `field17 {
   string app_device_id=1; bytes app_public_key=2 (64B = X‖Y P-256, no 0x04) }`.
   Reply `id=18`: `field18 { bytes device_public_key=1 (64B); … }` plus a
   `device_random` and a `device_sign`. **DISAGREEMENT:** AstroBox reads
   field2=device_random, field3=device_sign; ctl reads field2=sign,
   field3=random. **Disambiguate by length: random = 16B, sign = 32B.** `[V
   AB vs ctl]`
3. **AppConfirm** `id=19` (phone→band): `field19 { bytes app_random=1 (16B);
   bytes app_sign=2 }`. Reply `id=19`: `field20 { bool confirm_result=1 }`
   (after the on-band confirm when oob_mode = button). `[V AB/ctl]`
4. **BindResult** `id=25` (phone→band): `field29 = BindResultV2 { bytes =1 =
   AES-128-CCM(key=bindEncKey, nonce = okm bytes 0x10..0x1B, AAD "bind-data",
   4-byte tag, plaintext ResultInfo{ string user_id=1; CompanionDevice=2 }) }`.
   Reply `id=25`: `field3` error_code 0. Session is then authenticated with the
   bind-derived keys. `[V AB][V fw ("bind-data", aes ccm decrypt, result_info.
   user_id, MIWEAR_TOKEN_KEY/BEACON/IR save)]`

**Key derivation for local bind:**
```
IKM  = ECDH shared X (32B, raw X coordinate)
salt = app_random ‖ device_random
info = "miwear-bind"                                  [V fw ("miwear-bind")]
OKM  = HKDF-SHA256(..., 56):
   [0:16]  decKey  [16:32] encKey  [32:36] decNonce  [36:40] encNonce
   [40:56] NEW 16-byte auth/token key   ← [I] offset inferred; PROVE on band
```
`[V AB/ctl order][V fw (derived_key fields)]` The firmware's PSK path derives
*four* keys (device/token/beacon/ir); the local path derives session dev/app
keys + iv and saves a token key. The exact byte offset of the persisted token
key within the local-bind OKM is **inferred** `[I]` — verify by reconnecting
with LOGIN (§2) using the derived token key; success proves the offset.

- **Signatures (local bind):** `app_sign = HMAC(shared, app_random)`,
  check `device_sign == HMAC(shared, device_random)`. `[V ctl]`
- **app_device_id:** AstroBox uses any 1–64-byte string and reuses it in LOGIN;
  ctl/official use hex `MD5(phoneId + MAC_upper + (userId or "null"))`. Pick
  one, **store it**, reuse it verbatim at every LOGIN. `[V AB/ctl]`

**ECDH + bind-key vector (Vectors, fixed scalars):**
```
ECDH shared X             = ccfc261f58193c98ca4ad4a53bbac6f0ee29bc4d48438090446908622ca79af6
bind decKey               = 1f87b3292fbcf82bdb183321f3b299af
bind encKey               = c5710581583e8e5288dc675fb6380e00
bind decNonce / encNonce  = 7141276f / c3294e87
NEW token key [40:56]     = 8de2fdfe86bf7cad4f262db393d7084f   [I]
app_sign    (HMAC shared,appRandom) = ca9a6940d3cc3a9d…8fa9a841
device_sign (HMAC shared,devRandom) = 1f300e94f7f6cd02…1b1a7be6
bind-result CCM (aad=bind-data)     = 294fae513fed498084aca6fc751f8f7e59ecc3f6
```

### 3.3 What the pairing QR contains / "connect new phone"

- The band generates a QR via `lv_qrcode`; the encoded string (firmware) is a
  Mi download/region URL of the form
  `https://region.hlth.io.mi.com/abroad_download?redir=…&name=<deviceName>&mac=<MAC>`.
  `[V fw (draw_qrcode_with_text, region.hlth.io.mi.com, &name= &mac=)]` i.e. the
  QR is a **"download Mi Fitness" deep link carrying the band name + MAC**, not
  a key and not a binding token. So **the QR is not needed for our bind** — we
  only need the MAC (discoverable) and the SSP pairing. `[I from fw]`
- "Connect new phone" / re-bind: the band drives `setupwizard` (`bind.setupwizard`,
  `apply_new_bind`, `NOTIFY_NEW_BIND`, `APPLY_NEW_BIND`). An **already-bound**
  band that receives a BindStart (`id=17`) from a *new* phone drops the SPP link
  (firmware refuses mid-session re-bind); it must be put into its on-screen
  "add/bond new phone" state first. `[V ctl ("bind --probe breaks the link;
  already-bound watch drops SPP")][V fw (apply_new_bind, bind_new_phone)]`

### 3.4 Has any open project done server-less bind on a protobuf-era band?

- **AstroBox-NG** implements APP_LOCAL (`bind.rs`, commit "APP_LOCAL"); it
  *refuses to forge* a SERVER_PSK bind and errors if the unit requires PSK. It
  was exercised against **unpatched firmware inside the qemu-miwear emulator**
  whose device profiles include **Band 9 / Band 10 / Band 11 / Watch S5**
  (Mirage/mirage-droid profile list, `miwear.watch.o66* = "Xiaomi Smart Band
  10"`). `[V AB][V Mirage]`
- **miwear-ctl** marks local bind ✅ against a **real Redmi Watch 5**. `[V ctl]`
- **Band 10 firmware itself** contains the complete `AUTH LOCAL BIND` FSM and
  `REG SUCCESS` path (§3.1). `[V fw]`

So: server-less bind is **implemented in two open projects and present in Band
10 firmware**, and proven on emulated-Band-10 + real-Redmi-Watch-5 — but **no
source shows a completed APP_LOCAL bind on a *physical* Band 10 fw 3.2.8.** That
last step is `[?]`; §7 gives the cheap, safe probe.

### 3.5 Classification

| Fact | Status |
|------|--------|
| Protocol has a server-less bind (APP_LOCAL, ECDH, no Xiaomi signature) | **proven** `[V]` |
| Band 10 firmware implements `AUTH LOCAL BIND` FSM incl. `REG SUCCESS` | **proven** `[V fw]` |
| Key is phone-chosen | **false** — it is ECDH-derived `[V]` |
| QR holds a key / server token | **false** — it is a name+MAC download URL `[V fw]` |
| APP_LOCAL completes on a real Band 10 fw 3.2.8 | **unknown** `[?]` — probe §7 |
| Byte offset of persisted token key in local-bind OKM | **inferred** `[I]` |

### 3.6 Effect on Mi Fitness's binding & band data if another app binds

- Binding is **one admin at a time**. A fresh local bind overwrites
  `persist.miwear_token_key`; **Mi Fitness can no longer connect** (its stored
  key is now wrong) until it re-pairs. `[V ctl][V Mirage (BindSeed:
  "a new key means pairing again")]`
- An already-bound band answers a new-phone BindStart by **dropping the link**;
  it does not silently re-key. `[V ctl][V fw]`
- Band-side user data: a bind that changes the `user_id` triggers the band's
  `user_changed` / `user_dataclear` setup-wizard screens; the firmware's own
  reset is `WearPacket type=2 id=0 ResetMode.ERASE_ALL=1` which **wipes the
  band** — we never send it. `[V fw (user_dataclear.setupwizard, ResetMode)][V
  ctl]` A normal local bind reusing the same `user_id` should not clear data,
  but **this is `[?]` on a real Band 10 — verify before relying on it.**

**Added 2026-12-17.** Firmware 3.2.1 strings, in both the local and the server engine: "new user id, must
delete old user first!" `[V fw]`, with a confirm/cancel screen on the band (`show_user_changed`). So a band
that already has an owner should refuse a stranger's bind, not wipe itself `[I]`. Xiaomi's support: with
another account the band prompts for a factory reset
(<https://www.mi.com/global/support/faq/details/KA-515630/>). Consequence: a **new** band has nothing to
lose; a band already used with Mi Fitness must be reset once, which probably erases faces and the game save.

### 3.7 If a from-scratch local bind proves impossible — least-demanding fallback

If fw 3.2.8 reports `verify_mode = SERVER_PSK (1)` and rejects APP_LOCAL, a
server-less first bind is impossible **without once extracting the key via Mi
Fitness**. The least-demanding path for a parent:

1. Pair the band once with **Mi Fitness** (standard out-of-box flow).
2. Our parent app reads the 16-byte key **from Mi Fitness's own storage on the
   same phone** — Mi Fitness DB `device_db`, table `device`, column `detail`
   (JSON `encrypt_key`/`token`). This needs root on stock Android. `[V Bridge/GB
   docs]` **Non-root alternative:** none proven; this is the fallback's hard
   edge.
3. Thereafter our app uses only `AUTH LOGIN` (§2) with that key — no account, no
   Mi Fitness running, reconnect is ours.

This keeps "the parent only needs the band" true *after* a one-time setup, but
not *from scratch*. Prefer to make APP_LOCAL work (§7) before committing to it.

---

## 4. Messages

All are `WearPacket{type,id,payload}` on PB channel (encrypted, op 2) unless
noted. `WearPacket.Type` and payload field numbers are from AB `wear.proto`. `[V]`

### 4.1 Device info & battery (`type = SYSTEM = 2`)

- **Battery/status** `id=1` (`GET_DEVICE_STATUS`): reply
  `System.field63 = DeviceStatus.Battery { uint32 capacity=1; ChargeStatus
  charge_status=2 (UNKNOWN0/CHARGING1/NOT_CHARGING2/FULL3); ChargeInfo
  charge_info=3{state,timestamp} }`. `[V AB wear_system.proto]` (ctl confirms
  battery is `type2/id1 → field4 → …a.f1=capacity`, **not** the old
  module-8/29 field.) `[V ctl]`
- **Device info** `id=2` (`GET_DEVICE_INFO`): reply `System.field3 = DeviceInfo
  { serial_number=1; firmware_version=2; imei=3; model=4; product_device=5 }`.
  `[V AB]`
- Storage `id=62 GET_STORAGE_INFO → StorageInfo`; find-band `id=18 FIND_WEAR`.
  `[V AB]`

### 4.2 Watchfaces (`type = WATCH_FACE = 4`)

`WatchFace.WatchFaceID`: `0 list, 1 set, 2 remove, 4 prepare-install,
5 report-result`. `[V AB wear_watch_face.proto]`
- **List** `id=0` → `WatchFaceItem.List` items `{ string id=1; string name=2;
  bool is_current=3; bool can_remove=4; uint64 version_code=5; … }`. `[V AB]`
- **Set active** `id=1` payload `string id=2` → ack. `[V GB/AB]`
- **Delete** `id=2` → ack. Active/system faces **cannot** be deleted (band
  refuses). `[V GB]`
- **Install** `id=4` payload `PrepareInfo { string id=1; uint32 size=2;
  uint64 version_code=3 opt; … }` → reply either `prepare_status=5
  (PrepareStatus)` **or** `prepare_reply=9 { id; prepare_status;
  expected_slice_length }` (band uses either; accept both or you hang 30 s). `[V
  AB (install.rs: watchface_prepare_ack)]` Then push the file via **MASS
  type 16** (§4.4), then the band sends `install_result=7
  { id; Code (VERIFY_FAILED0, INSTALL_FAILED1, INSTALL_SUCCESS2, INSTALL_USED3) }`;
  then set it active. `[V AB/GB]`
- **`version_code` must be the watchface package's own version**, read from the
  `.bin` header: magic `5A A5 34 12` at offset 0, version u32 LE at offset 4
  (low 3 bytes = major<<16|minor<<8|patch). The band compares it to the installed
  same-id face and only allows an in-place overwrite if strictly greater; else
  it answers `DOWNGRADE` (5) and you must delete first. `[V AB resutils.rs]`
- Watchface **id string** sits at package offset 34, 24-byte field. `[V AB
  config.rs]`
- `PrepareStatus` enum: `0 READY, 1 BUSY, 2 DUPLICATED, 3 LOW_STORAGE,
  4 LOW_BATTERY, 5 DOWNGRADE, 6 OP_NOT_SUPPORT, 7 EXCEED_QUANTITY_LIMIT,
  8 NETWORK_ERROR, 255 FAILED`. `[V AB wear_common.proto]`

### 4.3 Quick apps / rpk (`type = THIRDPARTY_APP = 20`)

`ThirdpartyAppID`: `0 GET_INSTALLED_LIST, 1 PREPARE_INSTALL_APP,
2 REPORT_INSTALL_RESULT, 3 REMOVE_APP, 4 LAUNCH_APP, 5 SYNC_PERMISSION_INFO,
6 REQUEST_PHONE_APP_STATUS, 7 SYNC_PHONE_APP_STATUS, 8 SEND_PHONE_MESSAGE,
9 SEND_WEAR_MESSAGE`. `[V AB wear_thirdparty_app.proto]`
- **List** `id=0` → `AppItem{ string package_name=1; bytes fingerprint=2;
  uint32 version_code=3; bool can_remove=4; string app_name=5 }`. `[V AB]`
- **Install** `id=1` `AppInstaller.Request{ package_name=1; version_code=2;
  package_size=3 }` → `Response{ PrepareStatus prepare_status=1;
  uint32 expected_slice_length=2 opt }`. On READY, push via **MASS type 64**
  (§4.4); band then sends `id=2 Result{ Code=1 (INSTALL_SUCCESS0,
  INSTALL_FAILED1, VERIFY_FAILED2); oneof package_name=2 | app_item=3 }`. `[V
  AB/ctl/GB]` **ctl stresses you must send the prepareInstallApp (`20/1`) first
  — skip it and the install silently fails.** `[V ctl]`
- **Remove** `id=3` `BasicInfo{package_name, fingerprint}` — no reply. `[V
  AB/GB]`
- **Launch** `id=4` `LaunchInfo{ BasicInfo; string uri }` — no reply; the band
  also accepts the rpk id as launch target. `[V AB/GB]`
- **`BasicInfo.fingerprint` = the app's SHA-1 signing fingerprint**; always echo
  back the exact bytes the band sent you. `[V Bridge/GB]`

**The "connected" handshake (fixes our status-2 / code-1006):** when a watch
quick-app opens `@system.interconnect`, the band sends
`id=6 REQUEST_PHONE_APP_STATUS` with a `BasicInfo`. **The phone must reply
`id=7 SYNC_PHONE_APP_STATUS` with `PhoneAppStatus{ BasicInfo;
Status=CONNECTED(1) }`** — this is the signal that actually opens the watch-side
channel. Until it is sent, the quick-app's `@system.interconnect.getApkStatus`
reports *not connected* and `send` fails. `[V AB (handle_basic_info "answering
connected")][V Bridge][V fw (REQUEST_PHONE_APP_STATUS / SYNC_PHONE_APP_STATUS,
quickapp_query_phone_app_status, "status is not connected, send failed")]`
Status enum: `CONNECTED1, DISCONNECTED2, UNINSTALLED3`. `[V AB]` GB historically
labelled `id=7` value 1 as "session end" — naming disagreement, same wire. `[V
GB vs AB]`

**Interconnect messages both ways:** phone→app `id=8 SEND_PHONE_MESSAGE`
`MessageContent{ BasicInfo; bytes content }`; app→phone `id=9 SEND_WEAR_MESSAGE`
same shape. `[V AB]` **Caveat:** ctl could not get `20/8` working on a Redmi
Watch 5 and notes the official app routes interconnect through a *different*
module (23) whose subs don't forward third-party messages — i.e. a generic
app-to-app forward is **not** guaranteed; `@system.interconnect` expects the
matching companion app to implement its own side. `[V ctl]` **But** GB PR #7204
reported `20/8` working on a **Band 10**. `[I]` So for Band 10 the `20/7`-then-
`20/8` path is the one to implement; treat delivery reliability as `[?]` to
confirm on-band. Our own quick-app is same-signed as our parent app, which is
the interconnect requirement. `[V Bridge]`

ctl extra gotchas: `list_apps (20/0)` / `app (20/21)` replies are **unreliable**
on some firmware; `launch`/`uninstall` legitimately have **no reply**
(`needResponse=false`) — confirm on the band's screen. `[V ctl]`

### 4.4 Upload service (MASS, `type = MASS = 22` + L2 channel 2)

Two-phase: a PB "prepare" then raw chunks on channel 2.

**Prepare** (PB, `type=22`): `id=0 PrepareRequest{ uint32 data_type=1;
bytes data_id=2 (=file MD5, 16 raw bytes); uint32 data_length=3;
uint32 support_compress_mode=4 opt }` → `id=? PrepareResponse{ bytes data_id=1;
PrepareStatus prepare_status=2; uint32 select_compress_mode=3 opt;
uint32 remained_data_length=4 opt; uint32 expected_slice_length=5 opt }`. `[V AB
mass.rs / wear_mass.proto][V ctl][V fw (MASS DL prepare_cb)]`
- `remained_data_length` > 0 ⇒ **resume**: start the inner payload from that
  byte offset. `[V AB]`
- `expected_slice_length` absent or 0 ⇒ default **4096** (official app default;
  GB uses 2048 when the field is absent). `[V AB vs GB]`

**Data types** (`data_type`): `16 watchface, 32 firmware (never send),
48 watchface-image, 50 notification-icon, 52 music, 53 watchface-font,
64 third-party-app(rpk)`. `[V AB MassDataType]`

**Inner payload** (built once, then sliced):
```
00 | data_type u8 | md5[16] | data_length u32 LE | file_bytes[resume..] | crc32 u32 LE
```
crc32 is over everything before it. `[V GB (XiaomiDataUploadService)][V AB
(encode_with_crc32)][V ctl]`
- *Low-level note:* the official app packs the first two bytes as a single
  **composite** byte `dataType = (type<<4)|subType` with a 22-byte header
  variant; GB/AB/ctl all use the simpler `00|type|md5|len` form above and it
  works — **use the GB/AB form.** The composite form is `[V FINDINGS]` but not
  needed.

**Slicing onto L2 channel 2 (plain, op 1):** each part is
`total_parts u16 LE | part_index u16 LE (1-based) | fragment`, fragment length =
`expected_slice_length − 4`. `[V GB/AB/ctl]`

**Completion & integrity:** the band verifies the whole file by **MD5 ==
data_id** (the CRC32 trailer it only logs). The last part must carry the CRC32.
`[V FINDINGS][V fw (MASS DL: "md5 check success", "crc32 check success")]`

**Timeouts / flow (AstroBox tuning, good defaults):** prepare-wait 30 s, per-ACK
wait 30 s, install-result wait 120 s, batch ≤ 32 parts, back-pressure on the SAR
window. `[V AB]` Band-side MASS fragment timeout ≈ 40 s. `[V FINDINGS]` **You
must ACK the MASS DATA frames** (SAR level) or the band stalls/retransmits. `[V
ctl]`

**MASS vector (type 64, 2100-byte file):**
```
md5(file)            = c1a75f0e987e3372c85acbe2b06962c0
inner header         = 0040 c1a75f0e987e3372c85acbe2b06962c0 34080000
crc32 trailer        = 0x3f3729f7      inner payload len = 2126
chunk 2048 → part_size 2044, total_parts 2
part1 header         = 02000100   (L2 prefix ch2/op1 = 0201)
```

### 4.5 Size limits & chunking

- No hard file-size cap seen; practical limits are the band's flash
  (`GET_STORAGE_INFO`) and `EXCEED_QUANTITY_LIMIT` / `LOW_STORAGE` prepare
  statuses. `[V AB]`
- Interconnect `content` is a single protobuf `bytes` field; keep messages
  small and respect the negotiated SAR MPS. For a large game save, the intended
  route is acknowledged interconnect chunks, with the quick app reading or
  writing its shared folder (`/data/quickapp/files/<pkg>/`). The face and quick
  app have shared files on the owner's band, but interconnect transfer remains
  unverified. No MASS operation is known to write an arbitrary file into that
  folder or fetch one from it; see `phone-backup-routes.md` §§5, 5a.

---

## 5. Coexistence

- **SPP is exclusive**: while Mi Fitness (or Notify) holds the RFCOMM link, a
  second app cannot open it. `force-stop com.mi.health` (and the Notify app)
  before connecting, or the socket is busy. `[V ctl]`
- **The band is single-admin-connection** at the protocol level; a second PB
  session is not served concurrently. `[V ctl][V fw (SERVICE: conn[%d])]`
- On a *shared* BLE link (iOS multi-client), another app doing its own
  START/auth resets the shared session keys — a sign another client is active.
  `[V AB]` Not our case (we use SPP), but the rule is: **one app connected at a
  time; close the others first.**

---

## 6. Failure & recovery (to be more reliable than Notify)

- **Reconnect:** a bonded band keeps sending an LE reconnect beacon; watch for it
  and re-open SPP. `[V AB]` Re-run version-hello → START → LOGIN each time.
- **SAR timeouts:** 3 consecutive window timeouts → GB drops the link; AstroBox
  retries a frame ≤ 3× then restarts the L1 session (seq=0, new START_REQ, up to
  3× START_REQ), restarts auth with a fresh nonce up to 2× (tolerating one stale
  HMAC mismatch per restart). `[V GB/AB]` Firmware mirrors this: `Retrans`,
  `Retrans Max`, `CMD_L1START_REQ`, `force ack`. `[V fw]`
- **CRC resync:** on a bad CRC, skip one byte and rescan for `A5 A5`. `[V AB][V
  fw ("header magic error, goto flush header")]`
- **Serialize writes** through a single queue; start the retransmit timer when
  the write actually completes (not when queued). `[V AB][V fw
  (l1_send_complete)]`
- **Foreground-service survival (Android):** if the OS freezes the app the band
  reports error 300; run a foreground service + battery-exemption so the SPP
  socket and MASS transfer are not killed mid-flight. `[V ctl]`
- **ACK discipline:** ACK every DATA frame except channels 7/10; this is the
  single most common cause of a stalled window. `[V ctl]`
- **Don't auto-answer network requests:** do **not** blindly reply to
  `18/0`-style network-ability / DHCP requests or installs can silently hang;
  only answer if a real network gateway is running. `[V ctl]`

---

## 7. Unknowns & the cheapest safe on-band experiment for each

All experiments below are read-mostly or standard app-level operations. **None**
uses factory mode, exploits, flashing or factory reset. Order them so the
read-only probes come first.

| # | Unknown | Cheapest experiment | Safe? |
|---|---------|---------------------|-------|
| 1 | Does the band negotiate V2 (vs V1) on this fw? | Connect SPP, send version-hello, read the reply's first byte. Read-only. | **safe** |
| 2 | `app_sign` order: official (`dev‖app`) vs GB (`app‖dev`)? | During LOGIN, send AppConfirm with the official order; on `VERIFY_ERROR(7)` retry with GB order. No writes to band state. | **safe** |
| 3 | Does fw 3.2.8 report `verify_mode = APP_LOCAL(2)`? | On an **unbound** band in its "add phone" screen, send `BindStart id=17` and read `BindInfoV2.verify_mode` — then disconnect **before** sending AppVerify (id=18). Pure read of one field. | **safe** (no key written) |
| 4 | Does a full APP_LOCAL bind complete & which OKM offset is the token key? | Complete the §3.2 flow on the owner's band *in its add-phone state*, then reconnect with LOGIN using the `[40:56]` key. This **does** write a bind (and bumps Mi Fitness off). Do only with owner go-ahead. | writes bind — **owner must approve** |
| 5 | Does local bind reusing the same `user_id` preserve band data? | After #4, check the band didn't show `user_dataclear`. | observational; depends on #4 |
| 6 | Field order in local-bind DeviceVerify reply (random vs sign) | In #4, log field2/field3 and classify by length (16 vs 32). | **safe** (part of #4) |
| 7 | Interconnect `20/8` delivery reliability on Band 10 | With our same-signed quick-app installed and `20/7 CONNECTED` sent, send a `20/8` message and watch the quick-app's `onmessage`. | **safe** |
| 8 | MASS `expected_slice_length` the band actually returns | Do a watchface install (§4.2/4.4) and log `PrepareResponse`. | **safe** (installs our own face) |
| 9 | Non-root way to read the key from Mi Fitness (fallback §3.7) | Investigate on the phone, not the band. | n/a — off-band |

---

## 8. Bottom line for the implementer

1. **Transport:** Android → **SPP/RFCOMM**, discover channel via SDP (fallback
   1,5,…30), version-hello, L1 START (window 32, MPS 64512), SAR with strict
   in-order ACKs.
2. **Session:** `AUTH LOGIN` (§2) with the stored 16-byte key → HKDF
   `"miwear-auth"` → AES-128-CTR (IV = key) for all later PB traffic.
3. **First bind without an account:** `AUTH LOCAL BIND` (§3) — ECDH P-256 →
   HKDF `"miwear-bind"` → a band-generated token key. Present in Band 10
   firmware; prove on the owner's band with probes 3→4 before shipping. If the
   unit demands `SERVER_PSK`, fall back to the one-time Mi-Fitness key extraction
   (§3.7).
4. **Install & backup:** watchface via MASS type 16, our quick-app via type 64;
   transfer save chunks through interconnect and let the quick app access the
   shared folder. Answer `20/7 CONNECTED` and verify delivery on the band.
5. **Reliability:** one write queue, ACK every DATA, resync on bad CRC,
   foreground service, restart-L1-then-reauth on timeout.

Reproduce every hex value above with
`.venv/bin/python -I tools/bt_vectors.py`.
