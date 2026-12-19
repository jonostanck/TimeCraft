package com.timecraft.probe

import org.junit.Assert.*
import org.junit.Test

class XiaomiDiagnosticTest {
    @Test fun neverEchoesUntrustedFailureDetails() {
        val text = XiaomiDiagnostic.describe(CloudFailure("token=private", "secret-cookie"))
        assertFalse(text.contains("private"))
        assertFalse(text.contains("secret"))
        assertTrue(text.contains("nieznany"))
    }
    @Test fun neverEchoesAnUnrecognizedListShape() {
        val text = XiaomiDiagnostic.describe(CloudFailure("regionalna odpowiedź listy opasek", "brak listy opasek", listShape = "private-token"))
        assertFalse(text.contains("private"))
    }

    @Test fun knownStageAndCategoryAreUsefulWithoutResponseContents() {
        val text = XiaomiDiagnostic.describe(CloudFailure("odpowiedź listy opasek", "niepoprawny format szyfrowania"))
        assertTrue(text.contains("odpowiedź listy opasek"))
        assertTrue(text.contains("niepoprawny format szyfrowania"))
    }
}
