# UCZUCIA: arkusz sytuacji (właściciel 2026-12-18: dużo więcej obrazków sytuacyjnych, ale zrozumiałych)

Jeden arkusz PNG z przezroczystym tłem, w stylu arkuszy słownika, np. „Pikselowy atlas zabawek dla dzieci” (`art/source/academy/lexicon/owner/`): gruby ciemny kontur, cieniowanie, czytelne kolory.

## Zasady

- **Układ:** 5 kolumn, 8 rzędów, 40 obrazków w kolejności z listy. Odstępy między nimi przezroczyste, żaden obrazek nie dotyka sąsiada. Nie musi to być równa siatka.
- **Jeden obrazek, jedna oczywista przyczyna uczucia.** Dziecko 4–8 lat ma ją rozpoznać od razu, z obrazka 44 × 44 px na opasce.
- **Bez twarzy, które pokazują to uczucie.** Dziecko samo ma odgadnąć, co się czuje. Postać może być pokazana od tyłu, z daleka, albo może jej nie być wcale.
- Bez tekstu i bez napisów.
- Tło przezroczyste, bez cienia pod obrazkiem.

## Lista (rząd po rzędzie)

1. **RADOŚĆ:**
   - tort urodzinowy z zapalonymi świeczkami
   - kolorowa karuzela
   - piesek skaczący na powitanie przy drzwiach
   - kolorowe baloniki i serpentyny
   - plaża z wiaderkiem i łopatką w słońcu
2. **SMUTEK:**
   - lody upuszczone na ziemię
   - pęknięty balon (sznurek i strzępki)
   - latawiec zaplątany wysoko na drzewie
   - złamana kredka i podarty rysunek
   - auto odjeżdżające, a za nim ręka machająca na pożegnanie
3. **ZŁOŚĆ:**
   - dwie ręce wyrywające sobie jednego misia
   - rysunek pomazany cudzą kredką
   - zamek z piasku rozdeptany butem
   - wieża z klocków przewrócona ręką innego dziecka
   - podarta ulubiona książka
4. **STRACH:**
   - duży pies szczerzący zęby i szczekający
   - pająk zjeżdżający na nitce
   - błyskawica nad domem w nocy
   - ciemny las z parą świecących oczu
   - bardzo wysoka drabina nad przepaścią
5. **ZDZIWIENIE:**
   - królik wychodzący z kapelusza magika
   - pajacyk wyskakujący z pudełka
   - ogromna dynia obok małej
   - śnieg za oknem latem (słońce i śnieg naraz)
   - prezent otwarty, a w nim mały piesek
6. **ZMĘCZENIE:**
   - plecak u stóp wysokiej góry, krętej ścieżki
   - łóżko z poduszką i księżycem w oknie
   - stos książek i lampka późnym wieczorem
   - rower po długiej trasie, pusta butelka wody
   - zegar z księżycem i rozrzucone zabawki
7. **SPOKÓJ:**
   - hamak między dwoma drzewami
   - wędka nad cichym jeziorem
   - kot śpiący na kocyku
   - kubek kakao i książka przy kominku
   - łódka na spokojnej wodzie o zachodzie
8. **WSTRĘT:**
   - zgniłe jabłko z muchami
   - śmierdząca skarpeta (zielone kreski zapachu)
   - błoto rozlane w talerzu zupy
   - przepełniony kosz ze śmieciami i muchą
   - robak wychodzący z kanapki

## Po dostarczeniu

Arkusz trafia do `art/source/academy/emotion/owner/situations.png`. Wycina go `tools/lexicon_cut.py` (5 kolumn, 40 obrazków). Każdy obrazek jest cały, bez sąsiadów, a test `tools/lexicon_check.py` sprawdza go co do piksela.
