package com.timecraft.probe

import java.security.MessageDigest

interface InstallTransport {
    fun ask(type: Int, id: Int, field: Int, body: ByteArray? = null): Map<Int, Any>
    fun bulk(parts: List<ByteArray>)
    fun waitResult(type: Int, id: Int, timeoutMs: Long): Map<Int, Any>?
}

/** Experimental installer; success requires the item to appear in the band's list. */
class Installer(private val io: InstallTransport, private val log: (String) -> Unit) {
    private fun nested(map: Map<Int, Any>, field: Int) = Pb.parse(map[field] as? ByteArray ?: error("Missing response field $field"))
    private fun ids(list: Any?): List<String> = Pb.fields(list as? ByteArray ?: error("Missing installed list"))
        .filter { it.first == 1 }.mapNotNull { (_, item) ->
            ((item as? ByteArray)?.let { Pb.parse(it)[1] } as? ByteArray)?.decodeToString()
        }
    private fun appMatches(list: Any?, app: InstallFile): Boolean =
        Pb.fields(list as? ByteArray ?: error("Missing installed list")).any { (field, item) ->
            if (field != 1 || item !is ByteArray) return@any false
            val fields = Pb.parse(item)
            (fields[1] as? ByteArray)?.decodeToString() == app.id && fields[3] == app.version.toLong()
        }

    private fun upload(type: Int, data: ByteArray) {
        val hash = MessageDigest.getInstance("MD5").digest(data)
        val request = Pb().int(1, type.toLong()).data(2, hash).int(3, data.size.toLong()).build()
        val ack = nested(io.ask(22, 0, 24, Pb().data(1, request).build()), 2)
        check(ack[2] as? Long == 0L) { "Upload refused or missing status" }
        check((ack[1] as? ByteArray)?.contentEquals(hash) == true) { "Upload ID missing or mismatch" }
        check((ack[4] as? Long ?: 0L) == 0L) { "Resume is not supported; retry later" }
        val chunk = (ack[5] as? Long ?: 2048L).toInt().let { if (it == 0) 2048 else it }
        log("Przesyłanie pliku...")
        io.bulk(MassUpload.parts(type, data, chunk))
    }

    fun installApp(app: InstallFile, data: ByteArray) {
        val info = Pb().data(1, app.id.toByteArray()).int(2, app.version.toLong()).int(3, data.size.toLong()).build()
        val status = nested(io.ask(20, 1, 22, Pb().data(2, info).build()), 3)[1] as? Long ?: error("Missing app status")
        check(status == 0L) { "App install refused: $status" }
        upload(64, data)
        val result = io.waitResult(20, 2, 80_000) ?: error("App install result missing; check the band")
        val installResult = nested(result, 4)
        val code = installResult[1] as? Long ?: error("App install status missing")
        val resultId = (installResult[2] as? ByteArray)?.decodeToString()
            ?: (installResult[3] as? ByteArray)?.let { (Pb.parse(it)[1] as? ByteArray)?.decodeToString() }
        check(code == 0L && resultId == app.id) { "App install failed or ID mismatch" }
        check(appMatches(io.ask(20, 0, 22)[1], app)) { "App installation/version not confirmed" }
    }

    fun installFace(face: InstallFile, data: ByteArray) {
        val info = Pb().data(1, face.id.toByteArray()).int(2, data.size.toLong()).build()
        val prepare = io.ask(4, 4, 6, Pb().data(6, info).build())
        val status = prepare[5] as? Long ?: (prepare[9] as? ByteArray)?.let { Pb.parse(it)[2] as? Long }
            ?: error("Missing face status")
        check(status == 0L) { "Face install refused or already installed: $status" }
        upload(16, data)
        val result = io.waitResult(4, 5, 80_000)
        if (result != null && result[7] is ByteArray) {
            val infoResult = nested(result, 7)
            val resultId = (infoResult[1] as? ByteArray)?.decodeToString()
            val code = infoResult[2] as? Long
            check(resultId == face.id && code in listOf(2L, 3L)) { "Face installation failed or ID mismatch" }
        }
        check(face.id in ids(io.ask(4, 0, 6)[1])) { "Face installation not confirmed" }
        val set = io.ask(4, 1, 6, Pb().data(2, face.id.toByteArray()).build())
        check(set[4] == 1L) { "Face installed but activation not confirmed" }
    }
}
