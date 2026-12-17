package com.timecraft.probe

import com.google.gson.JsonObject
import com.google.gson.JsonParser
import java.net.URI
import java.util.Locale

/** Parsing only: these results do not prove that a Xiaomi session has been established. */
object CloudSession {
    sealed class Result {
        class CredentialsRequired : Result()
        class Verify(val url: String) : Result()
        class Authenticated(val security: String, val userId: String, val cUserId: String,
                            val nonce: String, val location: String) : Result()
        class Failure(val code: Int?) : Result()
    }

    private fun string(json: JsonObject, key: String): String? =
        json.get(key)?.takeIf { it.isJsonPrimitive }?.asString?.takeIf { it.isNotBlank() }

    fun parse(body: String): Result {
        val element = runCatching { JsonParser.parseString(body.removePrefix("&&&START&&&")) }.getOrNull()
        if (element == null || !element.isJsonObject) return Result.Failure(null)
        val json = element.asJsonObject
        val rawCode = json.get("code")
        val code = rawCode?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber }
            ?.asString?.takeIf { it.matches(Regex("-?(0|[1-9][0-9]*)")) }?.toIntOrNull()
        if (rawCode != null && code == null) return Result.Failure(null)
        val verify = string(json, "notificationUrl")
        if (verify != null) return if (allowedVerificationUrl(verify)) Result.Verify(verify) else Result.Failure(code)
        if (code != null && code != 0) return Result.Failure(code)
        if (string(json, "_sign") != null) return Result.CredentialsRequired()
        val security = string(json, "ssecurity") ?: return Result.Failure(code)
        val userId = string(json, "userId") ?: return Result.Failure(code)
        val cUserId = string(json, "cUserId") ?: return Result.Failure(code)
        val nonce = string(json, "nonce") ?: return Result.Failure(code)
        val location = string(json, "location")?.takeIf(::allowedStsUrl) ?: return Result.Failure(code)
        if (code != 0) return Result.Failure(code)
        return Result.Authenticated(security, userId, cUserId, nonce, location)
    }

    private fun isHttps(url: String, allowedHost: (String) -> Boolean, allowedPath: (String) -> Boolean): Boolean {
        val uri = runCatching { URI(url) }.getOrNull() ?: return false
        val host = uri.host?.lowercase(Locale.ROOT) ?: return false
        return uri.scheme.equals("https", true) && uri.userInfo == null && (uri.port == -1 || uri.port == 443) &&
            allowedHost(host) && allowedPath(uri.path ?: "")
    }

    fun allowedVerificationUrl(url: String) = isHttps(url, { it == "account.xiaomi.com" }, { it.startsWith("/") })

    fun allowedStsUrl(url: String) = isHttps(url,
        { it == "sts-hlth.io.mi.com" || it.matches(Regex("sts-(sg|de|ru|us|i2)\\.hlth\\.io\\.mi\\.com")) },
        { it == "/healthapp/sts" })
}
