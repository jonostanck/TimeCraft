package com.timecraft.probe

import com.google.gson.JsonParser
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.util.zip.ZipInputStream

data class InstallFile(val id: String, val version: Int = 0) {
    companion object {
        fun face(data: ByteArray): InstallFile {
            require(data.size >= 128 && data.copyOfRange(0, 4).contentEquals(bytes(0x5a, 0xa5, 0x34, 0x12))) { "Invalid face file" }
            val id = data.copyOfRange(0x28, 0x32).takeWhile { it != 0.toByte() }.toByteArray().toString(Charsets.US_ASCII)
            require(id.isNotEmpty() && id.all { it in '0'..'9' } && id.any { it != '0' }) { "Invalid face ID" }
            return InstallFile(id)
        }

        fun app(data: ByteArray): InstallFile {
            ZipInputStream(ByteArrayInputStream(data)).use { zip ->
                var inflated = 0
                while (true) {
                    val entry = zip.nextEntry ?: break
                    val manifest = entry.name.trimStart('/') == "manifest.json"
                    val out = ByteArrayOutputStream()
                    val buf = ByteArray(4096)
                    while (true) {
                        val n = zip.read(buf)
                        if (n < 0) break
                        inflated += n
                        require(inflated <= 8 * 1024 * 1024) { "RPK contents too large" }
                        if (manifest) {
                            require(out.size() + n <= 256 * 1024) { "Manifest too large" }
                            out.write(buf, 0, n)
                        }
                    }
                    if (!manifest) continue
                    val json = JsonParser.parseString(out.toString("UTF-8")).asJsonObject
                    val id = json.get("package")?.asString ?: throw IllegalArgumentException("Missing app package")
                    val version = json.get("versionCode")?.asInt ?: 1
                    require(id.matches(Regex("[A-Za-z0-9_]+(\\.[A-Za-z0-9_]+)+")) && version > 0) { "Invalid app manifest" }
                    return InstallFile(id, version)
                }
            }
            throw IllegalArgumentException("Missing app manifest")
        }
    }
}
