package com.timecraft.probe

import org.junit.Assert.*
import org.junit.Test

class LoginThrottleTest {
    @Test fun permitsFiveAttemptsThenWaitsUntilTheOldestExpires() {
        val now = 100_000_000L
        val attempts = (0L..4L).map { now + it * 1000 }
        assertEquals(0L, LoginThrottle.remaining(attempts.take(4), now + 4000))
        assertEquals(LoginThrottle.INTERVAL_MS - 4000, LoginThrottle.remaining(attempts, now + 4000))
        assertEquals(0L, LoginThrottle.remaining(attempts, now + LoginThrottle.INTERVAL_MS))
        assertEquals(4, LoginThrottle.active(attempts, now + LoginThrottle.INTERVAL_MS).size)
    }

    @Test fun migratesLegacyAttemptOnlyOnceAndExpiresItNormally() {
        val now = 200_000_000L
        val old = now - 60_000
        assertEquals(listOf(old), LoginThrottle.parse(null, old))
        assertEquals(listOf(now), LoginThrottle.parse(now.toString(), old))
        assertEquals(0L, LoginThrottle.remaining(LoginThrottle.parse(null, old), now))
        assertTrue(LoginThrottle.active(listOf(old), old + LoginThrottle.INTERVAL_MS).isEmpty())
    }

    @Test fun migratedAttemptSurvivesSerializedWritesAndLimitsTheFifthNewAttempt() {
        val now = 400_000_000L
        val legacy = now - 60_000
        var history = LoginThrottle.parse(null, legacy)
        repeat(4) { offset ->
            val at = now + offset * 1000L
            assertEquals(0L, LoginThrottle.remaining(history, at))
            val serialized = (LoginThrottle.active(history, at) + at).joinToString(",")
            history = LoginThrottle.parse(serialized, legacy)
        }
        assertEquals(5, history.size)
        assertTrue(LoginThrottle.remaining(history, now + 4000) > 0)
    }

    @Test fun futureTimestampsDoNotFreeAttemptsAfterClockMovesBack() {
        val now = 300_000_000L
        assertEquals(LoginThrottle.INTERVAL_MS + 1000, LoginThrottle.remaining(List(5) { now + 1000 }, now))
    }
}
