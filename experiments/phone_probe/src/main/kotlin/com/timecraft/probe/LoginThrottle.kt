package com.timecraft.probe

/** Local limit for account-page openings, using a rolling 24-hour window. */
object LoginThrottle {
    const val INTERVAL_MS = 24 * 60 * 60 * 1000L
    const val MAX_ATTEMPTS = 5

    fun parse(serialized: String?, legacy: Long): List<Long> =
        if (serialized == null) listOf(legacy).filter { it > 0 }
        else serialized.split(',').mapNotNull { it.toLongOrNull() }.filter { it > 0 }

    fun active(attempts: List<Long>, now: Long): List<Long> = attempts
        .filter { it > 0 && (it > now || now - it < INTERVAL_MS) }.sorted()

    fun remaining(attempts: List<Long>, now: Long): Long {
        val current = active(attempts, now)
        if (current.size < MAX_ATTEMPTS) return 0
        val oldest = current.first()
        if (oldest > Long.MAX_VALUE - INTERVAL_MS) return Long.MAX_VALUE
        return (oldest + INTERVAL_MS - now).coerceAtLeast(0)
    }
}
