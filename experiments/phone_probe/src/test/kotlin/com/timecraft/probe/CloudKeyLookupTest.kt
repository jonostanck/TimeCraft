package com.timecraft.probe

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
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

    @Test fun reportsPlaintextServerErrorWithoutItsContent() {
        val lookup = CloudKeyLookup { """{"code":401,"message":"private account detail"}""" }
        val error = assertThrows(CloudResponseFailure::class.java) {
            lookup.keyFor("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        }
        assertEquals("tekstowy błąd Xiaomi", error.kind)
        assertEquals(401, error.serverCode)
        assertFalse(error.message.orEmpty().contains("private"))
    }

    @Test fun distinguishesPlainSuccessAndNonObjectResponse() {
        val plain = CloudKeyLookup { """{"code":0,"result":{"list":[]}}""" }
        val args = arrayOf("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        val a = assertThrows(CloudResponseFailure::class.java) { plain.keyFor(args[0], args[1], args[2]) }
        assertEquals("nieszyfrowana odpowiedź Xiaomi", a.kind)
        val list = CloudKeyLookup { "o0o=" }
        val b = assertThrows(CloudResponseFailure::class.java) { list.keyFor(args[0], args[1], args[2]) }
        assertEquals("odszyfrowany JSON nie jest obiektem", b.kind)
    }

    @Test fun neverReportsAnAmbiguousServerCode() {
        val lookup = CloudKeyLookup { """{"code":0,"code":401,"message":"private"}""" }
        val error = assertThrows(CloudResponseFailure::class.java) {
            lookup.keyFor("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        }
        assertEquals("niepoprawna tekstowa odpowiedź", error.kind)
        assertEquals(null, error.serverCode)
        assertFalse(error.message.orEmpty().contains("private"))
    }

    @Test fun distinguishesInvalidEncryptedResponse() {
        val lookup = CloudKeyLookup { "not base64!" }
        val error = assertThrows(CloudResponseFailure::class.java) {
            lookup.keyFor("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        }
        assertEquals("niepoprawny format szyfrowania", error.kind)
    }

    @Test fun reportsMissingListAfterSuccessfulDecryption() {
        // Generated independently by tools/cloud_vectors.py with a result object but no list.
        val lookup = CloudKeyLookup { "gzVGAqzFctkSZaoLNdLpd9QUGN1u+g==" }
        val error = assertThrows(CloudResponseFailure::class.java) {
            lookup.keyFor("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        }
        assertEquals("brak listy opasek", error.kind)
    }

    @Test fun distinguishesNullAndWrongTypeWithoutExposingResponse() {
        val args = arrayOf("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        val nullList = CloudKeyLookup { "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpuyxnJfpR" }
        val nullError = assertThrows(CloudResponseFailure::class.java) { nullList.keyFor(args[0], args[1], args[2]) }
        assertEquals("brak listy opasek", nullError.kind)
        assertEquals("null", nullError.listShape)
        val wrongType = CloudKeyLookup { "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpriR2NA==" }
        val typeError = assertThrows(CloudResponseFailure::class.java) { wrongType.keyFor(args[0], args[1], args[2]) }
        assertEquals("niepoprawny typ listy", typeError.kind)
        assertEquals(null, typeError.listShape)
    }

    @Test fun readsQuotedEncryptedBodyUsedBySomeClients() {
        val encrypted = "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpjiIpJ+ZBqxWZpftVZyPQi6bojFJ7fLxoifHAPfJKlmDPLSNfnAGUnfjrldDVZBqu+loPeBqMR3jMP7f/sUoeczIBfdcx+vvcjhNd9LkmmhWmrXsfhw5+2XAvAtaxgh+6cXZbRjbDpDYuBuoD4SnO/r4RZZkmoTIMB5dPSR1OWEMe+9V5zow="
        val lookup = CloudKeyLookup { "\"$encrypted\"" }
        assertEquals("000102030405060708090a0b0c0d0e0f", lookup.keyFor(
            "AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A"))
    }

    @Test fun decryptsAndMatchesStringEncodedDetails() {
        // Generated independently using tools/cloud_vectors.py.
        val encrypted = "gzVGAqzFctkSZaoLNdLpd9QUGN0x654BcOMpjiIpJOZP7A2BxuIGRA6HocWBpXczTdkQrtmGMeEe0TiMKSAZw0/N+/jyjcaMC1PnoWJINifHG2rGdaWg4BoMfSB1DNtDj/Gn/RAp0bMB70zQj2lWlQlXj2VSFO613Q=="
        val key = CloudKeyLookup { encrypted }.keyFor("AA:BB:CC:DD:EE:FF", "AAECAwQFBgcICQoLDA0ODw==", "oKGio6SlpqcBmU6A")
        assertEquals("000102030405060708090a0b0c0d0e0f", key)
    }
}
