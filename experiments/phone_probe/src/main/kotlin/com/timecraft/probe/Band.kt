package com.timecraft.probe

import java.io.IOException
import java.security.SecureRandom

/** A message of the band: its type, number and payload (the one field besides them) */
class Msg(val type: Int, val id: Int, val body: ByteArray)

/** The logged-in band: typed messages over a Link. */
class Band(private val link: Link, private val log: (String) -> Unit) : InstallTransport {
    private var keys: Keys? = null

    private fun send(type: Int, id: Int, field: Int, body: ByteArray?) {
        val pb = Pb().int(1, type.toLong()).int(2, id.toLong())
        if (body != null) pb.data(field, body)
        val k = keys
        link.sendData(if (k == null) bytes(1, 1) + pb.build() else bytes(1, 2) + ctr(k.toBand, pb.build()))
    }

    private fun decode(f: Frame): Msg? {
        val d = f.data
        if (f.type != Frame.DATA || d.size < 2 || d[0].toInt() != 1) return null
        val k = keys
        val body = d.copyOfRange(2, d.size)
        val p = Pb.parse(if (d[1].toInt() == 2 && k != null) ctr(k.fromBand, body) else body)
        val rest = p.entries.firstOrNull { it.key > 2 }?.value
        return Msg((p[1] as Long).toInt(), (p[2] as Long).toInt(), rest as? ByteArray ?: ByteArray(0))
    }

    fun next(ms: Long, pick: (Msg) -> Boolean): Msg? = link.wait(ms) { f -> runCatching { decode(f) }.getOrNull()?.takeIf(pick) }

    override fun ask(type: Int, id: Int, field: Int, body: ByteArray?): Map<Int, Any> {
        send(type, id, field, body)
        val m = next(10_000) { it.type == type && it.id == id } ?: throw IOException("no answer to $type/$id")
        return Pb.parse(m.body)
    }

    override fun bulk(parts: List<ByteArray>) = link.sendBulk(parts) { sent, total ->
        if (sent == total || sent % 20 == 0) log("Wysłano $sent/$total części")
    }

    override fun waitResult(type: Int, id: Int, timeoutMs: Long): Map<Int, Any>? =
        next(timeoutMs) { it.type == type && it.id == id }?.let { Pb.parse(it.body) }

    /** true: logged in; false: the band did not accept our signature */
    fun login(key: ByteArray, appFirst: Boolean): Boolean {
        val app = ByteArray(16).also { SecureRandom().nextBytes(it) }
        val a = ask(1, 26, 3, Pb().data(30, Pb().data(1, app).build()).build())
        a[3]?.let { throw IOException("band refuses the login: ${Bind.error(it)}") }
        val v = Pb.parse(a[31] as ByteArray)
        val k = Keys(key, app, v[1] as ByteArray)
        if (!k.bandIsGenuine(v[2] as ByteArray)) throw IOException("WRONG KEY (the band's signature does not match)")
        log("login: the key fits the band")
        val confirm = Pb().data(32, Pb().data(1, k.sign(appFirst)).data(2, k.phone("TimeCraft")).build()).build()
        val c = try { ask(1, 27, 3, confirm) } catch (e: IOException) { log("login not confirmed: ${e.message}"); return false }
        c[3]?.let { log("login, order ${if (appFirst) "app+band" else "band+app"}: ${Bind.error(it)}"); return false }
        if ((c[33] as? ByteArray)?.let { Pb.parse(it)[1] } != 1L) return false
        keys = k
        return true
    }

    fun battery(): Long? {
        val m = ask(2, 1, 4)
        val b = m[63] as? ByteArray ?: (m[2] as? ByteArray)?.let { Pb.parse(it)[1] as? ByteArray }
        return b?.let { Pb.parse(it)[1] as? Long }
    }

    private fun items(list: Any?, name: Int) = Pb.fields(list as? ByteArray ?: ByteArray(0)).filter { it.first == 1 }
        .map { (Pb.parse(it.second as ByteArray)[name] as? ByteArray)?.decodeToString() ?: "?" }

    fun faces() = items(ask(4, 0, 6)[1], 2)

    fun apps() = items(ask(20, 0, 22)[1], 1)

    /**
     * Serves our quick app: says "the phone app is here" when the band asks, then one message each way.
     * True when the band sent something and returned what we sent.
     */
    fun talk(pkg: String, ms: Long): Boolean {
        val end = System.currentTimeMillis() + ms
        var sent = false
        while (true) {
            val m = next(end - System.currentTimeMillis()) { it.type == 20 } ?: return false
            val b = Pb.parse(m.body)
            val basic = (b[5] ?: (b[9] as? ByteArray)?.let { Pb.parse(it)[1] }) as? ByteArray ?: continue
            if ((Pb.parse(basic)[1] as? ByteArray)?.decodeToString() != pkg) continue
            if (m.id == 6) {
                send(20, 7, 22, Pb().data(8, Pb().data(1, basic).int(2, 1).build()).build())
                log("quick app asks for the phone app: answered CONNECTED")
            } else if (m.id == 9) {
                val c = Pb.parse(b[9] as ByteArray)[2] as? ByteArray ?: ByteArray(0)
                log("FROM THE BAND: ${c.size} B, ${c.decodeToString().take(50)}")
                if (sent) return true
                val hello = "{\"data\":\"hello from TimeCraft\"}".toByteArray()
                send(20, 8, 22, Pb().data(9, Pb().data(1, basic).data(2, hello).build()).build())
                log("to the band: ${hello.size} B")
                sent = true
            }
        }
    }
}
