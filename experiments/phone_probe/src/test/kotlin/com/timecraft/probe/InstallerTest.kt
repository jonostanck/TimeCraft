package com.timecraft.probe

import org.junit.Assert.*
import org.junit.Test

class InstallerTest {
    @Test fun appIsPreparedUploadedAndCheckedOnTheBand() {
        val commands = mutableListOf<Pair<Int, Int>>()
        var sent = 0
        val io = object : InstallTransport {
            override fun ask(type: Int, id: Int, field: Int, body: ByteArray?): Map<Int, Any> {
                commands += type to id
                return when (type to id) {
                    20 to 1 -> mapOf(3 to Pb().int(1, 0).build())
                    22 to 0 -> mapOf(2 to Pb().data(1, java.security.MessageDigest.getInstance("MD5").digest("rpk".toByteArray())).int(2, 0).int(5, 2048).build())
                    20 to 0 -> mapOf(1 to Pb().data(1, Pb().data(1, "com.timecraft.test".toByteArray()).int(3, 1).build()).build())
                    else -> error("unexpected request")
                }
            }
            override fun bulk(parts: List<ByteArray>) { sent = parts.size }
            override fun waitResult(type: Int, id: Int, timeoutMs: Long): Map<Int, Any>? =
                mapOf(4 to Pb().int(1, 0).data(2, "com.timecraft.test".toByteArray()).build())
        }
        Installer(io) {}.installApp(InstallFile("com.timecraft.test", 1), "rpk".toByteArray())
        assertEquals(listOf(20 to 1, 22 to 0, 20 to 0), commands)
        assertEquals(1, sent)
    }

    @Test fun refusedPrepareNeverUploads() {
        var sent = false
        val io = object : InstallTransport {
            override fun ask(type: Int, id: Int, field: Int, body: ByteArray?) = mapOf<Int, Any>(3 to Pb().int(1, 3).build())
            override fun bulk(parts: List<ByteArray>) { sent = true }
            override fun waitResult(type: Int, id: Int, timeoutMs: Long): Map<Int, Any>? = null
        }
        assertThrows(IllegalStateException::class.java) { Installer(io) {}.installApp(InstallFile("com.timecraft.test", 1), "rpk".toByteArray()) }
        assertFalse(sent)
    }

    @Test fun missingUploadStatusAndIdNeverSendsData() {
        var sent = false
        val io = object : InstallTransport {
            override fun ask(type: Int, id: Int, field: Int, body: ByteArray?) = when (type) {
                20 -> mapOf<Int, Any>(3 to Pb().int(1, 0).build())
                else -> mapOf<Int, Any>(2 to Pb().build())
            }
            override fun bulk(parts: List<ByteArray>) { sent = true }
            override fun waitResult(type: Int, id: Int, timeoutMs: Long): Map<Int, Any>? = null
        }
        assertThrows(IllegalStateException::class.java) { Installer(io) {}.installApp(InstallFile("com.timecraft.test", 1), "rpk".toByteArray()) }
        assertFalse(sent)
    }
}
