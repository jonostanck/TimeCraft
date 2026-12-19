package com.timecraft.probe

import com.google.gson.JsonObject
import com.google.gson.JsonParser

/** Fixed labels and an optional bounded error code; never contains server response text. */
class CloudResponseFailure(val kind: String, val serverCode: Int? = null, val listShape: String? = null) : IllegalStateException(kind)

/** Encrypted Mi Fitness device lookup; caller owns the session and HTTP transport. */
class CloudKeyLookup(private val regional: Boolean = false, private val post: (Map<String, String>) -> String) {
    private fun parseObject(text: String): JsonObject? = runCatching {
        JsonParser.parseString(text).takeIf { it.isJsonObject }?.asJsonObject
    }.getOrNull()

    private fun code(json: JsonObject): Int? {
        val value = json.get("code")?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isNumber } ?: return null
        return value.asString.takeIf { it.matches(Regex("-?[0-9]{1,6}")) }?.toIntOrNull()
    }

    fun keyFor(address: String, security: String, nonce: String): String? {
        val data = mapOf("data" to "{\"page_size\":50,\"status\":1}")
        val params = if (regional) CloudRequest.encryptRegional("POST", "/app/v1/source/get_source_list", data, security, nonce)
            else CloudRequest.encrypt("POST", "/app/v1/source/get_source_list", data, security, nonce)
        val body = post(params).trim()
        if (body.startsWith("{") || body.startsWith("&&&START&&&")) {
            val plainBody = body.removePrefix("&&&START&&&")
            if (!StrictJson.uniqueFields(plainBody)) throw CloudResponseFailure("niepoprawna tekstowa odpowiedź")
            val plain = parseObject(plainBody)
                ?: throw CloudResponseFailure("niepoprawna tekstowa odpowiedź")
            val plainCode = code(plain)
            val kind = if (plainCode != null && plainCode != 0) "tekstowy błąd Xiaomi" else "nieszyfrowana odpowiedź Xiaomi"
            throw CloudResponseFailure(kind, plainCode)
        }
        val encrypted = if (body.startsWith('"')) {
            runCatching {
                JsonParser.parseString(body).takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isString }?.asString
            }.getOrNull() ?: throw CloudResponseFailure("niepoprawny format szyfrowania")
        } else body
        val response = try { CloudRequest.decrypt(encrypted, security, nonce) }
        catch (_: IllegalArgumentException) { throw CloudResponseFailure("niepoprawny format szyfrowania") }
        if (!StrictJson.uniqueFields(response)) throw CloudResponseFailure("niepoprawna odszyfrowana odpowiedź")
        val element = runCatching { JsonParser.parseString(response) }.getOrNull()
            ?: throw CloudResponseFailure("odszyfrowana odpowiedź nie jest JSON")
        if (!element.isJsonObject) throw CloudResponseFailure("odszyfrowany JSON nie jest obiektem")
        val root = element.asJsonObject
        val resultCode = code(root) ?: throw CloudResponseFailure("brak kodu odpowiedzi")
        if (resultCode != 0) throw CloudResponseFailure("błąd Xiaomi", resultCode)
        val result = root.get("result")?.takeIf { it.isJsonObject }?.asJsonObject
            ?: throw CloudResponseFailure("brak obiektu wyniku")
        val list = result.get("list")
        if (list == null || list.isJsonNull) throw CloudResponseFailure("brak listy opasek", listShape = if (list == null) "brak" else "null")
        if (!list.isJsonArray) throw CloudResponseFailure("niepoprawny typ listy")
        return try { CloudDevices.keyFor(response, address) }
        catch (_: Exception) { throw CloudResponseFailure("nieobsługiwany format listy") }
    }
}
