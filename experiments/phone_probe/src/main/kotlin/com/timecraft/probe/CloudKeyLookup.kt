package com.timecraft.probe

/** Encrypted Mi Fitness device lookup; caller owns the session and HTTP transport. */
class CloudKeyLookup(private val post: (Map<String, String>) -> String) {
    fun keyFor(address: String, security: String, nonce: String): String? {
        val params = CloudRequest.encrypt("POST", "/app/v1/source/get_source_list",
            mapOf("data" to "{\"page_size\":50,\"status\":1}"), security, nonce)
        val response = CloudRequest.decrypt(post(params), security, nonce)
        return CloudDevices.keyFor(response, address)
    }
}
