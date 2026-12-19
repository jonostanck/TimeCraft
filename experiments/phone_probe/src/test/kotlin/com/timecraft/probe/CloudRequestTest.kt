package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Test

class CloudRequestTest {
    @Test fun buildsTheNonceWithBigEndianMinutes() {
        assertEquals("oKGio6SlpqcBmU6A", CloudRequest.nonce(
            byteArrayOf(0xa0.toByte(), 0xa1.toByte(), 0xa2.toByte(), 0xa3.toByte(),
                0xa4.toByte(), 0xa5.toByte(), 0xa6.toByte(), 0xa7.toByte()), 1609459200000L))
    }

    @Test fun encryptsSourceListRequestUsingPublishedVector() {
        val result = CloudRequest.encrypt(
            "POST", "/app/v1/source/get_source_list",
            mapOf("data" to "{\"page_size\":50,\"status\":1}"),
            "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A"
        )
        assertEquals(mapOf(
            "_nonce" to "oKGio6SlpqcBmU6A",
            "data" to "gzVVDK/FD5BLM+1bapSsN4JFVsdn8oRQPvBu",
            "rc4_hash__" to "rRpTccsY/gWW79Z0bgjJsP+DtXI6bfhfrtPTIA==",
            "signature" to "QP13fuCnnxSon86KT8a2NnJlGfA="
        ), result)
    }

    @Test fun encryptsRegionalRequestWithIndependentRc4Streams() {
        val result = CloudRequest.encryptRegional("POST", "/app/v1/source/get_source_list",
            mapOf("data" to "{\"page_size\":50,\"status\":1}"),
            "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        assertEquals("gzVVDK/FD5BLM+1bapSsN4JFVsdn8oRQPvBu", result["data"])
        assertEquals("gFR9VYSUYNEXIf0xOOXoSdkOducg4pMHQo1k6A==", result["rc4_hash__"])
        assertEquals("5hDPkMW/ubjBM1AnhRgqRP1qeyQ=", result["signature"])
        assertEquals("AAECAwQFBgcICQoLDA0ODw==", result["ssecurity"])
        assertEquals("oKGio6SlpqcBmU6A", result["_nonce"])
    }

    @Test fun encryptsSortedParametersWithOneCipherStream() {
        val result = CloudRequest.encrypt("post", "/test", mapOf("z" to "żółć", "a" to "first"),
            "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        assertEquals(mapOf(
            "a" to "nn5XHrw=",
            "rc4_hash__" to "9gqAaxPvGmnn0G/2Q07VdKylP2+jUuxgRjy3EQ==",
            "z" to "C4tgNGa+wss=",
            "signature" to "OHAvyEJNoZrel7O8Zkg/BW62UOk=",
            "_nonce" to "oKGio6SlpqcBmU6A"
        ), result)
    }

    @Test fun decryptsSourceListResponseUsingVector() {
        val encrypted = "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpjiIpJ+ZBqxWZpftVZyPQi6bojFJ7fLxoifHAPfJKlmDPLSNfnAGUnfjrldDVZBqu+loPeBqMR3jMP7f/sUoeczIBfdcx+vvcjhNd9LkmmhWmrXsfhw5+2XAvAtaxgh+6cXZbRjbDpDYuBuoD4SnO/r4RZZkmoTIMB5dPSR1OWEMe+9V5zow="
        val json = CloudRequest.decrypt(encrypted, "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        assertEquals("{\"code\":0,\"result\":{\"list\":[{\"name\":\"Xiaomi Smart Band 10\",\"model\":\"xmb10\",\"detail\":{\"mac\":\"AA:BB:CC:DD:EE:FF\",\"auth_key\":\"000102030405060708090a0b0c0d0e0f\"}}]}}", json)
    }
}
