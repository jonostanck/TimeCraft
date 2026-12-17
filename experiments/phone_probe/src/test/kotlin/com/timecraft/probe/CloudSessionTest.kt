package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CloudSessionTest {
    @Test fun recognizesAuthenticatedSessionAndVerificationChallenge() {
        val result = CloudSession.parse("""&&&START&&&{"code":0,"ssecurity":"AAECAwQFBgcICQoLDA0ODw==","userId":123,"cUserId":"test","nonce":42,"location":"https://sts-hlth.io.mi.com/healthapp/sts"}""")
        assertTrue(result is CloudSession.Result.Authenticated)
        assertEquals("123", (result as CloudSession.Result.Authenticated).userId)
        assertTrue(CloudSession.parse("""{"code":0,"notificationUrl":"https://account.xiaomi.com/verify"}""") is CloudSession.Result.Verify)
    }

    @Test fun acceptsOnlyExpectedHttpsHostsForVerificationAndSts() {
        assertTrue(CloudSession.allowedVerificationUrl("https://account.xiaomi.com/verify"))
        assertFalse(CloudSession.allowedVerificationUrl("https://account.xiaomi.com.evil.example/verify"))
        assertFalse(CloudSession.allowedVerificationUrl("http://account.xiaomi.com/verify"))
        assertTrue(CloudSession.allowedStsUrl("https://sts-hlth.io.mi.com/healthapp/sts?ticket=1"))
        assertFalse(CloudSession.allowedStsUrl("https://evil.io.mi.com/healthapp/sts"))
        assertFalse(CloudSession.allowedStsUrl("https://sts-hlth.io.mi.com.evil.example/healthapp/sts"))
    }

    @Test fun neverAcceptsFailedOrIncompleteLoginAsAuthenticated() {
        assertTrue(CloudSession.parse("""{"code":70016}""") is CloudSession.Result.Failure)
        assertTrue(CloudSession.parse("""{"code":0,"ssecurity":"secret"}""") is CloudSession.Result.Failure)
        assertTrue(CloudSession.parse("""{"code":0,"notificationUrl":"https://account.xiaomi.com.evil.example/verify"}""") is CloudSession.Result.Failure)
        assertTrue(CloudSession.parse("not json") is CloudSession.Result.Failure)
        assertTrue(CloudSession.parse("[]") is CloudSession.Result.Failure)
        assertTrue(CloudSession.parse("""{"code":0.5,"ssecurity":"secret","userId":123,"cUserId":"test","nonce":42,"location":"https://sts-hlth.io.mi.com/healthapp/sts"}""") is CloudSession.Result.Failure)
    }
}
