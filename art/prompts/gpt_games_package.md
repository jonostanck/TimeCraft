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
5. **FORMAT GODZINY** (zostaje, decyzja właściciela): ekran rodzica z podglądu v3, w KONCIE, trzy wiersze AUTOMATYCZNIE / 24 GODZINY / 12 GODZIN, bez nowych ilustracji.
6. Ikony gier w nagłówku i na liście Akademii: jedna ikona na grę, 48 × 44 px ekranu (jak ikony działów
   menu), plus mała wersja do wierszy list i do TREŚCI, jeśli potrzebna.

## Pełny zestaw grafik, nie tylko przykłady z podglądów

Podglądy pokazują po jednym zadaniu na grę. Gra ma 16 gier po 5–6 poziomów i zadania losowane kodem, więc
pakiet musi zawierać **całe zestawy** poniżej. Wszystkie małe obrazki w jednym rozmiarze: 22 × 22 px grafiki
(44 × 44 px ekranu, jak ikony przedmiotów w grze), zapisane w pikselach grafiki: opaska powiększa je sama
(×2, a większe wersje, np. kot w LITERACH, ×4).

**Nie rysuj tego, co gra już ma albo dostanie w pakiecie przedmiotów:** przedmioty, jedzenie, kwiaty, ryby,
bloki, narzędzia i 22 rodziny zwierząt (krowa, kura, świnia, kot, pies itd.) mają własne ikony w osobnym
pakiecie przedmiotów i Akademia ich używa (liczenie, przyroda, zagadki, pamięć, logika, słówka).

Rysuj tylko to, czego tam nie ma:

1. **Ikony gier:** AKADEMIA i 16 gier (LICZENIE, RACHUNKI, MONETY, ZEGAR, KALENDARZ, WZORY, KSZTAŁTY, LITERY,
   CZYTANIE, KOLORY, PAMIĘĆ, LOGIKA, PRZYRODA, ZAGADKI, UCZUCIA, SŁÓWKA) oraz WAGONIK, RÓWNOWAGA, KOMPAS;
   każda w rozmiarze nagłówka i małym do list.
2. **500 obrazków codziennych rzeczy** do czytania, liter, rymów, sylab i słówek (słownik obrazkowy),
   w arkuszach po 50, każdy arkusz jedna kategoria:
   dom i kuchnia 60, ubrania 40, zabawki 40, pojazdy 35, szkoła i biuro 30, ciało 30, jedzenie spoza gry
   (owoce, warzywa, słodycze, potrawy) 50, przyroda i pogoda 40, miejsca i budynki 35, ludzie i zawody 30,
   instrumenty 20, sport 25, narzędzia domowe 25, zwierzęta spoza gry (słoń, żyrafa, lew, pingwin…) 40.
   Zasady: rzeczy konkretne i rozpoznawalne dla 4–8 lat z samego obrazka, krótkie słowa w PL i EN, nic, co
   jest już przedmiotem, jedzeniem, zwierzęciem, kwiatem lub rybą w grze. Do każdego arkusza lista: numer,
   nazwa PL, nazwa EN. **Rozmiar:** każdy obrazek 22 × 22 px grafiki, paleta ≤ 16 kolorów, bez cieni i
   gradientów, przezroczyste tło; opaska powiększa je sama ×2. Cel: średnio ≤ 400 B na obrazek po kompresji.
3. **Kształty:** koło, kwadrat, trójkąt, prostokąt, gwiazda, serce (6) w 8 kolorach z palety gry, oraz
   16 klocków w kolorach palety wełny (KOLORY, WZORY, KSZTAŁTY); kratka mozaiki pusta i zaznaczona.
4. **UCZUCIA:** twarz bohatera w 8 minach (radość, smutek, złość, strach, zdziwienie, zmęczenie, spokój,
   duma) i 8 małych scenek dla dzieci, które jeszcze nie czytają (prezent, zgubiona zabawka, przewrócona
   wieża, ciemny pokój, nowy kolega, sen, wygrana, kłótnia).
5. **ZEGAR i KALENDARZ:** tarcza, wskazówki i oś osobno; pory dnia (rano, południe, wieczór, noc), pory
   roku (4), pogoda (słońce, chmury, deszcz, śnieg), pusta kartka kalendarza, znaczniki dni.
6. **RACHUNKI i MONETY:** pusta moneta w 3 wielkościach (na 1, 2, 5), ciężarek pusty w 2 wielkościach, waga
   (podstawa, belka, szalki), pizza: pusty talerz i kawałki ½, ⅓, ¼, ⅛ (z obrotem kodem), słupek wykresu i oś
   (poziom 6: proste wykresy), stragan.
7. **PAMIĘĆ:** rewers karty, pusta karta, 3 klatki odwracania.
8. **LOGIKA:** pola siatki (trawa, kamień, ścieżka, woda), bohater z góry w 4 kierunkach, flaga, strzałki.
9. **ZAGADKI i PRZYRODA — symbole wskazówek (12):** dźwięk, dom (gdzie mieszka), talerz (co je), kropla
   (co daje), ogon, łapa, skrzydło, płetwa, kolor, rozmiar, „prawda” i „fałsz”.
10. **Nauczyciel:** spoczynek, wskazuje, cieszy się, myśli (pełne klatki tej samej wielkości).
11. **WAGONIK:** wszystkie 11 mobów (zombie, pająk, szkielet, gluciak, szroniak, creepy, piaskun, utopek,
    zefir, żarek, wanderman — wygląd i nazwy wg naszej listy, bez smoka), każdy 2 klatki ruchu i 1 trafienia;
    bohater w wagoniku: jazda, skok, schylanie, miecz; wszystkie kawałki trasy; tło jaskini jako warstwy.
12. **Wspólne:** iskra (3–4 klatki), ptaszek, krzyżyk, gwiazdki pełna i pusta (dwa rozmiary), kłódka,
    segmenty postępu, pasek XP, przyciski i ramki z listy v3.

Jeśli w trakcie pracy zobaczysz, że jakaś gra potrzebuje czegoś spoza tej listy, dorysuj to i dopisz w
README z uzasadnieniem.

## Na koniec

- Sprawdź każdy board z maską pigułki: nic poza tłem #1D1828 w wyciętych rogach.
- Napisz w README, które elementy są wspólne dla wielu ekranów, i listę ekranów z assetami, których używają.
