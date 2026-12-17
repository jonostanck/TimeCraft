#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
cloud_vectors.py - deterministic test vectors for the Xiaomi account / Mi Fitness
("miothealth") cloud request signing used to fetch a Smart Band 10's 16-byte
Bluetooth auth key. Written for TimeCraft / Tabula Rasa.

Purpose: give the Kotlin (minSdk 29) implementation reproducible numbers to unit
-test against. Every algorithm here is a documented protocol fact (RC4-drop1024,
SHA-256/SHA-1/HMAC-SHA256, Xiaomi's string-join rules), re-implemented from
scratch in our own words. No bytes and no code are copied from any project.

Run:   .venv/bin/python -I tools/cloud_vectors.py
Deps:  Python standard library only (hashlib, hmac, base64, struct, json).

Nothing here contacts Xiaomi, uses an account, or reads a real key. All inputs
are FIXED so the output never changes and can be pasted into a test.
"""

import base64
import hashlib
import hmac
import json
import struct


def b64(data: bytes) -> str:
    return base64.b64encode(data).decode()


def b64d(text: str) -> bytes:
    return base64.b64decode(text)


# --------------------------------------------------------------------------- #
# 1. RC4 with the standard "drop 1024" warm-up (Xiaomi param / body cipher).
#    Our own textbook KSA + PRGA; we discard the first 1024 keystream bytes.
# --------------------------------------------------------------------------- #
class RC4:
    def __init__(self, key: bytes) -> None:
        s = list(range(256))
        j = 0
        for i in range(256):
            j = (j + s[i] + key[i % len(key)]) & 0xFF
            s[i], s[j] = s[j], s[i]
        self._s = s
        self._i = 0
        self._j = 0

    def process(self, data: bytes) -> bytes:
        s, i, j = self._s, self._i, self._j
        out = bytearray(len(data))
        for n, byte in enumerate(data):
            i = (i + 1) & 0xFF
            j = (j + s[i]) & 0xFF
            s[i], s[j] = s[j], s[i]
            out[n] = byte ^ s[(s[i] + s[j]) & 0xFF]
        self._i, self._j = i, j
        return bytes(out)


def rc4_drop1024(key: bytes) -> RC4:
    cipher = RC4(key)
    cipher.process(b"\x00" * 1024)
    return cipher


# --------------------------------------------------------------------------- #
# 2. Key derivation and nonce.
#    signedNonce (a.k.a. rc4 key) = SHA256( b64dec(ssecurity) || b64dec(nonce) )
#    nonce bytes = 8 random || int32_be( unix_minutes )
# --------------------------------------------------------------------------- #
def signed_nonce(ssecurity_b64: str, nonce_b64: str) -> str:
    digest = hashlib.sha256(b64d(ssecurity_b64) + b64d(nonce_b64)).digest()
    return b64(digest)


def build_nonce(random8: bytes, unix_millis: int) -> str:
    assert len(random8) == 8
    minutes = unix_millis // 60_000
    return b64(random8 + struct.pack(">i", minutes))


# --------------------------------------------------------------------------- #
# 3. Signatures.
#    rc4_hash__ and `signature`: base64(SHA1( "METHOD&path&k=v&...&<signedNonce>" )),
#    keys ASCII-sorted. rc4_hash__ is computed over PLAINTEXT params, then added to
#    the param set; `signature` is computed over the RC4-ENCRYPTED params.
#    clientSign (for the STS redirect): base64(SHA1( "nonce=<n>&<ssecurity>" )).
# --------------------------------------------------------------------------- #
def sha1_sign(method: str, path: str, params: dict, snonce_b64: str) -> str:
    parts = []
    if method:
        parts.append(method.upper())
    if path:
        parts.append(path)
    for k in sorted(params):
        parts.append(f"{k}={params[k]}")
    parts.append(snonce_b64)
    return b64(hashlib.sha1("&".join(parts).encode()).digest())


def client_sign(nonce_int: int, ssecurity_b64: str) -> str:
    return b64(hashlib.sha1(f"nonce={nonce_int}&{ssecurity_b64}".encode()).digest())


def hmac_sign(message: str, snonce_b64: str) -> str:
    return b64(hmac.new(b64d(snonce_b64), message.encode(), hashlib.sha256).digest())


# --------------------------------------------------------------------------- #
# 4. The full encrypted-request builder (POST get_source_list is the key call).
# --------------------------------------------------------------------------- #
def encrypt_request(method: str, path: str, params: dict, snonce_b64: str,
                    nonce_b64: str) -> dict:
    plain = dict(sorted(params.items()))
    plain["rc4_hash__"] = sha1_sign(method, path, plain, snonce_b64)

    cipher = rc4_drop1024(b64d(snonce_b64))
    enc = {}
    for k in sorted(plain):            # one cipher, keys consumed in ASCII order
        enc[k] = b64(cipher.process(plain[k].encode()))

    enc["signature"] = sha1_sign(method, path, enc, snonce_b64)
    enc["_nonce"] = nonce_b64
    return enc


def decrypt_body(body_b64: str, snonce_b64: str) -> str:
    return rc4_drop1024(b64d(snonce_b64)).process(b64d(body_b64)).decode()


# --------------------------------------------------------------------------- #
# 5. Worked vectors (all inputs fixed).
# --------------------------------------------------------------------------- #
def main() -> None:
    # Fixed stand-ins (NOT real secrets): ssecurity = 16 bytes 00..0f,
    # nonce random part = 16 bytes a0..af truncated to 8, time = 2021-01-01.
    ssecurity = b64(bytes(range(16)))
    nonce = build_nonce(bytes(range(0xA0, 0xA8)), 1_609_459_200_000)
    snonce = signed_nonce(ssecurity, nonce)

    print("== inputs ==")
    print("ssecurity(b64) =", ssecurity)
    print("nonce(b64)     =", nonce)
    print("signedNonce    =", snonce)

    print("\n== password hash (serviceLoginAuth2 'hash') ==")
    print('MD5("hunter2").upper() =',
          hashlib.md5(b"hunter2").hexdigest().upper())

    print("\n== clientSign (STS redirect, integer nonce from auth step) ==")
    print("clientSign =", client_sign(1234567890, ssecurity))

    # The real key call: POST https://hlth.io.mi.com/app/v1/source/get_source_list
    # pathPrefix "" so signing path == full URL path.
    path = "/app/v1/source/get_source_list"
    data = json.dumps({"page_size": 50, "status": 1}, separators=(",", ":"))
    params = {"data": data}

    print("\n== get_source_list POST (status=1 -> bound wearables) ==")
    print("signingPath =", path)
    print("data        =", data)
    print("rc4_hash__  =", sha1_sign("POST", path, params, snonce),
          "(SHA1 over plaintext params)")
    enc = encrypt_request("POST", path, params, snonce, nonce)
    for k in sorted(enc):
        print(f"  {k} = {enc[k]}")

    print("\n== response decrypt round-trip ==")
    sample = json.dumps({"code": 0, "result": {"list": [
        {"name": "Xiaomi Smart Band 10", "model": "xmb10",
         "detail": {"mac": "AA:BB:CC:DD:EE:FF",
                    "auth_key": "000102030405060708090a0b0c0d0e0f"}}]}},
        separators=(",", ":"))
    body = b64(rc4_drop1024(b64d(snonce)).process(sample.encode()))
    print("ciphertext(b64) =", body)
    back = decrypt_body(body, snonce)
    print("round-trips     =", back == sample)
    parsed = json.loads(back)
    dev = parsed["result"]["list"][0]
    print("parsed mac      =", dev["detail"]["mac"])
    print("parsed auth_key =", dev["detail"]["auth_key"], "(the 16-byte BT key)")

    print("\n== HMAC-SHA256 signed (unencrypted) mode, for reference ==")
    msg = f"{path}&{snonce}&{nonce}&data={data}"
    print("hmac signature =", hmac_sign(msg, snonce))


if __name__ == "__main__":
    main()
