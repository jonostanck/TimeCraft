# TimeCraft Akademia: ostateczne grafiki (wersja produkcyjna)

## Cel: gra ma wyglądać dokładnie jak zaakceptowane plansze

`10_plansze_zaakceptowane/` to Twoje plansze v6 w skali 1:1 ekranu (212 × 520). Właściciel je zaakceptował: **tak ma wyglądać gra, nic nie zmieniamy w projekcie**.

Problem v6: plansze złożyłeś z **grafik koncepcyjnych**. W manifeście v6 jest wprost: „podgląd używa grafiki koncepcyjnej, nie jest dołączona jako sprite”. Do tego skalowałeś je o niecałkowite współczynniki (×1,18, ×1,36, ×2,4, ×3,7…). Dostarczone sprite'y (słownik 22 px, kształty, wskazówki, moby) są uproszczone i w grze wyglądają dużo gorzej (`30_porownanie_plansza_vs_v6.png`).

**Zadanie:** dostarczyć sprite'y, z których gra złoży **te same plansze**, bez grafik koncepcyjnych i bez niecałkowitego skalowania.

## Jak gra wyświetla grafikę (twarde zasady silnika)

- Obrazek jest wyświetlany tylko w **całkowitym powiększeniu: ×2, ×3 albo ×4**, ostro (nearest neighbour). Innego skalowania nie ma.
- **Ramki UI** (kafelki, przyciski, tablica, karty) są 9-slice: rogi ×2, środek rozciągany. Nie musisz ich rysować w każdym rozmiarze.
- Każdy obrazek ma przezroczyste tło, ostre piksele, bez wygładzania i bez półprzezroczystych krawędzi.

## Rozmiary (jeden rysunek, kilka powiększeń)

| Co | Natywny rozmiar | Gdzie i jak duże na ekranie |
|---|---|---|
| **Obrazki słownika (wszystkie 500)** i rzeczy z gry używane w zadaniach (jabłko, szmaragd, kot, krowa, kura, świnia, mleko itd.) | **24 × 24** | duży obrazek na tablicy **×4 = 96 px** (kot w LITERACH, jabłko w SŁÓWKACH, mleko w PRZYRODZIE); odpowiedzi, liczenie, karty pamięci ×2 = 48 px |
| Wskazówki zagadek (ogon, dźwięk, łapa, skrzydło, płetwa, kropla, rozmiar) | 24 × 24 | ×2, jak na planszy ZAGADKI |
| Twarze emocji (8) | 34 × 34 | ×2 = 68 px, jak na planszy UCZUCIA |
| Sytuacje (8), pory dnia i roku (8) | 24 × 24 | ×4 na tablicy, ×2 w odpowiedziach |
| Kształty 6 × 8 kolorów, 16 wełen | 20 × 20 | ×2 |
| Ikony gier (nagłówki) | 24 × 22 | ×2 |
| Miniatury gier | 18 × 18 | ×2 |
| Moby (11) | rozmiary klatek jak w v6 | ×2, jak bohater w WAGONIKU |
| Sceny, tablica, biblioteka, nauczyciel, UI | jak w v6 | ×2 |

Duży obrazek ×4 to **ten sam plik** co odpowiedź ×2. Rysujesz więc każdą rzecz raz, w 24 × 24, z detalem kota i jabłka z planszy. Kot z planszy LITERY i jabłko z planszy SŁÓWKA to dokładnie ten poziom: 24 px, 3–5 tonów na materiał, ciemny kontur, odblask.

## Jakość: wzór

- **Grafiki koncepcyjne z Twoich plansz** (kot, jabłko, mleko, szmaragd, krowa, kura, świnia) **są wzorem dla wszystkich 500 obrazków**. Każdy obrazek słownika ma mieć ten sam poziom.
- Kontur ciemny, 1 px, zamknięty. Cieniowanie 3–5 tonów, światło z lewej góry, odblaski pikselami. Obiekt wypełnia pole (co najmniej 20 z 24 px).
- Paleta i styl spójne z ikonami menu i bohaterem gry (`20_wzorzec_jakosci/`).
- Kształty, wełny, wskazówki, twarze, moby: tak jak na planszach. Nie prostsze.
- **Nigdy nie zmniejszaj rysunku filtrem.** Każdy rozmiar rysujesz pikselami na docelowej siatce.
- Nie oszczędzaj bajtów kosztem wyglądu. Pakowanie robi build gry.

## Dowód, że się zgadza (obowiązkowy)

Złóż każdą planszę z `10_plansze_zaakceptowane/` **wyłącznie z dostarczonych sprite'ów**:
- tylko powiększenia ×2 / ×3 / ×4;
- ramki jako 9-slice;
- tekst czcionką Jersey jak w v6.

Pokaż ją obok zaakceptowanej planszy: lewa „zaakceptowana”, prawa „z plików”. Muszą wyglądać tak samo. Dopuszczalne różnice: przesunięcia o kilka pikseli i rozmiar dużego obrazka 96 px zamiast 94–104 px. Jeśli prawa wygląda gorzej, popraw sprite, nie planszę.

## Kolejność

1. **Próbka:**
   - 12 obrazków słownika (4 zwierzęta, 4 jedzenie, 2 przedmioty, 2 pojazdy), każdy ×4 i ×2;
   - 2 twarze, 2 moby;
   - plansze LITERY, PRZYRODA, SŁÓWKA i PAMIĘĆ złożone z plików, obok zaakceptowanych.
2. Po akceptacji właściciela: cały zestaw i wszystkie plansze złożone z plików.

## Format dostawy

- Ta sama struktura i nazwy plików co v6 (`assets/art/...`, `manifest.json`), żeby podmiana nie wymagała zmian w kodzie.
- Słownik: `lexicon/lex_NNN.png` w 24 × 24, numeracja i słowa jak w `03_slownik_500.json` (bez zmian listy).
- Rzeczy z gry użyte w Akademii (jabłko, szmaragd, kot, krowa, kura, świnia, mleko i inne z plansz): w `items/<id>.png` 24 × 24, id jak w liście przedmiotów gry.
- Manifest: dla każdej planszy warstwy z **całkowitym** powiększeniem (`zoom: 2|3|4`) zamiast dowolnych width/height. Żadnych `items:` z grafik koncepcyjnych.
- ZIP, README z liczbą plików i sumą bajtów, plansze „zaakceptowana vs z plików”.
