package com.timecraft.probe

/** Keep response bodies and credentials out of user-visible diagnostic text. */
object XiaomiDiagnostic {
    private val stages = setOf("dane", "konto", "sesja konta", "usługa Xiaomi", "token usługi",
        "lista opasek", "odpowiedź listy opasek", "regionalna lista opasek", "regionalna odpowiedź listy opasek", "dopasowanie opaski")
    private val kinds = setOf("HTTP", "potrzebne ponowne logowanie", "potrzebna dodatkowa weryfikacja",
        "brak pasującego klucza", "przekroczono czas", "bezpieczne połączenie", "połączenie",
        "nieprawidłowe dane", "nieobsługiwana odpowiedź", "niepoprawna tekstowa odpowiedź",
        "nieszyfrowana odpowiedź Xiaomi", "tekstowy błąd Xiaomi", "niepoprawny format szyfrowania",
        "niepoprawna odszyfrowana odpowiedź", "odszyfrowana odpowiedź nie jest JSON",
        "odszyfrowany JSON nie jest obiektem", "brak kodu odpowiedzi", "błąd Xiaomi",
        "brak obiektu wyniku", "brak listy opasek", "niepoprawny typ listy", "nieobsługiwany format listy")
    fun describe(error: CloudFailure): String {
        val stage = error.stage.takeIf { it in stages } ?: "nieznany"
        val kind = error.kind.takeIf { it in kinds } ?: "nieobsługiwany wynik"
        val http = error.httpStatus?.takeIf { it in 100..599 }?.let { "; HTTP $it" }.orEmpty()
        val shape = error.listShape?.takeIf { it in setOf("brak", "null") }?.let { "; pole list: $it" }.orEmpty()
        return "Etap: $stage; błąd: $kind$http$shape"
    }
}
