package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class MassUploadTest {
    @Test fun splitsAnUploadAccordingToTheProtocolVector() {
        val data = "RPKFILE".repeat(300).toByteArray()
        val parts = MassUpload.parts(64, data, 2048)
        assertEquals(2, parts.size)
        assertEquals("020001000040c1a75f0e987e3372c85acbe2b06962c034080000", parts[0].copyOfRange(0, 26).hex())
        assertEquals("02000200", parts[1].copyOfRange(0, 4).hex())
        assertEquals("f729373f", parts[1].takeLast(4).toByteArray().hex())
    }

    @Test fun rejectsImpossibleChunksAndUnsupportedTypes() {
        assertThrows(IllegalArgumentException::class.java) { MassUpload.parts(64, byteArrayOf(1), 4) }
        assertThrows(IllegalArgumentException::class.java) { MassUpload.parts(32, byteArrayOf(1), 100) }
        assertThrows(IllegalArgumentException::class.java) { MassUpload.parts(64, ByteArray(8 * 1024 * 1024 + 1), 2048) }
    }
}
