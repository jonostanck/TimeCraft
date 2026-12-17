package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WireTest {
    @Test fun crc() {
        assertEquals(0, crc16(ByteArray(0)))
        assertEquals(0xBB3D, crc16("123456789".toByteArray()))
    }

    @Test fun startFrame() = // the vector of tools/bt_vectors.py
        assertEquals("a5a5020016001d4d0101030001000002020000fc03020020000402001027", Session.START.encode().hex())

    @Test fun readerSplitsAndResyncs() {
        val a = Frame(Frame.DATA, 7, "hello".toByteArray())
        val bad = a.encode().also { it[9] = 0 }
        val r = FrameReader()
        val got = (bytes(1, 0xA5) + bad + a.encode() + Session.START.encode()).flatMap { r.feed(byteArrayOf(it)) }
        assertEquals(listOf(Frame.DATA, Frame.CMD), got.map { it.type })
        assertEquals("hello", got[0].data.decodeToString())
        assertEquals(7, got[0].seq)
    }

    @Test fun readerRecoversPastIncompleteFalseHeaderAfterBadChecksum() {
        val fakeHeader = bytes(0xA5, 0xA5, Frame.DATA, 0, 0xFF, 0xFF, 0, 0)
        val damaged = Frame(Frame.DATA, 1, fakeHeader).encode().also { it[6] = (it[6].toInt() xor 1).toByte() }
        val valid = Frame(Frame.DATA, 2, "ok".toByteArray()).encode()
        val reader = FrameReader()
        val frames = (damaged + valid).flatMap { reader.feed(byteArrayOf(it)) }
        assertEquals(listOf(2), frames.map { it.seq })
        assertEquals("ok", frames.single().data.decodeToString())
    }

    private fun reply(account: ByteArray) = bytes(1, 1) + Pb().int(1, 1).int(2, 17).data(3, account).build()

    @Test fun bindAnswers() {
        val info = Pb().int(1, 2).data(2, "SERIAL".toByteArray()).data(4, "o66".toByteArray()).int(5, 3).build()
        val s = Bind.answer(reply(Pb().data(12, info).build()))!!
        assertTrue(s, s.contains("NO ACCOUNT NEEDED") && s.contains("button") && !s.contains("SERIAL"))
        assertEquals("ERROR 1 HAVE_BOUND", Bind.answer(reply(Pb().int(3, 1).build())))
        assertNull(Bind.answer(bytes(1, 2, 3)))
    }

    @Test fun bindStartRoundTrip() {
        val p = Pb.parse(Bind.start(ByteArray(16), "TimeCraft").drop(2).toByteArray())
        val req = Pb.parse(Pb.parse(p[3] as ByteArray)[11] as ByteArray)
        assertEquals(0L, req[1])
        assertEquals("TimeCraft", (req[3] as ByteArray).decodeToString())
    }
}
