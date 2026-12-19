package com.timecraft.probe

import java.io.ByteArrayOutputStream
import java.net.URL
import java.net.URI
import java.net.URLEncoder
import javax.net.ssl.HttpsURLConnection

class CloudHttpFailure(val status: Int) : IllegalStateException("Cloud HTTP failure")

/** Fixed Xiaomi endpoint; the session tokens are never put into logs or error messages. */
class CloudHttp(private val send: (String, Map<String, String>, String) -> Response = ::sendHttps) {
    class Response(val status: Int, val body: String)

    fun post(params: Map<String, String>, cUserId: String, serviceToken: String, region: String): String {
        require(listOf(cUserId, serviceToken).all { s -> s.isNotEmpty() && s.all { it.code in 33..126 && it != ';' } })
        require(region in setOf("cn", "de", "sg", "ru", "us", "i2"))
        val headers = mapOf("Cookie" to "cUserId=$cUserId; serviceToken=$serviceToken; locale=en_us",
            "region_tag" to region, "Content-Type" to "application/x-www-form-urlencoded; charset=UTF-8",
            "User-Agent" to "Android-12-9.8.348i-google-Pixel 4")
        val body = params.toSortedMap().entries.joinToString("&") {
            URLEncoder.encode(it.key, "UTF-8") + "=" + URLEncoder.encode(it.value, "UTF-8")
        }
        val response = send(URL, headers, body)
        if (response.status !in 200..299) throw CloudHttpFailure(response.status)
        return response.body
    }

    /** Selected regional health endpoint, following the MIoT request form used by ha_miband. */
    fun postRegional(params: Map<String, String>, userId: String, serviceToken: String, region: String): String {
        require(userId.matches(Regex("[0-9]+")))
        require(serviceToken.isNotEmpty() && serviceToken.all { it.code in 33..126 && it != ';' })
        require(region in setOf("cn", "de", "sg", "ru", "us", "i2"))
        val host = if (region == "cn") "hlth.io.mi.com" else "$region.hlth.io.mi.com"
        val body = params.toSortedMap().entries.joinToString("&") {
            URLEncoder.encode(it.key, "UTF-8") + "=" + URLEncoder.encode(it.value, "UTF-8")
        }
        val headers = mapOf("Cookie" to "userId=$userId; yetAnotherServiceToken=$serviceToken; serviceToken=$serviceToken; locale=en_GB; timezone=GMT+02:00; is_daylight=1; dst_offset=3600000; channel=MI_APP_STORE",
            "Content-Type" to "application/x-www-form-urlencoded", "Accept-Encoding" to "identity",
            "x-xiaomi-protocal-flag-cli" to "PROTOCAL-HTTP2", "MIOT-ENCRYPT-ALGORITHM" to "ENCRYPT-RC4",
            "User-Agent" to "Android-12-9.8.348i-google-Pixel 4")
        val response = send("https://$host/app/v1/source/get_source_list", headers, body)
        if (response.status !in 200..299) throw CloudHttpFailure(response.status)
        return response.body
    }

    companion object {
        private const val URL = "https://hlth.io.mi.com/app/v1/source/get_source_list"
        private const val MAX_RESPONSE = 2 * 1024 * 1024
        private fun sendHttps(url: String, headers: Map<String, String>, body: String): Response {
            val uri = URI(url)
            val hosts = setOf("hlth.io.mi.com", "de.hlth.io.mi.com", "sg.hlth.io.mi.com", "ru.hlth.io.mi.com", "us.hlth.io.mi.com", "i2.hlth.io.mi.com")
            require(uri.scheme == "https" && uri.host in hosts && uri.port == -1 && uri.userInfo == null &&
                uri.path == "/app/v1/source/get_source_list" && uri.rawQuery == null && uri.fragment == null)
            val conn = URL(url).openConnection() as HttpsURLConnection
            try {
                conn.instanceFollowRedirects = false
                conn.connectTimeout = 15000
                conn.readTimeout = 15000
                conn.requestMethod = "POST"
                conn.doOutput = true
                headers.forEach { (key, value) -> conn.setRequestProperty(key, value) }
                conn.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
                val status = conn.responseCode
                if (status !in 200..299) return Response(status, "")
                val result = ByteArrayOutputStream()
                conn.inputStream.use { input ->
                    val buffer = ByteArray(8192)
                    while (true) {
                        val n = input.read(buffer)
                        if (n < 0) break
                        check(result.size() + n <= MAX_RESPONSE) { "Xiaomi response too large" }
                        result.write(buffer, 0, n)
                    }
                }
                return Response(status, result.toString("UTF-8"))
            } finally { conn.disconnect() }
        }
    }
}
