package com.timecraft.probe

import javax.crypto.Cipher
import javax.crypto.Mac
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec

// Login with the 16-byte key of an existing pairing (docs/research/band10-bt-protocol.md §2).

private fun hmac(key: ByteArray, data: ByteArray): ByteArray =
    Mac.getInstance("HmacSHA256").run { init(SecretKeySpec(key, "HmacSHA256")); doFinal(data) }

fun hkdf(ikm: ByteArray, salt: ByteArray, info: String, size: Int): ByteArray {
    val prk = hmac(salt, ikm)
    var t = ByteArray(0)
    var out = ByteArray(0)
    var n = 1
    while (out.size < size) { t = hmac(prk, t + info.toByteArray() + bytes(n++)); out += t }
    return out.copyOf(size)
}

/** AES-128-CTR with the key as the first counter block, restarted for every message */
fun ctr(key: ByteArray, data: ByteArray): ByteArray =
    Cipher.getInstance("AES/CTR/NoPadding").run { init(Cipher.ENCRYPT_MODE, SecretKeySpec(key, "AES"), IvParameterSpec(key)); doFinal(data) }

/** AES-128-CCM: 12-byte nonce, 4-byte tag (Android has no ready one) */
fun ccm(key: ByteArray, nonce: ByteArray, data: ByteArray, aad: ByteArray = ByteArray(0)): ByteArray {
    val aes = Cipher.getInstance("AES/ECB/NoPadding").apply { init(Cipher.ENCRYPT_MODE, SecretKeySpec(key, "AES")) }
    fun pad(b: ByteArray) = b.copyOf((b.size + 15) / 16 * 16)
    val head = if (aad.isEmpty()) ByteArray(0) else pad(bytes(aad.size shr 8, aad.size and 0xFF) + aad)
    val blocks = bytes(if (aad.isEmpty()) 0x0A else 0x4A) + nonce + bytes(data.size shr 16, data.size shr 8 and 0xFF, data.size and 0xFF) + head + pad(data)
    var mac = ByteArray(16)
    for (i in blocks.indices step 16) mac = aes.doFinal(ByteArray(16) { (mac[it].toInt() xor blocks[i + it].toInt()).toByte() })
    fun stream(n: Int) = aes.doFinal(bytes(2) + nonce + bytes(n shr 16, n shr 8 and 0xFF, n and 0xFF))
    val out = ByteArray(data.size + 4)
    for (i in data.indices step 16) stream(i / 16 + 1).forEachIndexed { j, k -> if (i + j < data.size) out[i + j] = (data[i + j].toInt() xor k.toInt()).toByte() }
    val s0 = stream(0)
    for (i in 0 until 4) out[data.size + i] = (mac[i].toInt() xor s0[i].toInt()).toByte()
    return out
}

/** The session's keys from the pairing key and both random numbers */
class Keys(key: ByteArray, private val app: ByteArray, private val dev: ByteArray) {
    private val okm = hkdf(key, app + dev, "miwear-auth", 40)
    val fromBand = okm.copyOfRange(0, 16)
    val toBand = okm.copyOfRange(16, 32)
    private val nonce = okm.copyOfRange(36, 40) + ByteArray(8)

    fun bandIsGenuine(sign: ByteArray) = sign.contentEquals(hmac(fromBand, dev + app))

    /** appFirst: the two known descriptions disagree on the order; the probe tries both */
    fun sign(appFirst: Boolean) = hmac(toBand, if (appFirst) app + dev else dev + app)

    fun phone(name: String): ByteArray = // Android, the name, every capability
        ccm(toBand, nonce, Pb().int(1, 0).data(3, name.toByteArray()).int(4, 0xFFFFFFFFL).build())
}
