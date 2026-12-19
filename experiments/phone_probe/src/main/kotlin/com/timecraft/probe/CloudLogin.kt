package com.timecraft.probe

import com.google.gson.JsonParser
import java.net.URI
import java.net.URL
import java.net.URLEncoder
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64
import javax.net.ssl.HttpsURLConnection
import javax.net.ssl.SSLException
import java.io.IOException
import java.net.SocketTimeoutException

class CloudFailure(val stage: String, val kind: String, val httpStatus: Int? = null, val listShape: String? = null) :
    IllegalStateException("Etap: $stage; błąd: $kind" + (httpStatus?.let { "; HTTP $it" } ?: ""))

/** Experimental session exchange; credentials remain in memory and redirects are never followed. */
class CloudLogin(
    private val get: (String, Map<String, String>) -> Reply = ::getHttps,
    private val post: (Map<String, String>, String, String, String) -> String = { p, u, t, r -> CloudHttp().post(p, u, t, r) },
    private val regionalPost: (Map<String, String>, String, String, String) -> String = { p, u, t, r -> CloudHttp().postRegional(p, u, t, r) },
    private val nonce: () -> String = { CloudRequest.nonce(ByteArray(8).also { SecureRandom().nextBytes(it) }, System.currentTimeMillis()) }
) {
    class Reply(val status: Int, val body: String, val headers: Map<String, List<String>>)

    fun keyFor(user: String, pass: String, cuser: String, mac: String, region: String): String {
        var stage = "dane"
        try {
            require(user.matches(Regex("[0-9]+")) && pass.isNotEmpty() && pass.all { it.code in 33..126 && it != ';' })
            stage = "konto"
            val account = get(ACCOUNT, mapOf("Cookie" to "userId=$user; passToken=$pass"))
            if (account.status != 200) throw CloudFailure(stage, "HTTP", account.status)
            stage = "sesja konta"
            val accountBody = account.body.removePrefix("&&&START&&&")
            check(StrictJson.uniqueFields(accountBody)) { "Invalid Xiaomi account response" }
            val raw = runCatching { JsonParser.parseString(accountBody).asJsonObject }.getOrNull()
                ?: error("Invalid Xiaomi account response")
            if ((!raw.has("cUserId") || raw.get("cUserId").isJsonNull) && cuser.isNotBlank()) raw.addProperty("cUserId", cuser)
            val parsed = CloudSession.parse(raw.toString())
            val session = when (parsed) {
                is CloudSession.Result.Authenticated -> parsed
                is CloudSession.Result.CredentialsRequired -> throw CloudFailure(stage, "potrzebne ponowne logowanie")
                is CloudSession.Result.Verify -> throw CloudFailure(stage, "potrzebna dodatkowa weryfikacja")
                is CloudSession.Result.Failure -> {
                    fun present(key: String) = if (raw.has(key) && !raw.get(key).isJsonNull &&
                        raw.get(key).isJsonPrimitive && raw.get(key).asString.isNotBlank()) "tak" else "nie"
                    val fields = "id:${present("userId")}, cuser:${present("cUserId")}, " +
                        "security:${present("ssecurity")}, nonce:${present("nonce")}, przekierowanie:${present("location")}"
                    val code = parsed.code?.takeIf { it in -999999..999999 }?.let { ", kod Xiaomi $it" }.orEmpty()
                    throw CloudFailure(stage, "niepełna lub odrzucona sesja ($fields$code)")
                }
            }
            check(session.userId == user) { "Xiaomi account mismatch" }
            val uri = URI(session.location)
            check(uri.fragment == null && CloudSession.allowedStsUrl(session.location)) { "Invalid Xiaomi redirect" }
            val sign = Base64.getEncoder().encodeToString(MessageDigest.getInstance("SHA-1")
                .digest("nonce=${session.nonce}&${session.security}".toByteArray()))
            val url = session.location + (if (uri.rawQuery == null) "?" else "&") + "clientSign=" + URLEncoder.encode(sign, "UTF-8")
            stage = "usługa Xiaomi"
            val sts = get(url, emptyMap())
            if (sts.status !in 200..399) throw CloudFailure(stage, "HTTP", sts.status)
            stage = "token usługi"
            val cookies = sts.headers.entries.filter { it.key.equals("Set-Cookie", true) }.flatMap { it.value }
            val token = cookies.map { it.substringBefore(';').trim() }.firstOrNull { it.startsWith("serviceToken=") }
                ?.substringAfter('=')?.takeIf { it.isNotBlank() } ?: error("Xiaomi service token missing")
            stage = "lista opasek"
            val key = try {
                val n = nonce()
                CloudKeyLookup { params ->
                    val reply = post(params, session.cUserId, token, region)
                    stage = "odpowiedź listy opasek"
                    reply
                }.keyFor(mac, session.security, n)
            } catch (e: CloudResponseFailure) {
                if (e.kind != "brak listy opasek" || e.listShape !in setOf("brak", "null")) throw e
                stage = "regionalna lista opasek"
                val n = nonce()
                CloudKeyLookup(regional = true) { params ->
                    val reply = regionalPost(params, user, token, region)
                    stage = "regionalna odpowiedź listy opasek"
                    reply
                }.keyFor(mac, session.security, n)
            }
            stage = "dopasowanie opaski"
            return key ?: throw CloudFailure(stage, "brak pasującego klucza")
        } catch (e: CloudFailure) {
            throw e
        } catch (e: CloudHttpFailure) {
            throw CloudFailure(stage, "HTTP", e.status)
        } catch (e: CloudResponseFailure) {
            val code = e.serverCode?.let { ", kod Xiaomi $it" }.orEmpty()
            throw CloudFailure(stage, e.kind + code, listShape = e.listShape)
        } catch (_: SocketTimeoutException) {
            throw CloudFailure(stage, "przekroczono czas")
        } catch (_: SSLException) {
            throw CloudFailure(stage, "bezpieczne połączenie")
        } catch (_: IOException) {
            throw CloudFailure(stage, "połączenie")
        } catch (_: IllegalArgumentException) {
            throw CloudFailure(stage, "nieprawidłowe dane")
        } catch (_: Exception) {
            throw CloudFailure(stage, "nieobsługiwana odpowiedź")
        }
    }

    companion object {
        private const val ACCOUNT = "https://account.xiaomi.com/pass/serviceLogin?sid=miothealth&_json=true"
        private fun getHttps(url: String, headers: Map<String, String>): Reply {
            require(url == ACCOUNT || CloudSession.allowedStsUrl(url))
            val conn = URL(url).openConnection() as HttpsURLConnection
            try {
                conn.instanceFollowRedirects = false
                conn.connectTimeout = 15000; conn.readTimeout = 15000
                headers.forEach { (k, v) -> conn.setRequestProperty(k, v) }
                val status = conn.responseCode
                val body = if (status == 200 && url == ACCOUNT) conn.inputStream.bufferedReader().use { reader ->
                    val out = StringBuilder()
                    val buffer = CharArray(4096)
                    while (true) {
                        val count = reader.read(buffer)
                        if (count < 0) break
                        require(out.length + count <= 1_000_000) { "Account response too large" }
                        out.append(buffer, 0, count)
                    }
                    out.toString()
                } else ""
                val responseHeaders = conn.headerFields.filterKeys { it != null }.mapKeys { it.key!! }
                return Reply(status, body, responseHeaders)
            } finally { conn.disconnect() }
        }
    }
}
