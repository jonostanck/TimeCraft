package com.timecraft.probe

import org.junit.Assert.*
import org.junit.Test
import java.io.ByteArrayOutputStream
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream

class InstallFileTest {
    @Test fun recognizesFaceAndApp() {
        val face = ByteArray(128)
        bytes(0x5a, 0xa5, 0x34, 0x12).copyInto(face)
        "123456789".toByteArray().copyInto(face, 0x28)
        assertEquals("123456789", InstallFile.face(face).id)
        val out = ByteArrayOutputStream()
        ZipOutputStream(out).use { zip ->
            zip.putNextEntry(ZipEntry("manifest.json"))
            zip.write("""{"package":"com.timecraft.test","versionCode":3}""".toByteArray())
            zip.closeEntry()
        }
        val app = InstallFile.app(out.toByteArray())
        assertEquals("com.timecraft.test", app.id)
        assertEquals(3, app.version)
    }

    @Test fun refusesInvalidFaceAndApp() {
        assertThrows(IllegalArgumentException::class.java) { InstallFile.face(ByteArray(128)) }
        assertThrows(IllegalArgumentException::class.java) { InstallFile.app("not an rpk".toByteArray()) }
    }
}
