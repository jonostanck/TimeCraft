package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** The vectors of tools/bt_vectors.py */
class AuthTest {
    private fun hex(s: String) = s.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
    private val keys = Keys(hex("000102030405060708090a0b0c0d0e0f"), hex("a0a1a2a3a4a5a6a7a8a9aaabacadaeaf"), hex("d0d1d2d3d4d5d6d7d8d9dadbdcdddedf"))

    @Test fun keysAndSignatures() {
        assertEquals("764a3d896c9b66bc434b80c92107af32", keys.fromBand.hex())
        assertEquals("bba10dedac90337f8de7acc645fbbbb5", keys.toBand.hex())
        assertTrue(keys.bandIsGenuine(hex("5f42231b553e487a8f92927519eeae6af6ce548ec056a16bd1a4adb963190059")))
        assertEquals("33f56a0ef7c7e7e2cc98a6536aa73f5b74a98802dde6d1ec21f53b6a9908a579", keys.sign(false).hex())
        assertEquals("d704981582874b747f8d13598e1206fde1ab84f7b33f834d6d3e484ab8e3ee27", keys.sign(true).hex())
    }

    @Test fun ciphers() {
        assertEquals("dfb34e81bb1ded40456901448be493b8", ctr(keys.toBand, "TabulaRasa save\u0000".toByteArray()).hex())
        assertEquals("3f53a65337e70b8c85ecb2f86d1f8375ebb9bc86d996c3f4ff381b",
            ccm(keys.toBand, hex("e1beb7020000000000000000"), "companion-device-sample".toByteArray()).hex())
    }

    @Test fun ccmWithAad() { // RFC 3610-style check made with python's cryptography (AESCCM, tag 4)
        assertEquals("3314f164d885c2b6791ac3eb0ee78b8f7c470b21df11a12f567e5686ec3db5aed2646b3e30bb282a617ae111", ccm(hex("000102030405060708090a0b0c0d0e0f"), ByteArray(12) { it.toByte() }, ByteArray(40) { it.toByte() }, "bind-data".toByteArray()).hex())
    }
}
