package com.timecraft.probe

/** In-memory association between one selected band, region and an experimental key lookup. */
class XiaomiSetup {
    data class Device(val address: String, val name: String, val region: String)
    data class Attempt internal constructor(val device: Device, internal val sequence: Long)
    private var selected: Device? = null
    private var current: Attempt? = null
    private var sequence = 0L
    private var key: String? = null

    @Synchronized fun select(address: String, name: String, region: String) {
        require(address.matches(Regex("(?i)[0-9a-f]{2}(:[0-9a-f]{2}){5}")))
        require(region in setOf("cn", "de", "sg", "ru", "us", "i2"))
        check(current == null)
        val next = Device(address.uppercase(), name, region)
        if (next != selected) key = null
        selected = next
    }
    @Synchronized fun device() = selected
    @Synchronized fun busy() = current != null
    @Synchronized fun hasKey() = key != null
    @Synchronized fun begin(): Attempt? {
        val device = selected ?: return null
        if (current != null) return null
        return Attempt(device, ++sequence).also { current = it }
    }
    @Synchronized fun loginStarted(attempt: Attempt) { if (current == attempt) key = null }
    @Synchronized fun complete(attempt: Attempt, result: String): Boolean {
        if (current != attempt || selected != attempt.device || !result.matches(Regex("(?i)[0-9a-f]{32}"))) return false
        key = result
        current = null
        return true
    }
    @Synchronized fun fail(attempt: Attempt) { if (current == attempt) current = null }
    @Synchronized fun cancel() { current = null }
}

/** No account token or band key is written to storage; process termination clears both. */
object XiaomiFlow {
    val setup = XiaomiSetup()
    @Volatile var region: String = "de"
    @Volatile var regionConfirmed: Boolean = false
    @Volatile var status: String? = null
    @Volatile var attempt: XiaomiSetup.Attempt? = null
    @Volatile var lookingUp: Boolean = false
}
