#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
bt_vectors.py - self-contained test-vector generator for the Xiaomi Smart Band
10 ("miwear" protocol) Bluetooth stack, written for TimeCraft / Tabula Rasa.

Purpose: give an implementer deterministic, reproducible numbers to check a
fresh implementation against, computed here from first principles (no bytes
copied from any third-party source). Every constant used is a protocol fact
(a polynomial, an info-string, a field layout), not code lifted from a project.

Run:   .venv/bin/python -I tools/bt_vectors.py
Deps:  Python stdlib + `cryptography` (present in the project .venv).

All random-looking inputs below are FIXED so the output never changes.
Nothing here contacts a band, a phone or any account.
"""

import hashlib
import hmac
import struct
import zlib

from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from cryptography.hazmat.primitives.ciphers.aead import AESCCM
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.serialization import (
    Encoding, PublicFormat, load_der_private_key,
)


def hx(b: bytes) -> str:
    return b.hex()


# --------------------------------------------------------------------------- #
# 1. CRC-16/ARC  (used on every V2 "A5 A5" L1 frame, over the payload only)
#    poly 0x8005, reflected (0xA001), init 0x0000, refin=refout=true, xorout 0
# --------------------------------------------------------------------------- #
def crc16_arc(data: bytes) -> int:
    crc = 0x0000
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ 0xA001 if (crc & 1) else (crc >> 1)
    return crc & 0xFFFF


# --------------------------------------------------------------------------- #
# 2. CRC-32  (MASS payload trailer; ISO-HDLC / zlib)
# --------------------------------------------------------------------------- #
def crc32(data: bytes) -> int:
    return zlib.crc32(data) & 0xFFFFFFFF


# --------------------------------------------------------------------------- #
# 3. HKDF-SHA256 (RFC 5869). The band uses it for both the LOGIN session keys
#    ("miwear-auth") and the local-bind keys ("miwear-bind").
# --------------------------------------------------------------------------- #
def hkdf_sha256(ikm: bytes, salt: bytes, info: bytes, length: int) -> bytes:
    prk = hmac.new(salt, ikm, hashlib.sha256).digest()          # extract
    okm, t, counter = b"", b"", 1                               # expand
    while len(okm) < length:
        t = hmac.new(prk, t + info + bytes([counter]), hashlib.sha256).digest()
        okm += t
        counter += 1
    return okm[:length]


def hmac_sha256(key: bytes, msg: bytes) -> bytes:
    return hmac.new(key, msg, hashlib.sha256).digest()


# --------------------------------------------------------------------------- #
# 4. V2 L1 frame builder:  A5 A5 | flags/type u8 | seq u8 | len u16 LE |
#    crc16 u16 LE | payload
# --------------------------------------------------------------------------- #
TYPE_NAK, TYPE_ACK, TYPE_CMD, TYPE_DATA = 0, 1, 2, 3


def l1_frame(ftype: int, seq: int, payload: bytes, frx: bool = False) -> bytes:
    flags = (ftype & 0x0F) | (0x10 if frx else 0x00)
    header = bytes([0xA5, 0xA5, flags, seq]) + struct.pack("<H", len(payload))
    return header + struct.pack("<H", crc16_arc(payload)) + payload


def tlv(key: int, value: bytes) -> bytes:
    return bytes([key]) + struct.pack("<H", len(value)) + value


# --------------------------------------------------------------------------- #
# 5. L2 packet:  channel u8 | opcode u8 | data
# --------------------------------------------------------------------------- #
L2_CH_PB, L2_CH_MASS = 1, 2
L2_OP_PLAIN, L2_OP_ENCRYPTED, L2_OP_READ = 1, 2, 3


def l2_packet(channel: int, opcode: int, data: bytes) -> bytes:
    return bytes([channel, opcode]) + data


# --------------------------------------------------------------------------- #
# 6. AES-128-CTR, IV == the 16-byte key itself, big-endian counter, reset per
#    packet. Keystream block 0 is therefore AES-ECB(key, key).
# --------------------------------------------------------------------------- #
def aes128_ctr(key: bytes, iv: bytes, data: bytes) -> bytes:
    c = Cipher(algorithms.AES(key), modes.CTR(iv)).encryptor()
    return c.update(data) + c.finalize()


def aes128_ecb_block(key: bytes, block: bytes) -> bytes:
    c = Cipher(algorithms.AES(key), modes.ECB()).encryptor()
    return c.update(block) + c.finalize()


# --------------------------------------------------------------------------- #
# 7. AES-128-CCM, 4-byte tag, 12-byte nonce (V1 ciphertext + bind-result blob)
# --------------------------------------------------------------------------- #
def aes128_ccm_encrypt(key, nonce, pt, aad=None):
    return AESCCM(key, tag_length=4).encrypt(nonce, pt, aad)


# =========================================================================== #
#  Fixed inputs (deterministic)
# =========================================================================== #
AUTH_KEY = bytes.fromhex("000102030405060708090a0b0c0d0e0f")  # 16-byte stored key
APP_RANDOM = bytes.fromhex("a0a1a2a3a4a5a6a7a8a9aaabacadaeaf")  # phone 16B
DEV_RANDOM = bytes.fromhex("d0d1d2d3d4d5d6d7d8d9dadbdcdddedf")  # band 16B
OOB = b""  # no out-of-band confirmation in the plain app flow

SEP = "=" * 70


def main():
    print(SEP)
    print("TimeCraft / Band 10 miwear protocol - computed test vectors")
    print("Deterministic; recompute with -I to verify an implementation.")
    print(SEP)

    # --- CRC-16/ARC ---
    print("\n[1] CRC-16/ARC (poly 0x8005 refl, init 0)")
    print("    crc16('')                 =", f"0x{crc16_arc(b''):04x}  (== 0)")
    print("    crc16('123456789')        =",
          f"0x{crc16_arc(b'123456789'):04x}  (ARC check value, expect 0xbb3d)")
    sample = bytes(range(8))
    print("    crc16(00..07)             =", f"0x{crc16_arc(sample):04x}")

    # --- L1 START_REQ (CMD, seq 0) ---
    print("\n[2] V2 L1 START_REQ frame (opcode 1 + session TLVs)")
    tlvs = (
        tlv(1, bytes.fromhex("010000"))            # version 1.0.0
        + tlv(2, struct.pack("<H", 64512))         # MPS 64512
        + tlv(3, struct.pack("<H", 32))            # TX window 32
        + tlv(4, struct.pack("<H", 10000))         # send timeout 10000 ms
    )
    cmd_payload = bytes([1]) + tlvs                 # opcode START_REQ=1
    start_req = l1_frame(TYPE_CMD, 0, cmd_payload)
    print("    cmd payload               =", hx(cmd_payload))
    print("    full frame                =", hx(start_req))
    print("    (crc16 over payload       =", f"0x{crc16_arc(cmd_payload):04x})")

    # --- V2 DATA frame carrying an L2 PB packet ---
    print("\n[3] V2 DATA frame, seq 0, wrapping an L2 PB-channel packet")
    l2 = l2_packet(L2_CH_PB, L2_OP_ENCRYPTED, bytes.fromhex("deadbeef"))
    data_frame = l1_frame(TYPE_DATA, 0, l2)
    print("    L2 bytes (ch1 op2 + body) =", hx(l2))
    print("    full DATA frame           =", hx(data_frame))
    print("    ACK for seq 0             =", hx(l1_frame(TYPE_ACK, 1, b"")),
          " (ACK seq = next expected)")

    # --- LOGIN session-key derivation ---
    print("\n[4] LOGIN (re-auth with stored 16B key) HKDF-SHA256")
    print("    IKM  = authKey            =", hx(AUTH_KEY))
    print("    salt = appRandom||devRand =", hx(APP_RANDOM + DEV_RANDOM))
    okm = hkdf_sha256(AUTH_KEY, APP_RANDOM + DEV_RANDOM, b"miwear-auth", 40)
    dec_key, enc_key = okm[0:16], okm[16:32]
    dec_nonce, enc_nonce = okm[32:36], okm[36:40]
    print("    decKey  (band->phone)     =", hx(dec_key))
    print("    encKey  (phone->band)     =", hx(enc_key))
    print("    decNonce                  =", hx(dec_nonce))
    print("    encNonce                  =", hx(enc_nonce))
    print("    -- signatures (DISAGREEMENT between sources; compute both) --")
    # Decompiled official-app order (FINDINGS-3.59.1): device||app||oob for BOTH
    off_msg = DEV_RANDOM + APP_RANDOM + OOB
    print("    device_sign  [official: HMAC(decKey, dev||app||oob)] =",
          hx(hmac_sha256(dec_key, off_msg)))
    print("    app_sign     [official: HMAC(encKey, dev||app||oob)] =",
          hx(hmac_sha256(enc_key, off_msg)))
    # Gadgetbridge order: device_sign over dev||app, app_sign over app||dev
    print("    device_sign  [GB: HMAC(decKey, dev||app)]            =",
          hx(hmac_sha256(dec_key, DEV_RANDOM + APP_RANDOM)))
    print("    app_sign     [GB: HMAC(encKey, app||dev)]            =",
          hx(hmac_sha256(enc_key, APP_RANDOM + DEV_RANDOM)))

    # --- AES-CTR keystream (IV = key) ---
    print("\n[5] V2 payload cipher: AES-128-CTR, IV = key, reset per packet")
    ks = aes128_ecb_block(enc_key, enc_key)
    print("    encKey                    =", hx(enc_key))
    print("    keystream block0 = AES-ECB(encKey, encKey) =", hx(ks))
    pt = b"TabulaRasa save\x00"
    ct = aes128_ctr(enc_key, enc_key, pt)
    print("    plaintext (16B)           =", hx(pt))
    print("    ciphertext                =", hx(ct))
    print("    round-trips               =",
          aes128_ctr(enc_key, enc_key, ct) == pt)

    # --- AES-CCM (companion device / bind-result) ---
    print("\n[6] AES-128-CCM, 4-byte tag, 12-byte nonce")
    ccm_nonce = enc_nonce + b"\x00" * 8            # 4B nonce + 8 zero bytes
    pt6 = b"companion-device-sample"
    ct6 = aes128_ccm_encrypt(enc_key, ccm_nonce, pt6, aad=None)
    print("    nonce (encNonce||0*8)     =", hx(ccm_nonce))
    print("    plaintext                 =", hx(pt6))
    print("    ciphertext||tag4          =", hx(ct6))
    # bind-result uses AAD "bind-data"
    ct6b = aes128_ccm_encrypt(enc_key, ccm_nonce, b"userid+companion",
                              aad=b"bind-data")
    print("    bind-result (aad=bind-data) =", hx(ct6b))

    # --- Local (server-less) bind: real P-256 ECDH, fixed scalars ---
    print("\n[7] LOCAL bind: P-256 ECDH -> HKDF('miwear-bind')")
    # Fixed app private key (DER) so the vector is reproducible.
    app_priv = ec.derive_private_key(
        0x1111111111111111111111111111111111111111111111111111111111111111,
        ec.SECP256R1())
    dev_priv = ec.derive_private_key(
        0x2222222222222222222222222222222222222222222222222222222222222222,
        ec.SECP256R1())

    def raw_pub(priv):  # 64-byte X||Y, no 0x04 prefix (as the band sends it)
        xy = priv.public_key().public_bytes(Encoding.X962,
                                             PublicFormat.UncompressedPoint)
        return xy[1:]  # strip 0x04

    shared = app_priv.exchange(ec.ECDH(), dev_priv.public_key())  # 32B X coord
    print("    app_pub  (X||Y, 64B)      =", hx(raw_pub(app_priv)))
    print("    dev_pub  (X||Y, 64B)      =", hx(raw_pub(dev_priv)))
    print("    ECDH shared X (32B)       =", hx(shared))
    bind_okm = hkdf_sha256(shared, APP_RANDOM + DEV_RANDOM, b"miwear-bind", 56)
    print("    bind decKey               =", hx(bind_okm[0:16]))
    print("    bind encKey               =", hx(bind_okm[16:32]))
    print("    bind decNonce             =", hx(bind_okm[32:36]))
    print("    bind encNonce             =", hx(bind_okm[36:40]))
    print("    NEW auth(token) key [40:56] =", hx(bind_okm[40:56]),
          " [I] offset inferred")
    print("    app_sign    = HMAC(shared, appRandom)  =",
          hx(hmac_sha256(shared, APP_RANDOM)))
    print("    device_sign = HMAC(shared, devRandom)  =",
          hx(hmac_sha256(shared, DEV_RANDOM)))

    # --- MASS upload framing (type 64 = rpk) ---
    print("\n[8] MASS upload inner payload + chunk framing (type 64 rpk)")
    file_data = b"RPKFILE" * 300                   # 2100-byte stand-in file
    md5 = hashlib.md5(file_data).digest()
    body = (bytes([0x00, 64]) + md5
            + struct.pack("<I", len(file_data)) + file_data)
    payload = body + struct.pack("<I", crc32(body))
    print("    file length               =", len(file_data))
    print("    md5(file)                 =", hx(md5))
    print("    inner header (00|type|md5|len) =", hx(body[:2 + 16 + 4]))
    print("    crc32(body) trailer       =", f"0x{crc32(body):08x}")
    print("    full inner payload length =", len(payload))
    chunk_size = 2048                               # default when band omits it
    part_size = chunk_size - 4                       # 2B total + 2B index
    total_parts = -(-len(payload) // part_size)      # ceil
    print(f"    chunk_size={chunk_size} part_size={part_size} "
          f"total_parts={total_parts}")
    first = struct.pack("<HH", total_parts, 1) + payload[:part_size]
    print("    part1 header (total|idx)  =", hx(first[:4]),
          "-> L2 ch2 op1 prefix", hx(l2_packet(L2_CH_MASS, L2_OP_PLAIN, b"")))

    print("\n" + SEP)
    print("End of vectors.")
    print(SEP)


if __name__ == "__main__":
    main()
