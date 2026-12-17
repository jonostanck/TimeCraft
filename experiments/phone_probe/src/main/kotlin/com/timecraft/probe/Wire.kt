package com.timecraft.probe

import java.io.ByteArrayOutputStream

// The band's wire format, pure Kotlin (docs/research/band10-bt-protocol.md §1, §3.2).

fun bytes(vararg v: Int) = ByteArray(v.size) { v[it].toByte() }
fun ByteArray.hex() = joinToString("") { "%02x".format(it) }
private fun le16(v: Int) = bytes(v and 0xFF, v shr 8 and 0xFF)
private fun ByteArray.u8(i: Int) = this[i].toInt() and 0xFF
private fun ByteArray.u16(i: Int) = u8(i) or (u8(i + 1) shl 8)

fun crc16(data: ByteArray): Int { // CRC-16/ARC
    var c = 0
    for (b in data) {
        c = c xor (b.toInt() and 0xFF)
        repeat(8) { c = if (c and 1 != 0) (c ushr 1) xor 0xA001 else c ushr 1 }
    }
    return c
}

class Frame(val type: Int, val seq: Int, val data: ByteArray) {
    fun encode() = bytes(0xA5, 0xA5, type, seq) + le16(data.size) + le16(crc16(data)) + data

    companion object {
        const val NAK = 0
        const val ACK = 1
        const val CMD = 2
        const val DATA = 3
    }
}

/** Bytes in, whole frames out; after a bad header or checksum it looks for the next magic. */
class FrameReader {
    private var buf = ByteArray(0)
    private var resync = false

    fun feed(more: ByteArray): List<Frame> {
        buf += more
        val out = mutableListOf<Frame>()
        var i = 0
        var incomplete: Int? = null
        while (buf.size - i >= 8) {
            if (buf.u8(i) != 0xA5 || buf.u8(i + 1) != 0xA5 || buf.u8(i + 2) and 0xEF > Frame.DATA) { i++; continue }
            val end = i + 8 + buf.u16(i + 4)
            if (end > buf.size) {
                if (!resync) break
                if (incomplete == null) incomplete = i
                i++
                continue
            }
            val data = buf.copyOfRange(i + 8, end)
            if (crc16(data) != buf.u16(i + 6)) { resync = true; i++; continue }
            out += Frame(buf.u8(i + 2) and 0x0F, buf.u8(i + 3), data)
            i = end
            incomplete = null
            resync = false
        }
        buf = buf.copyOfRange(incomplete ?: i, buf.size)
        return out
    }
}

object Session {
    private fun tlv(key: Int, vararg v: Int) = bytes(key) + le16(v.size) + bytes(*v)

    /** version 1.0.0, frame size 64512, window 32, send timeout 10 s */
    val START = Frame(Frame.CMD, 0, bytes(1) + tlv(1, 1, 0, 0) + tlv(2, 0, 0xFC) + tlv(3, 0x20, 0) + tlv(4, 0x10, 0x27))

    fun describe(cmd: ByteArray): String {
        val s = StringBuilder("opcode ${cmd.u8(0)}")
        var i = 1
        while (i + 3 <= cmd.size) {
            val end = i + 3 + cmd.u16(i + 1)
            if (end > cmd.size) break
            s.append(", ${cmd.u8(i)}=").append(cmd.copyOfRange(i + 3, end).hex())
            i = end
        }
        return s.toString()
    }
}

/** Just enough protobuf: varint and length-delimited fields. */
class Pb {
    private val out = ByteArrayOutputStream()

    private fun varint(n: Long) {
        var v = n
        while (v and 0x7F.inv() != 0L) { out.write((v.toInt() and 0x7F) or 0x80); v = v ushr 7 }
        out.write(v.toInt())
    }
    fun int(field: Int, v: Long) = apply { varint(field.toLong() shl 3); varint(v) }
    fun data(field: Int, v: ByteArray) = apply { varint(field.toLong() shl 3 or 2); varint(v.size.toLong()); out.write(v) }
    fun build(): ByteArray = out.toByteArray()

    companion object {
        /** field number -> Long or ByteArray (the last one wins) */
        fun parse(b: ByteArray): Map<Int, Any> = fields(b).toMap()

        /** every field in order; throws on a broken message */
        fun fields(b: ByteArray): List<Pair<Int, Any>> {
            val m = mutableListOf<Pair<Int, Any>>()
            var i = 0
            fun varint(): Long {
                var v = 0L
                var shift = 0
                while (true) {
                    require(i < b.size && shift < 64) { "bad varint" }
                    val c = b.u8(i++)
                    v = v or ((c and 0x7F).toLong() shl shift)
                    if (c < 0x80) return v
                    shift += 7
                }
            }
            fun take(n: Long): ByteArray {
                require(n >= 0 && n <= b.size - i) { "bad length" }
                return b.copyOfRange(i, i + n.toInt()).also { i += n.toInt() }
            }
            while (i < b.size) {
                val tag = varint()
                m += (tag ushr 3).toInt() to when ((tag and 7).toInt()) {
                    0 -> varint()
                    1 -> take(8)
                    2 -> take(varint())
                    5 -> take(4)
                    else -> throw IllegalArgumentException("bad wire type")
                }
            }
            return m
        }
    }
}

/** The pairing question: sent alone it asks the band how it wants to be paired; no key is made. */
object Bind {
    const val ACCOUNT = 1L
    const val START = 17L

    fun start(userHash: ByteArray, phone: String): ByteArray {
        val req = Pb().int(1, 0).data(2, userHash).data(3, phone.toByteArray()).build()
        return bytes(1, 1) + // channel protobuf, plain
            Pb().int(1, ACCOUNT).int(2, START).data(3, Pb().data(11, req).build()).build()
    }

    private val ERRORS = listOf("none", "HAVE_BOUND", "INFO_MISSING", "INVALID_PARAM", "NO_BOUND", "SERVER_ERROR",
        "CANCEL", "VERIFY_ERROR", "STATE_NOT_MATCH", "USER_CHANGED", "CONNECTION_REACH_LIMIT")

    fun error(code: Any) = "$code ${ERRORS.getOrElse((code as? Long ?: -1).toInt()) { "?" }}"

    /** What the answer says, without the serial number, address or random bytes; null: another message */
    fun answer(l2: ByteArray): String? {
        if (l2.size < 2 || l2.u8(0) != 1 || l2.u8(1) != 1) return null
        val p = Pb.parse(l2.copyOfRange(2, l2.size))
        if (p[1] != ACCOUNT || p[2] != START) return null
        val a = Pb.parse(p[3] as? ByteArray ?: return "empty answer")
        a[3]?.let { return "ERROR ${error(it)}" }
        val info = Pb.parse(a[12] as? ByteArray ?: return "fields ${a.keys}")
        val mode = when (info[1]) {
            1L -> "1 = XIAOMI SERVER NEEDED"
            2L -> "2 = LOCAL, NO ACCOUNT NEEDED"
            else -> "${info[1]}"
        }
        val confirm = when (info[5]) {
            null, 0L -> "0 none"; 1L -> "1 compare numbers"; 2L -> "2 code"; 3L -> "3 button on the band"; else -> "${info[5]}"
        }
        return "verify_mode $mode; confirm $confirm; model ${(info[4] as? ByteArray)?.decodeToString()}; fields ${info.keys}"
    }
}
