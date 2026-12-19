package com.timecraft.probe

import android.content.Context

/** Stores only timestamps; the first record migrates the former single-attempt limit. */
object LoginAttemptStore {
    sealed class Result {
        data object Recorded : Result()
        data class Limited(val waitMillis: Long) : Result()
        data object StorageFailure : Result()
    }
    private const val PREFS = "login_throttle"
    private const val HISTORY = "attempts_v2"
    private const val LEGACY = "last_attempt"

    private fun history(context: Context): List<Long> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return LoginThrottle.parse(prefs.getString(HISTORY, null), prefs.getLong(LEGACY, 0))
    }

    @Synchronized fun available(context: Context, now: Long): Int =
        (LoginThrottle.MAX_ATTEMPTS - LoginThrottle.active(history(context), now).size).coerceAtLeast(0)

    @Synchronized fun waitMillis(context: Context, now: Long): Long =
        LoginThrottle.remaining(history(context), now)

    @Synchronized fun begin(context: Context, now: Long): Result {
        val current = LoginThrottle.active(history(context), now)
        val wait = LoginThrottle.remaining(current, now)
        if (wait > 0) return Result.Limited(wait)
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val hadHistory = prefs.contains(HISTORY)
        val oldHistory = prefs.getString(HISTORY, null)
        val hadLegacy = prefs.contains(LEGACY)
        val oldLegacy = prefs.getLong(LEGACY, 0)
        val saved = prefs.edit().putString(HISTORY, (current + now).joinToString(","))
            .remove(LEGACY).commit()
        if (saved) return Result.Recorded
        // commit() can update the in-memory preferences even when disk persistence fails.
        val rollback = prefs.edit()
        if (hadHistory) rollback.putString(HISTORY, oldHistory) else rollback.remove(HISTORY)
        if (hadLegacy) rollback.putLong(LEGACY, oldLegacy) else rollback.remove(LEGACY)
        rollback.apply()
        return Result.StorageFailure
    }
}
