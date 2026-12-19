package com.timecraft.probe

import com.google.gson.JsonParser
import com.google.gson.JsonObject
import java.util.Locale

/** Returns a key only when the response identifies exactly one matching device. */
object CloudDevices {
    fun keyFor(response: String, address: String): String? {
        val mac = address.uppercase(Locale.ROOT)
        require(mac.matches(Regex("[0-9A-F]{2}(:[0-9A-F]{2}){5}")))
        if (!StrictJson.uniqueFields(response)) return null
        val root = JsonParser.parseString(response).asJsonObject
        require(root.get("code")?.asInt == 0) { "Xiaomi device list failed" }
        val devices = root.getAsJsonObject("result")?.getAsJsonArray("list")
            ?: throw IllegalArgumentException("missing device list")
        val matches = devices.mapNotNull { item ->
            if (!item.isJsonObject) return@mapNotNull null
            val source = item.asJsonObject
            val rawDetail = source.get("detail")
            // Mi Fitness can return detail as an object or a JSON-encoded string (huami-token, MIT).
            val detail: JsonObject? = when {
                rawDetail == null || rawDetail.isJsonNull -> null
                rawDetail.isJsonObject -> rawDetail.asJsonObject
                rawDetail.isJsonPrimitive && rawDetail.asJsonPrimitive.isString -> {
                    val text = rawDetail.asString
                    if (!StrictJson.uniqueFields(text)) return null
                    val decoded = runCatching { JsonParser.parseString(text) }.getOrNull() ?: return null
                    if (!decoded.isJsonObject) return null
                    decoded.asJsonObject
                }
                else -> return null
            }
            fun address(obj: JsonObject?): String? = obj?.get("mac")
                ?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isString }?.asString
                ?.takeIf { it.matches(Regex("(?i)[0-9a-f]{2}(:[0-9a-f]{2}){5}")) }
            val nestedMac = address(detail)
            val sourceMac = address(source)
            if (!nestedMac.equals(mac, ignoreCase = true) && !sourceMac.equals(mac, ignoreCase = true)) return@mapNotNull null
            val fieldsValid = (detail?.has("mac") != true || nestedMac != null) && (!source.has("mac") || sourceMac != null)
            val consistent = fieldsValid && (nestedMac == null || sourceMac == null || nestedMac.equals(sourceMac, ignoreCase = true))
            detail to consistent
        }
        val match = matches.singleOrNull() ?: return null
        if (!match.second) return null
        val key = match.first?.get("auth_key")?.takeIf { it.isJsonPrimitive && it.asJsonPrimitive.isString }?.asString ?: return null
        return key.takeIf { it.matches(Regex("[0-9a-fA-F]{32}")) }?.lowercase(Locale.ROOT)
    }
}
