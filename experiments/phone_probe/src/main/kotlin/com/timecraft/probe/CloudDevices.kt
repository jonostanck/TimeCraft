package com.timecraft.probe

import com.google.gson.JsonParser
import java.util.Locale

/** Returns a key only when the response identifies exactly one matching device. */
object CloudDevices {
    fun keyFor(response: String, address: String): String? {
        val mac = address.uppercase(Locale.ROOT)
        require(mac.matches(Regex("[0-9A-F]{2}(:[0-9A-F]{2}){5}")))
        val root = JsonParser.parseString(response).asJsonObject
        require(root.get("code")?.asInt == 0) { "Xiaomi device list failed" }
        val devices = root.getAsJsonObject("result")?.getAsJsonArray("list")
            ?: throw IllegalArgumentException("missing device list")
        val matches = devices.mapNotNull { item ->
            if (!item.isJsonObject) return@mapNotNull null
            val detail = item.asJsonObject.getAsJsonObject("detail") ?: return@mapNotNull null
            val foundMac = detail.get("mac")?.takeIf { it.isJsonPrimitive }?.asString ?: return@mapNotNull null
            if (!foundMac.equals(mac, ignoreCase = true)) return@mapNotNull null
            detail
        }
        val key = matches.singleOrNull()?.get("auth_key")?.takeIf { it.isJsonPrimitive }?.asString ?: return null
        return key.takeIf { it.matches(Regex("[0-9a-fA-F]{32}")) }?.lowercase(Locale.ROOT)
    }
}
