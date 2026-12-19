package com.timecraft.probe

import java.security.MessageDigest
import java.util.Base64
import java.util.Locale

/** Xiaomi's undocumented encrypted-request format; no network or credential storage. */
object CloudRequest {
    private fun b64(value: ByteArray): String = Base64.getEncoder().encodeToString(value)
    private fun un64(value: String): ByteArray = Base64.getDecoder().decode(value)
    private fun digest(algorithm: String, data: ByteArray): ByteArray =
        MessageDigest.getInstance(algorithm).digest(data)

    fun nonce(random: ByteArray, millis: Long): String {
        require(random.size == 8 && millis >= 0)
        val minutes = millis / 60_000
        require(minutes <= Int.MAX_VALUE)
        return b64(random + byteArrayOf((minutes ushr 24).toByte(), (minutes ushr 16).toByte(),
            (minutes ushr 8).toByte(), minutes.toByte()))
    }

    private fun signature(method: String, path: String, params: Map<String, String>, key: String): String {
        val parts = mutableListOf<String>()
        if (method.isNotEmpty()) parts.add(method.uppercase(Locale.ROOT))
        if (path.isNotEmpty()) parts.add(path)
        params.toSortedMap().forEach { (name, value) -> parts.add("$name=$value") }
        parts.add(key)
        return b64(digest("SHA-1", parts.joinToString("&").toByteArray(Charsets.UTF_8)))
    }

    fun encrypt(method: String, path: String, params: Map<String, String>, security: String, nonce: String): Map<String, String> {
        require(params.keys.none { it in setOf("rc4_hash__", "signature", "_nonce") })
        val key = digest("SHA-256", un64(security) + un64(nonce))
        val encodedKey = b64(key)
        val plain = params + ("rc4_hash__" to signature(method, path, params, encodedKey))
        val cipher = Rc4(key)
        cipher.apply(ByteArray(1024))
        val encrypted = plain.toSortedMap().mapValues { (_, value) -> b64(cipher.apply(value.toByteArray(Charsets.UTF_8))) }
        return encrypted + mapOf("signature" to signature(method, path, encrypted, encodedKey), "_nonce" to nonce)
    }

    /** Regional MIoT variant uses an independent RC4 stream for each value. */
    fun encryptRegional(method: String, path: String, params: Map<String, String>, security: String, nonce: String): Map<String, String> {
        require(params.keys.none { it in setOf("rc4_hash__", "signature", "_nonce", "ssecurity") })
        val key = digest("SHA-256", un64(security) + un64(nonce))
        val encodedKey = b64(key)
        val plain = params + ("rc4_hash__" to signature(method, path, params, encodedKey))
        val encrypted = plain.toSortedMap().mapValues { (_, value) ->
            val cipher = Rc4(key)
            cipher.apply(ByteArray(1024))
            b64(cipher.apply(value.toByteArray(Charsets.UTF_8)))
        }
        return encrypted + mapOf("signature" to signature(method, path, encrypted, encodedKey), "ssecurity" to security, "_nonce" to nonce)
    }

    fun decrypt(body: String, security: String, nonce: String): String {
        val key = digest("SHA-256", un64(security) + un64(nonce))
        val cipher = Rc4(key)
        cipher.apply(ByteArray(1024))
        return cipher.apply(un64(body)).toString(Charsets.UTF_8)
    }

    private class Rc4(key: ByteArray) {
        private val state = IntArray(256) { it }
        private var i = 0
        private var j = 0

        init {
            var n = 0
            for (index in state.indices) {
                n = (n + state[index] + (key[index % key.size].toInt() and 0xff)) and 0xff
                val value = state[index]; state[index] = state[n]; state[n] = value
            }
        }

        fun apply(input: ByteArray): ByteArray = ByteArray(input.size) { index ->
            i = (i + 1) and 0xff
            j = (j + state[i]) and 0xff
            val value = state[i]; state[i] = state[j]; state[j] = value
            (input[index].toInt() xor state[(state[i] + state[j]) and 0xff]).toByte()
        }
    }
}
