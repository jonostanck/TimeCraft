# TimeCraft — pakiet produkcyjny: Akademia i gry zręcznościowe (polecenie dla GPT)

Wklej do tej samej rozmowy z GPT, w której powstały podglądy v3, i dołącz pliki z folderu `tmp/gpt_gry_pakiet`:
01–06 Twoje podglądy v3, 07 Twoja lista assetów v3, 08 README pakietu sekcji v3 (wzór formatu pakietu).

---

Podglądy v3 (6 plansz, 30 ekranów) i lista assetów v3 są **zaakceptowane**: gra ma wyglądać dokładnie tak.
Przygotuj teraz **pakiet produkcyjny** w tym samym formacie co pakiet „Światy, Panel rodzica, Przerwa” v3
(README w załączniku): z niego zaprogramujemy wszystkie ekrany.

## Format pakietu (jak v3)

- `boards/`: każdy ekran osobno jako PNG 212 × 520 (PL i EN), z przykładowym tekstem, wierny podglądom v3.
- `assets/art/`: każdy element jako osobny PNG w natywnych pikselach grafiki (1 px grafiki = 2 × 2 px ekranu),
  przezroczystość binarna, bez antyaliasingu, bez tekstu. Tylko ten jeden zestaw (2× zrobimy sami,
  nearest-neighbor).
- `manifest.json`: dla każdego assetu nazwa, rozmiar w px grafiki i ekranu; dla każdego ekranu lista warstw:
  asset, pozycja x, y na ekranie, kolejność, oraz przykładowe napisy z pozycją, fontem (Jersey 10 / Jersey 20),
  rozmiarem i kolorem; dla animacji klatki, kolejność i czas klatki.
- `README.md`: struktura, zasady składania ekranów, zmiany względem podglądów.

## Zasady, których pilnujemy (obowiązkowe)

- Wszystko z Twojej listy v3 i jej „Reguł układu v3” (pas ściany y 92–132 z postępem, bezpieczne pole tablicy
  x 28–184, odpowiedzi 48 × 44 przy x 28 / 82 / 136, odpowiedzi słowne 152 × 40, pigułka, nagłówek, WRÓĆ
  120 × 46 przy x 46, y 440).
- **Zadania tworzy kod:** każda rzecz z zadań to osobny, mały asset (szmaragd, jabłko, klocek, kształty,
  moneta z pustym polem, ciężarek z pustym polem, ćwiartka pizzy i pusty sektor, karty, kratki mozaiki,
  ilustracje słów, zwierzęta, wskazówki zagadek, twarze bohatera z różnymi minami, wskazówki zegara i igła
  kompasu osobno). Żadnych gotowych zadań w grafice. Tablica i dymek składane z narożników, krawędzi i
  wypełnienia (9-slice), żeby gra dopasowała je do treści.
- **Jak najmniej bajtów, bez widocznej straty:** tło sceny to osobne części zamiast jednego obrazu na cały
  ekran tam, gdzie się da: powtarzalny wzór kamiennej ściany (kafel), regał biblioteki i okno jako osobne
  elementy, nauczyciel z biurkiem i globusem jako jeden element na dole. Jedna scena biblioteki i jedna
  scena klasy z nauczycielem dla wszystkich gier, które ich używają. Paleta jak najmniejsza (najlepiej
  ≤ 32 kolory na obrazek). Animowane elementy jako paski klatek o tym samym rozmiarze, przycięte do treści.
  Podaj w README rozmiar każdego pliku i sumę.
- Tylko Jersey 10 i Jersey 20 w podglądach; żadnych słów, liter ani cyfr w grafice (również N/S/E/W na
  kompasie, cyfry na zegarze i monetach: rysuje je gra). Wyjątek: kreski podziałki na tarczy.
- Pixel art oryginalny, bez nazw, logo i tekstur Minecrafta, bez smoka.

## Zmiany względem podglądów v3

1. **TREŚCI — wybór gier Akademii (nowe, od właściciela):** w panelu rodzica, w wyglądzie TREŚCI v3, lista
   wszystkich 16 gier Akademii z ikoną i przełącznikiem (jak przełączniki działów), na 4 stronach po 4–5
   wierszy, z pagerem; wejście z wiersza AKADEMIA: WYBÓR GIER w TREŚCIACH. Wyłączona gra znika z listy
   Akademii dziecka. Dodaj boardy PL i EN.
2. **WIEK DZIECKA:** wartości 4–5 / 6 / 7–8 / 9–10 (tak jak w podglądzie: wiersz z − +, panel z zakresem
   gier i poziomów rysowanym przez grę).
3. **SŁÓWKA** tylko w wersji polskiej: na boardach EN tej gry nie ma.
4. **KOMPAS:** jeśli opaska nie poda kierunku świata, gra będzie ćwiczeniem z wirtualną orientacją
   strzałkami; ta sama grafika ma działać w obu wariantach.
5. **FORMAT GODZINY:** [właściciel potwierdza przed wysłaniem: zostaje albo usuń ten punkt] ekran rodzica
   z podglądu v3, w KONCIE, trzy wiersze AUTOMATYCZNIE / 24 GODZINY / 12 GODZIN, bez nowych ilustracji.
6. Ikony gier w nagłówku i na liście Akademii: jedna ikona na grę, 48 × 44 px ekranu (jak ikony działów
   menu), plus mała wersja do wierszy list i do TREŚCI, jeśli potrzebna.

## Na koniec

- Sprawdź każdy board z maską pigułki: nic poza tłem #1D1828 w wyciętych rogach.
- Napisz w README, które elementy są wspólne dla wielu ekranów, i listę ekranów z assetami, których używają.
