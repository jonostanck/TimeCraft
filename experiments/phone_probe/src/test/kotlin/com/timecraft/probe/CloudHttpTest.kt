package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class CloudHttpTest {
    @Test fun sendsOnlyToTheHealthEndpointAndUsesSessionCookies() {
        val http = CloudHttp { url, headers, body ->
            assertEquals("https://hlth.io.mi.com/app/v1/source/get_source_list", url)
            assertEquals("cUserId=test; serviceToken=token; locale=en_us", headers["Cookie"])
            assertEquals("data=a%2Bb%3D&signature=x%2Fy", body)
            CloudHttp.Response(200, "result")
        }
        assertEquals("result", http.post(mapOf("signature" to "x/y", "data" to "a+b="), "test", "token", "de"))
    }

    @Test fun regionalRequestStaysOnTheSelectedXiaomiHost() {
        val http = CloudHttp { url, headers, body ->
            assertEquals("https://de.hlth.io.mi.com/app/v1/source/get_source_list", url)
            assertEquals("data=a%2Bb%3D", body)
            assertEquals("ENCRYPT-RC4", headers["MIOT-ENCRYPT-ALGORITHM"])
            assertEquals(true, headers["Cookie"]!!.contains("userId=123;"))
            CloudHttp.Response(200, "result")
        }
        assertEquals("result", http.postRegional(mapOf("data" to "a+b="), "123", "token", "de"))
        assertThrows(IllegalArgumentException::class.java) { http.postRegional(emptyMap(), "123", "token", "evil.example") }
        assertThrows(IllegalArgumentException::class.java) { http.postRegional(emptyMap(), "123", "bad;token", "de") }
    }

    @Test fun refusesCookieInjectionAndHttpErrors() {
        val http = CloudHttp { _, _, _ -> CloudHttp.Response(429, "private server response") }
        assertThrows(IllegalArgumentException::class.java) { http.post(emptyMap(), "x; injected=y", "token", "de") }
        assertThrows(IllegalStateException::class.java) { http.post(emptyMap(), "test", "token", "de") }
    }
}
