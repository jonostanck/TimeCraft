package com.timecraft.probe

import org.junit.Assert.*
import org.junit.Test

class CloudLoginTest {
    @Test fun exchangesAccountCookiesThenQueriesTheBandKey() {
        val requests = mutableListOf<String>()
        val cloud = CloudLogin(
            get = { url, _ ->
                requests += url.substringBefore('?')
                if (requests.size == 1) CloudLogin.Reply(200, """&&&START&&&{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1234567890,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/; Secure")))
            },
            post = { _, user, token, _ ->
                assertEquals("cu", user); assertEquals("abc", token)
                "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpjiIpJ+ZBqxWZpftVZyPQi6bojFJ7fLxoifHAPfJKlmDPLSNfnAGUnfjrldDVZBqu+loPeBqMR3jMP7f/sUoeczIBfdcx+vvcjhNd9LkmmhWmrXsfhw5+2XAvAtaxgh+6cXZbRjbDpDYuBuoD4SnO/r4RZZkmoTIMB5dPSR1OWEMe+9V5zow="
            },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        assertEquals("000102030405060708090a0b0c0d0e0f", cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de"))
        assertEquals(2, requests.size)
    }

    @Test fun missingBaseListTriesSelectedRegionalServerWithoutAnotherLogin() {
        var accountRequests = 0
        var baseRequests = 0
        var regionalRequests = 0
        var nonces = 0
        val cloud = CloudLogin(
            get = { url, _ ->
                accountRequests++
                if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                    """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/")))
            },
            post = { _, _, _, _ -> baseRequests++; "gzVGAqzFctkSZaoLNdLpd9QUGN1u+g==" },
            regionalPost = { params, user, token, region ->
                regionalRequests++
                assertEquals("123", user); assertEquals("abc", token); assertEquals("de", region)
                assertEquals("AQIDBAUGBwgBmU6A", params["_nonce"])
                "IWxWlNNQG5J/1032bJ28Ge1/zYehACKsyAbYHDTPKKd3y1LDe8hu7PM+N2S7mwav7VZkrUnLvMTFvKDGYM3gd+pgWy3bu9v5yu0BlxQxDTNE/0wMKuKR3TRHwv9jJPmpE6P1MOSZQB9WHXEG0yIRczP5QUYLqr7g6vmAHeK7dsb0u4c7FJcUgrB/vpB4sgACVrAJa+PmIiyt+Z/1c890l0Y="
            },
            nonce = { if (++nonces == 1) "oKGio6SlpqcBmU6A" else "AQIDBAUGBwgBmU6A" }
        )
        assertEquals("000102030405060708090a0b0c0d0e0f", cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de"))
        assertEquals(2, accountRequests)
        assertEquals(1, baseRequests)
        assertEquals(1, regionalRequests)
        assertEquals(2, nonces)
    }

    @Test fun nullBaseListAlsoTriggersRegionalFallback() {
        var regionalRequests = 0
        val cloud = CloudLogin(
            get = { url, _ -> if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/"))) },
            post = { _, _, _, _ -> "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpuyxnJfpR" },
            regionalPost = { _, _, _, _ -> regionalRequests++; "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpuyxnJfpR" },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        val error = assertThrows(CloudFailure::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
        assertEquals(1, regionalRequests)
        assertEquals("regionalna odpowiedź listy opasek", error.stage)
    }

    @Test fun duplicateListFieldsNeverTriggerAFallback() {
        var regionalRequests = 0
        val cloud = CloudLogin(
            get = { url, _ -> if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/"))) },
            post = { _, _, _, _ -> "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpriQna+tFvUOBvc1JaiDAnw==" },
            regionalPost = { _, _, _, _ -> regionalRequests++; error("unexpected request") },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        val error = assertThrows(CloudFailure::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
        assertEquals("niepoprawna odszyfrowana odpowiedź", error.kind)
        assertEquals(0, regionalRequests)
    }

    @Test fun regionalNullListReportsOnlyItsSafeShape() {
        val cloud = CloudLogin(
            get = { url, _ -> if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/"))) },
            post = { _, _, _, _ -> "gzVGAqzFctkSZaoLNdLpd9QUGN1u+g==" },
            regionalPost = { _, _, _, _ -> "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpuyxnJfpR" },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        val error = assertThrows(CloudFailure::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
        assertEquals("regionalna odpowiedź listy opasek", error.stage)
        assertEquals("brak listy opasek", error.kind)
        assertEquals("null", error.listShape)
        assertTrue(XiaomiDiagnostic.describe(error).contains("pole list: null"))
    }

    @Test fun regionalFallbackIsNotTriggeredForAnUnexpectedListType() {
        var regionalRequests = 0
        val cloud = CloudLogin(
            get = { url, _ -> if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/"))) },
            post = { _, _, _, _ -> "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpriR2NA==" },
            regionalPost = { _, _, _, _ -> regionalRequests++; error("unexpected request") },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        val error = assertThrows(CloudFailure::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
        assertEquals("niepoprawny typ listy", error.kind)
        assertEquals(0, regionalRequests)
    }

    @Test fun regionalFallbackNeverRunsAfterHttpFailure() {
        var regionalRequests = 0
        val cloud = CloudLogin(
            get = { url, _ -> if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/"))) },
            post = { _, _, _, _ -> throw CloudHttpFailure(429) },
            regionalPost = { _, _, _, _ -> regionalRequests++; error("unexpected request") },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        val error = assertThrows(CloudFailure::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
        assertEquals(429, error.httpStatus)
        assertEquals(0, regionalRequests)
    }

    @Test fun rejectsRedirectToAnUnknownHost() {
        val cloud = CloudLogin(get = { _, _ -> CloudLogin.Reply(200, """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"x","nonce":1,"location":"https://evil.example/healthapp/sts"}""", emptyMap()) })
        assertThrows(IllegalStateException::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
    }

    @Test fun refusesDuplicateAccountFieldsBeforeSendingStsRequest() {
        var calls = 0
        val cloud = CloudLogin(get = { _, _ ->
            calls++
            CloudLogin.Reply(200, """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"bad","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts"}""", emptyMap())
        })
        assertThrows(CloudFailure::class.java) { cloud.keyFor("123", "pt", "cu", "AA:BB:CC:DD:EE:FF", "de") }
        assertEquals(1, calls)
    }

    @Test fun reportsAccountHttpStatusWithoutRevealingResponse() {
        val cloud = CloudLogin(get = { _, _ -> CloudLogin.Reply(403, "secret response", emptyMap()) })
        val error = assertThrows(CloudFailure::class.java) {
            cloud.keyFor("123", "secretpassword", "cu", "AA:BB:CC:DD:EE:FF", "de")
        }
        assertEquals("konto", error.stage)
        assertEquals(403, error.httpStatus)
        assertFalse(error.message.orEmpty().contains("secret"))
    }

    @Test fun hidesNetworkExceptionDetails() {
        val cloud = CloudLogin(get = { _, _ -> throw java.io.IOException("secret ticket") })
        val error = assertThrows(CloudFailure::class.java) {
            cloud.keyFor("123", "token", "cu", "AA:BB:CC:DD:EE:FF", "de")
        }
        assertEquals("konto", error.stage)
        assertEquals("połączenie", error.kind)
        assertFalse(error.message.orEmpty().contains("secret"))
    }

    @Test fun incompleteSessionReportsPresenceOnly() {
        val cloud = CloudLogin(get = { _, _ -> CloudLogin.Reply(200,
            """{"code":0,"userId":123,"cUserId":"private","ssecurity":"secret"}""", emptyMap()) })
        val error = assertThrows(CloudFailure::class.java) {
            cloud.keyFor("123", "token", "", "AA:BB:CC:DD:EE:FF", "de")
        }
        assertTrue(error.message.orEmpty().contains("security:tak"))
        assertTrue(error.message.orEmpty().contains("nonce:nie"))
        assertFalse(error.message.orEmpty().contains("secret"))
        assertFalse(error.message.orEmpty().contains("private"))
        assertFalse(error.message.orEmpty().contains("123"))
    }

    @Test fun reportsEncryptedDeviceErrorWithoutServerText() {
        val cloud = CloudLogin(
            get = { url, _ ->
                if (url.contains("account.xiaomi.com")) CloudLogin.Reply(200,
                    """{"code":0,"userId":123,"cUserId":"cu","ssecurity":"AAECAwQFBgcICQoLDA0ODw==","nonce":1,"location":"https://sts-hlth.io.mi.com/healthapp/sts?ticket=x"}""", emptyMap())
                else CloudLogin.Reply(302, "", mapOf("Set-Cookie" to listOf("serviceToken=abc; Path=/")))
            },
            // Independently generated by tools/cloud_vectors.py from {"code":-1,"message":"secret"}.
            post = { _, _, _, _ -> "gzVGAqzFctkPeKRbPcTvaMFRR4QppYQXZ7N2oXt2" },
            nonce = { "oKGio6SlpqcBmU6A" }
        )
        val error = assertThrows(CloudFailure::class.java) {
            cloud.keyFor("123", "token", "cu", "AA:BB:CC:DD:EE:FF", "de")
        }
        assertEquals("odpowiedź listy opasek", error.stage)
        assertTrue(error.message.orEmpty().contains("kod Xiaomi -1"))
        assertFalse(error.message.orEmpty().contains("secret"))
    }
}
