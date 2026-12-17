# TimeCraft — Światy, Panel rodzica, Przerwa
Rozszerzenie menu v7. Wszystkie podglądy mają 212×520 px. Bez tekstu w sprite'ach, bez antyaliasingu na grafice. Napisy w podglądach używają Jersey10 i Jersey20 (licencje w `fonts/`); w grze należy rysować je dynamicznie.

## Struktura
- `boards/`: podglądy ekranów, PL/EN według briefów; PIN wejście / ustawienie / powtórzenie; panel rodzica, czas gry, konto, miasto, treści, postępy; trzy strony światów i modal blokady; ekran przerwy.
- `assets/art/`: natywne sprite'y 1 art px = 2 px urządzenia. Skala 2× wyłącznie nearest-neighbor.
- `assets/screen/`: dokładnie te same sprite'y gotowe w rozmiarze ekranu, nie skalować ponownie. Wybierz **jeden** zestaw do integracji, nie oba.
- `manifest.json`: rozmiary, współrzędne, kolejność warstw, przykładowe napisy i pozycje.
- `*_preview.png`: plansze podglądowe, nie pakować do firmware.

## Implementacja
- Ramki wyprowadzone z assetów v7 przez zachowanie narożników i powielanie środkowej kolumny/wiersza. Panel 188×56 i warianty, pozostałe formaty oraz przycisk 120×46. 
- Tekst renderowany w grze; podglądy pokazują przykładowy odblokowany las, równiny jako aktywny świat, przykładowe wartości XP, miasta, postępy i ustawienia. Treści zawierają 17 głównych działów z menu, w tej samej kolejności na trzech stronach; nie zawierają biomów.
- Zasada maski ekranu: półelipsy 106×100 (środek y=100 i 420), pełna szerokość pomiędzy nimi. W narożnikach wyłącznie #1D1828. 
- Przerwa: pojedyncza spokojna scena (bez animacji). Źródłem wyglądu postaci była załączona w rozmowie dzienna referencja watchface, nie plik render_day.png z repozytorium (nie był dostępny). Przykładowy czas 13:45 i 29 minut; gra wyświetla docelową godzinę i pełne minuty, bez sekund.
- Pasek XP: `xp_bar.png` + powielana kolumna `xp_fill_column.png`. Oblicz długość w runtime. Wykres ostatnich siedmiu dni z liczbami nad słupkami i regułę nagłówka rysuj programowo.
- PNG w podglądach nie są gotowymi interaktywnymi ekranami; to materiały wdrożeniowe.

## Zmiany w v2
- 11 nowych płaskich, kwadratowych miniatur biomów zamiast izometrycznych bloków. 
- Nowe, bogatsze grafiki nagłówków i odpowiadające im ikony listy panelu rodzica. Ikonę globu i zębatki zachowano bez zmian z menu v7.
- Przerwa: bliższy kadr inspirowany preferowaną referencją, nowa klepsydra i turkusowy wariant koloru ramki czasu. Geometria ekranów i rozmiary assetów pozostają takie jak w v1.
- Wygenerowane ilustracje zostały dopasowane do siatki 1 art px = 2 px ekranu, z binarną alfą i bez wygładzania. Nowe grafiki są statyczne.

## Zmiany w v3 – panel rodzica
- TREŚCI: 17 przełączników działów menu, trzy strony, bez USTAW. i bez mieszania z biomami. Wymaga jedynie istniejących miniatur menu oraz nowej kompaktowej ramki. Wyłączenie blokuje wejście do działu, nie usuwa stanu gry.
- POSTĘPY: cztery strony, wszystkie dotyczą ostatnich 7 dni (z dzisiaj). Suma i średnia czasu oraz wartości dzienne w minutach; liczniki czynności w wielu działach. Wartości są wyłącznie przykładem.
- CZAS GRY: wcześniejsza niejednoznaczna BLOKADA to teraz WSTRZYMAJ GRĘ (do ręcznego odwołania).
- KONTO: BLOKADA USTAWIEŃ / PIN · ZMIEŃ PIN. PIN wymagany przy każdym wejściu do ustawień; zmiana możliwa tylko po prawidłowym PIN. Reset postępu w chronionej sekcji wymaga potwierdzenia dwa razy.
- Nie wprowadzaj uniwersalnego PIN-u, resetu PIN bez uwierzytelnienia ani oczywistego przycisku resetu w ekranie blokady. W razie zapomnienia PIN odzyskanie wyłącznie przez procedurę resetu dostępną właścicielowi urządzenia, jeżeli platforma pozwala bezpiecznie usunąć stan aplikacji. Reset jest destrukcyjny; konieczne potwierdzenie zachowania urządzenia i ponowne ustawienie PIN przed grą. 
- Dokładna specyfikacja dla implementacji: parent-panel-v3.md.
