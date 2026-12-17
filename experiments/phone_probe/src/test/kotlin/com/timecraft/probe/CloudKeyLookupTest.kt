package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Test

class CloudKeyLookupTest {
    @Test fun findsKeyForTheRequestedBandThroughTheEncryptedApi() {
        val response = "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpjiIpJ+ZBqxWZpftVZyPQi6bojFJ7fLxoifHAPfJKlmDPLSNfnAGUnfjrldDVZBqu+loPeBqMR3jMP7f/sUoeczIBfdcx+vvcjhNd9LkmmhWmrXsfhw5+2XAvAtaxgh+6cXZbRjbDpDYuBuoD4SnO/r4RZZkmoTIMB5dPSR1OWEMe+9V5zow="
        val lookup = CloudKeyLookup { params ->
            assertEquals("QP13fuCnnxSon86KT8a2NnJlGfA=", params["signature"])
            response
        }
        assertEquals("000102030405060708090a0b0c0d0e0f", lookup.keyFor(
            "AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A"))
    }
}
