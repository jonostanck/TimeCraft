package com.timecraft.probe

import java.io.ByteArrayOutputStream
import java.security.MessageDigest
import java.util.zip.CRC32

/** Upload framing adapted from OpenMemeBand's DataUpload, MIT; see third_party/openmemeband. */
object MassUpload {
    // parts() materializes the upload; bound its memory until a streaming sender exists.
    private const val MAX_BYTES = 8 * 1024 * 1024
    private fun little32(v: Long) = bytes(v.toInt() and 255, (v ushr 8).toInt() and 255,
        (v ushr 16).toInt() and 255, (v ushr 24).toInt() and 255)

    fun parts(type: Int, data: ByteArray, chunkSize: Int): List<ByteArray> {
        require(type == 16 || type == 64) { "unsupported upload type" }
        require(data.isNotEmpty() && data.size <= MAX_BYTES) { "invalid file size" }
        require(chunkSize in 5..32768) { "invalid chunk size" }
        val hash = MessageDigest.getInstance("MD5").digest(data)
        val body = ByteArrayOutputStream().apply {
            write(bytes(0, type)); write(hash); write(little32(data.size.toLong())); write(data)
        }.toByteArray()
        val blob = body + little32(CRC32().apply { update(body) }.value)
        val room = chunkSize - 4
        val count = (blob.size + room - 1) / room
        require(count <= 65535) { "too many parts" }
        return (0 until count).map { i ->
            bytes(count and 255, count ushr 8, (i + 1) and 255, (i + 1) ushr 8) +
                blob.copyOfRange(i * room, minOf(blob.size, (i + 1) * room))
        }
    }
}
