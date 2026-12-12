# Test na opasce: TimeCraft PROBE 0.0.1

Cel: sprawdzić, co faktycznie działa na Twoim firmware 3.2.8, zanim zbuduję prawdziwą tarczę.
Plik: `dist/TimeCraft_Probe_0.0.1.bin` (także na Twoim Dysku Google: „TimeCraft_Probe_0.0.1.bin”).
Ryzyko: niskie. To zwykła tarcza; w razie problemu wybierz na opasce inną tarczę i usuń tę.

## Jednorazowo: Notify
1. Mi Fitness: zsynchronizuj opaskę (i zaktualizuj, jeśli proponuje).
2. Zainstaluj **Notify for Xiaomi** z Google Play.
3. W kreatorze wybierz **Xiaomi Smart Band 10** i opcję, w której **Mi Fitness zostaje główną aplikacją**.
   **Nie wybieraj „paruj bez Mi Fitness”** — resetuje opaskę.
4. Klucz (auth key) pobierz automatycznie, logując się **tym samym kontem Xiaomi** co w Mi Fitness.
5. Zezwól na Bluetooth/Urządzenia w pobliżu, lokalizację i powiadomienia.

## Instalacja (za każdym razem)
1. Pobierz plik z Dysku Google do telefonu (Pobierz → trafi do „Pobrane”).
2. Ustawienia Androida → Aplikacje → **Mi Fitness** → Uprawnienia → **Urządzenia w pobliżu → Nie zezwalaj**.
3. Ustawienia → Aplikacje → **Notify** → Urządzenia w pobliżu → **Zezwalaj**; bateria: **Bez ograniczeń**.
4. Otwórz Notify, poczekaj aż opaska będzie połączona.
5. **Watchface / Tarcze → własny plik (custom/local)** → wskaż `TimeCraft_Probe_0.0.1.bin`. Zaczynaj z Notify, nie z menedżera plików. Telefon blisko opaski do 100%.
6. Cofnij kroki 3 i 2 (Mi Fitness znów ma uprawnienie).

## Co sprawdzić i co mi odesłać
Tarcza ma 3 strony, przełączane zielonym przyciskiem **NEXT** na dole. Zrób **zdjęcie każdej strony** (telefonem, ostro, cały ekran) i wyślij mi je.

**Strona 1 — INFO:** zdjęcie. Potem zrób 20–30 kroków, wróć na tarczę i zrób drugie zdjęcie (czy liczba kroków rośnie).
**Strona 2 — GFX:** na górze ruchoma scena nocna (góry i drzewa przesuwają się z różną prędkością, migocząca pochodnia). Niżej 4 bloki trawy i 2 skaczące szmaragdy. Zdjęcie po ok. 5 s (licznik fps). Napisz, czy ruch jest płynny i czy bloki są ostre (bez rozmycia).
**Strona 3 — INPUT:** stuknij w brązowe pole kilka razy, przytrzymaj raz, przesuń palcem po nim. Zdjęcie. Sprawdź, czy polskie znaki „Zażółć gęślą” wyświetlają się poprawnie.

**Zapis:** wybierz na chwilę inną tarczę, potem wróć do PROBE. Na stronie 1 wiersz `save ... #N` — liczba N powinna wzrosnąć.

Jeśli instalacja się nie uda albo tarcza jest czarna — napisz, na którym kroku; to też cenna informacja.
