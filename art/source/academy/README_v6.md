# TimeCraft — Akademia i gry zręcznościowe, pakiet produkcyjny v6

Ekran docelowy: **212 × 520 px**, języki PL / EN. Pakiet rozdziela grafikę, dane, przykładowe teksty oraz stany interfejsu. Nie jest skompilowaną grą ani firmware'em opaski.

## 1. Struktura

- `boards/pl/` — polskie podglądy poszczególnych ekranów, składane z manifestu.
- `boards/en/` — angielskie odpowiedniki, bez gry SŁÓWKA.
- `reference_v3/` — 30 oryginalnych, zaakceptowanych ekranów PL, wyciętych bez zmiany układu z przedstawionych plansz v3. To wzorzec estetyki; nie pakować do firmware. Ekrany produkcyjne odtwarzają ten układ przy pomocy osobnych elementów; nie są pikselową kopią tych referencji w każdym detalu.
- `assets/art/` — tylko natywne sprite'y PNG. Jeden piksel grafiki = 2 × 2 piksele urządzenia. Brak zestawu `assets/screen/`, żeby uniknąć dublowania grafiki. Własne ikony nagłówków mają 24 × 22 px grafiki (48 × 44 ekranu); miniatury 18 × 18 px grafiki. Słownik i małe ilustracje zadań mają 22 × 22 px grafiki. Moby mają zróżnicowane siatki (głównie 22×26, z szerszym pająkiem i wyższym Wandermanem); głowy emocji 34×34. W obu przypadkach zachowana jest wspólna skala piksela grafiki, bez antyaliasingu. Elementy UI, karty, siatki, tarcze i klatki animacji mają rozmiary wynikające z przeznaczenia.
- `lexicon/lexicon.json` — stabilne ID, kolejność i nazwy PL/EN wszystkich 500 pojęć; `lexicon/source_words.md` — lista właściciela; 14 kategorii z osobnymi arkuszami PNG i pełnymi podpisami.
- `manifest.json` — plik, rozmiar i liczba bajtów każdego assetu, aliasy współdzielonych ilustracji, kolejność warstw ekranów, pozycje, skale, ujęcia klatek sprite sheetów, przykładowe teksty, fonty, kolory oraz animacje. Współrzędne ekranów w pikselach ekranu, wycinki sprite'ów w natywnych pikselach grafiki; prostokąt crop ma postać [x0, y0, x1, y1], prawy i dolny brzeg wyłączne.
- `fonts/` — Jersey 10 / Jersey 20 z licencjami OFL.
- `previews/` — arkusze aktualnej grafiki oraz podgląd w docelowej skali. Nie pakować do firmware.
- `tools/render_from_manifest.py` — działający kompozytor demonstracyjny Python/Pillow; `tools/verify.py` — kontrola formatu pakietu i zgodności z listą. To narzędzia pomocnicze, nie kod gry na opaskę.

## 2. Zasady składania

1. Używać `assets/art` z filtrowaniem nearest-neighbor. PNG są indeksowane, z przezroczystością binarną. Powiększenie ×2 na urządzeniu; większe ilustracje ×4 lub według wymiarów warstwy. Nigdy nie skalować UI płynnie z filtrem bilinear.
2. Stałe tło i maska pigułki: kolor #1D1828; półelipsy w górze i dole (promienie 106×100), pełna szerokość pomiędzy nimi. Żaden piksel w maskowanych narożnikach nie może być innego koloru.
3. Nagłówek wspólny dla menu. Linia y=90, ściana postępu y=92–132. Kropki na ścianie (nie na ramie); zmienne n/5. W plenerze licznik na tle nad sceną, w zręczności nałożony na scenę. Wersja PL przykładowo 3 / 5; EN również 3 / 5.
4. Tablica składana z czterech niezależnych narożników, dwóch krawędzi poziomych, dwóch pionowych oraz wypełnienia zielonego/fioletowego. Wysokość zmieniaj przez środkowy segment (nie przez rozciąganie nauczyciela). `ui/tile` i `ui/bubble` to 9-slice, insets 4 px grafiki; dymek ma dodatkowy oddzielny ogonek. Zostaw bezpieczne pole x=28–184; tekst nie dotyka drewna. Odpowiedzi liczbowe 48×44 przy x=28/82/136, słowne 152×40 po jednej w rzędzie. W długich tekstach łamanie na naturalnych granicach słów i zwarta interlinia. WRÓĆ 120×46 przy x=46, y=440. Pola dotyku co najmniej 40×40; pager ma swój obszar 30×30.
5. Tablice i wszystkie obiekty zadań pozbawione dynamicznego tekstu. Napisy i wszystkie liczby rysuje kod Jersey 10 / Jersey 20. Położenie tekstu w manifest: x według align, y = środek widocznego glifu; rozmiar fontu w px ekranu. Nie wypalaj cyfr na tarczy, monetach czy ciężarkach; N/E/S/W kodem. Zegar: wskazówki i igła kompasu obracane niezależnie wokół osi z manifestu.
6. Te same grafiki ściany, tablicy, wyposażenia i biblioteki wykorzystywane wielokrotnie. Biblioteka = lewy regał + okno/środek + prawy regał, bez rozciągania postaci czy wyposażenia. Dolna scena klasy w podglądzie zachowuje zaakceptowane tło; do stanów dynamicznych służy wycięty nauczyciel, biurko i globus w 4 równych klatkach na tle powtarzalnej ściany. Klatki spoczynek/wskazanie/radość/myślenie wybiera kod zgodnie z kontekstem. Zręcznościówki bez obramowania pola gry: scena wypełnia obszar pod nagłówkiem. Tła jaskini, łąki i straganu są współdzielone, a jaskinia ma dodatkowe moduły do przewijania. Moduły jaskini wymagają dopasowania łączeń przy implementacji scrollingu; statyczne `scene/cave` służy do zachowania wyglądu v3.
7. Jasne zielone zaznaczenie + ptaszek dla dobrej odpowiedzi, czerwony stan i możliwość ponowienia przy błędnej; wariant podpowiedzi przygasza błędną opcję. Gwiazdki tylko na liście gier i ukończonych poziomach, nie na ekranie KONIEC RUNDY. Rozmiary 10×10 i 14×14 px ekranu osiągnięto siatką 2×2 (bez dodatkowego zestawu 1-pikselowego). XP ma pasek + wypełnienie rzeczywistą proporcją, np. 40 / 60 = 2/3.
8. Animacje są sprite sheetami z równą wielkością klatki. Manifest wskazuje crop i frame_ms (czas klatki) albo stany wybierane przez logikę gry. Nie przechowuj osobno tych samych klatek w dwóch skalach. Dla ciosu użyj hit_frame; dla jazdy, skoku, schylania i miecza odpowiedniego stanu; dla nauczyciela pose. Nie animuj wielokrotnie tej samej palety bez potrzeby.

## 3. Panel rodzica, języki i zachowanie gier

- TREŚCI: osobne przełączanie całej Akademii (zachowane z wcześniejszego panelu) oraz wiersz AKADEMIA → WYBÓR GIER. Nowy podpanel wyglądający jak TREŚCI v3: strony 1–4 po 4 pozycje; EN strona 4 ma 3. Wyłączenie gry usuwa ją z listy dziecka bez kasowania postępu. To nowy podpanel do dołączenia do istniejących stron TREŚCI, nie zamiennik wszystkich siedemnastu działów.
- KONTO: wejścia WIEK DZIECKA i FORMAT GODZINY. Wiek jako 4–5 / 6 / 7–8 / 9–10. Makieta pokazuje 6 lat, poziomy 1–3 jako przykład. Finalna macierz trudności dla wieku nie była ustalona; bez samowolnego blokowania poziomów.
- FORMAT GODZINY: AUTO (ustawienie systemowe zegarka jeśli API pozwala, inaczej region miasta), 24 h i 12 h ręcznie. Ręczna opcja ma pierwszeństwo. Dla Polski domyślne 24 h w zastępstwie. Przy odczycie wskazówek zegara w formacie 24 h podaj porę dnia, np. PO POŁUDNIU, aby rozstrzygnąć 03:30 a 15:30.
- KOMPAS: prawdziwy kierunek jeśli opaska potrafi go zwrócić, w przeciwnym razie identyczny ekran z wirtualną orientacją sterowaną strzałkami. Nie nazywaj wirtualnego kierunku pomiarem fizycznej północy.
- SŁÓWKA wyłącznie w polskiej wersji; 500 obrazów dostępnych obu językom w pozostałych grach.
- UCZUCIA: osiem wyraźniej zróżnicowanych min bohatera (radość, smutek, złość, strach, zdziwienie, zmęczenie, spokój i wstręt) oraz osiem dotychczasowych obrazków sytuacji dla dzieci nieczytających. Odpowiedzi słowne (nie powtarzanie tej samej miny). Ilustracje części ciała mają proste oznaczenia kolorystyczne; subtelne różnice, np. brew/rzęsy/ucho, warto sprawdzić w rzeczywistej skali z dzieckiem.

## 4. Podział zestawów grafiki

- `icons/` — komplet ikon 16 gier, Akademii i 3 zręcznościówek oraz pomocnicze ikony wagi i ułamków.
- `shapes/` — 6 figur × 8 kolorów, 16 barw wełny, 2 stany mozaiki. 
- `emotion/` — 8 emocji w siatce 34×34, 8 dotychczasowych sytuacji. Brązowe włosy bez niebieskiej opaski; zróżnicowane brwi, oczy i usta. Wstręt zastępuje dumę; emotion_catalog w manifeście zawiera etykiety PL/EN.
- `time/` — tarcze, oddzielne wskazówki, oś, igła, kalendarz i znaczniki, 4 pory dnia i 4 pory roku. Pogoda odwołuje się do wspólnego słownika zamiast duplikować te same PNG.
- `math/` — 3 rozmiary pustych monet, 2 formaty ciężarków, waga w trzech modułach, pusty talerz, sektory pizzy i puste sektory dla 1/2, 1/3, 1/4, 1/8; oś i słupek wykresu. Sektory obracać kodem.
- `memory/`, `logic/`, `clues/` — karty bez napisów, przewracanie kart, płytki siatki, bohater w 4 kierunkach, flaga, 12 symboli wskazówek (część jako alias do wspólnych ikon/słownika).
- `teacher/` — cztery pełne pozy nauczyciela z biurkiem i globusem.
- `arcade/`, `animation/` — tło/moduły wagonika, 11 mobów × 3 klatki w watchface_mobs/, cztery stany jazdy, latarnia, belka, luka, podpora, podjazd, ruchoma deska, kryształ; chód bohatera i efekty wspólne.
- `ui/`, `fx/`, `scene/` — wspólny UI i sceny (zamiast niezależnej grafiki tła dla każdej minigry). Iskry zapakowane w pasek animacji.
- `lexicon/` — dokładnie 500 nowych ilustracji. Żadne słowo nie zostało zamienione na inne.

## 5. Zależności i decyzje wdrożeniowe

Nie dołączam właściwego pakietu przedmiotów, ponieważ użytkownik wskazał, że powstaje oddzielnie. W manifest `external_assets` przechowuje wymagane ID (szmaragd, jabłko, kot, krowa, kura, świnia, mleko), a podglądy używają ich koncepcyjnych odpowiedników. W finalnej grze mapuj `items:...` na faktyczne pliki przedmiotów. Słownik obejmuje dokładnie listę właściciela, nawet jeśli po otrzymaniu końcowego items.md ujawni się kolizja; wtedy odwołaj się do już istniejącego assetu i usuń duplikat. Nie powtarzaj ikon przedmiotów wyłącznie po to, aby narysować zadanie. Odwołania w `aliases` nie są dodatkowymi PNG.

Wersja v4 zastępuje oba wcześniejsze warianty jedną dopracowaną, kanciastą estetyką TimeCraft, z bogatszymi detalami i wyraźnymi paletami na natywnej siatce. To własne projekty, a nie odtworzenie modeli, tekstur ani sprite’ów innej gry. Zefir to obłokowy golem z kończynami, bez ogona; Wanderman ma świecące fioletowe oczy. 11 sprite sheetów ma klatki o rozmiarze 20–26 px szerokości i 16–34 px wysokości, maksymalnie 32 indeksy koloru łącznie z przezroczystością. Dokładne wielkości i punkt podparcia w manifeście. Dwa kroki i klatka trafienia; stare identyfikatory mobów wskazują te same nowe paski (bez duplikatów PNG). Używaj wspólnej całkowitej skali z bohaterem i zwierzakami. Podglądy: previews/emotions_refined.png (5×), previews/mobs_refined.png (4×) i previews/target_scale_v4.png (1:1 rzeczywisty ekran, miny wyświetlane 2×). Wersja v5 zmienia wyłącznie Creepy’ego: zielony mineralny stwór z jasną szczeliną energii (zamiast motywu liści). Pozostałe sprite’y i ekrany są niezmienione względem v4. Wersja v6 doskonali wyłącznie Creepy’ego: szersza czytelna twarz, mniej detali mineralnych, mocniejszy kontrast. Pozostałe postacie i wszystkie ekrany są niezmienione. Wersje v3–v5 pozostają osobnymi archiwami.

Podglądy są statyczne, z przykładowymi danymi, nie potwierdzają działania czujników, mechaniki gry, bezpieczeństwa PIN czy wydajności na fizycznej opasce. Reagowanie na dotyk, przydział XP, losowanie zadań, uprawnienia rodzica i sensor API implementuje kod. Przy wdrażaniu zweryfikuj wszystkie sceny na realnej opasce.

## 6. Uruchomienie kontroli

W katalogu pakietu, w Pythonie 3 z Pillow:

```sh
python tools/verify.py
python tools/render_from_manifest.py --items-dir /ścieżka/do/sprite_ów_przedmiotów --out /ścieżka/do/renderów
```

W katalogu zewnętrznych rzeczy kompozytor oczekuje PNG o nazwach z pola external_assets (np. apple.png, emerald.png) w natywnej skali. PNG referencyjne i przykładowe podglądy działają bez tego pakietu. Narzędzie verify sprawdza liczbę i dokładną kolejność słów, rozmiary i palety wszystkich obrazów, binarną alfę, zgodność rozmiarów i bajtów z manifestem, odwołania warstw, maskę pigułki i klatki animacji. Nie sprawdza subiektywnej jakości dydaktycznej, płynności gry ani prawdziwej wydajności opaski.

## 7. Lista ekranów i wykorzystywanych assetów

- **academy** (PL/EN): `icons/academy`, `scene/wall_tile`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `ui/tile`, `icons/count_mini`, `ui/star_5_full`, `ui/star_5_empty`, `icons/math_mini`, `icons/coins_mini`, `ui/locked`, `icons/clock_mini`, `ui/padlock`, `ui/f_pager_disabled`, `ui/g_left_disabled`, `ui/f_pager`, `ui/g_right`, `ui/f_back`, `ui/g_back`.
- **level** (PL/EN): `icons/clock`, `scene/wall_tile`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `ui/tile`, `ui/star_7_full`, `ui/gold`, `ui/locked`, `ui/padlock`, `ui/f_back`, `ui/g_back`.
- **correct** (PL/EN): `icons/math`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `items:apple`, `ui/tile`, `ui/green`, `ui/check`, `ui/f_back`, `ui/g_back`.
- **hint** (PL/EN): `icons/count`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `items:emerald`, `ui/locked`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **round_end** (PL/EN): `icons/academy`, `scene/wall_tile`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `ui/xp_bar`, `ui/f_ok`, `ui/f_back`, `ui/g_back`.
- **age** (PL/EN): `ui/p_content_header`, `ui/tile`, `ui/g_minus`, `ui/g_plus`, `icons/academy`, `ui/f_back`, `ui/g_back`.
- **count** (PL/EN): `icons/count`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `items:emerald`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **math** (PL/EN): `icons/math`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `items:apple`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **weight** (PL/EN): `icons/weight`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `math/scale_beam`, `math/scale_base`, `math/scale_pan`, `math/weight_18`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **fractions** (PL/EN): `icons/fractions`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_green`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/teacher_point`, `math/plate`, `math/pizza_2`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **coins** (PL/EN): `icons/coins`, `scene/market`, `ui/dot_on`, `ui/dot_off`, `items:apple`, `ui/gold`, `ui/tile`, `math/coin_15`, `ui/f_back`, `ui/g_back`.
- **clock** (PL/EN): `icons/clock`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `time/clock_face`, `time/hour_hand`, `time/minute_hand`, `time/pivot`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **clock_set** (PL/EN): `icons/clock`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `time/clock_face`, `time/hour_hand`, `time/minute_hand`, `time/pivot`, `ui/tile`, `ui/arrow_left`, `ui/arrow_right`, `ui/check`, `ui/f_back`, `ui/g_back`.
- **calendar** (PL/EN): `icons/calendar`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `time/calendar_card`, `time/day_0`, `time/day_1`, `time/day_2`, `time/day_3`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **patterns** (PL/EN): `icons/patterns`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `shapes/square_red`, `shapes/triangle_blue`, `ui/tile`, `shapes/circle_yellow`, `ui/f_back`, `ui/g_back`.
- **shapes** (PL/EN): `icons/shapes`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `shapes/mosaic_empty`, `shapes/wool_03`, `shapes/wool_14`, `shapes/wool_04`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **time_format** (PL/EN): `ui/p_time_header`, `ui/green`, `ui/check`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **letters** (PL/EN): `icons/letters`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `items:cat`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **reading** (PL/EN): `icons/reading`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `ui/bubble`, `ui/tile`, `items:cat`, `lexicon/lex_301`, `ui/f_back`, `ui/g_back`, `ui/bubble_tail`.
- **colors** (PL/EN): `icons/colors`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `ui/tile`, `shapes/wool_14`, `shapes/wool_03`, `ui/f_back`, `ui/g_back`.
- **memory** (PL/EN): `icons/memory`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `ui/gold`, `items:apple`, `ui/tile`, `memory/card_back`, `shapes/star_yellow`, `ui/f_back`, `ui/g_back`.
- **logic** (PL/EN): `icons/logic`, `scene/meadow`, `ui/dot_on`, `ui/dot_off`, `logic/grass`, `logic/stone`, `logic/flag`, `logic/hero_up`, `ui/tile`, `ui/arrow_up`, `ui/arrow_right`, `ui/arrow_down`, `ui/f_back`, `ui/g_back`.
- **nature** (PL/EN): `icons/nature`, `scene/meadow`, `ui/dot_on`, `ui/dot_off`, `items:milk`, `ui/tile`, `items:cow`, `items:chicken`, `items:pig`, `ui/f_back`, `ui/g_back`.
- **riddles** (PL/EN): `icons/riddles`, `scene/meadow`, `ui/dot_on`, `ui/dot_off`, `clues/tail`, `items:milk`, `clues/sound`, `ui/tile`, `items:cat`, `items:cow`, `items:pig`, `ui/f_back`, `ui/g_back`.
- **feelings** (PL/EN): `icons/feelings`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `emotion/sad`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **words** (PL): `icons/words`, `scene/wall_tile`, `ui/dot_on`, `ui/dot_off`, `scene/board_top_left_corner`, `scene/board_top_edge`, `scene/board_top_right_corner`, `scene/board_left`, `scene/board_purple`, `scene/board_right`, `scene/board_bottom_left_corner`, `scene/board_bottom_edge`, `scene/board_bottom_right_corner`, `scene/library_left`, `scene/library_window`, `scene/library_right`, `items:apple`, `ui/tile`, `ui/f_back`, `ui/g_back`.
- **cart** (PL/EN): `icons/cart`, `scene/cave`, `arcade/heart`, `animation/cart_actions`, `watchface_mobs/zombie`, `items:emerald`, `arcade/rail`, `arcade/support`, `ui/tile`, `ui/arrow_up`, `ui/arrow_down`, `ui/sword_action`, `ui/f_back`, `ui/g_back`.
- **balance** (PL/EN): `icons/balance`, `scene/balance`, `arcade/fulcrum`, `arcade/plank`, `arcade/crystal`, `ui/tile`, `ui/arrow_left`, `ui/arrow_right`, `ui/f_back`, `ui/g_back`.
- **compass** (PL/EN): `icons/compass`, `scene/meadow`, `time/compass_face`, `time/needle`, `time/pivot`, `ui/tile`, `ui/arrow_left`, `ui/arrow_right`, `ui/f_back`, `ui/g_back`.
- **game_end** (PL/EN): `icons/cart`, `scene/cave`, `animation/cart_actions`, `ui/tile`, `items:emerald`, `logic/flag`, `ui/15_trophies`, `ui/green`, `ui/f_back`, `ui/g_back`.
- **parent_academy_1** (PL/EN): `ui/p_content_header`, `ui/tile`, `icons/count_mini`, `ui/switch_on`, `icons/math_mini`, `icons/coins_mini`, `icons/clock_mini`, `ui/f_pager_disabled`, `ui/g_left_disabled`, `ui/f_pager`, `ui/g_right`, `ui/f_back`, `ui/g_back`.
- **parent_academy_2** (PL/EN): `ui/p_content_header`, `ui/tile`, `icons/calendar_mini`, `ui/switch_on`, `icons/patterns_mini`, `icons/shapes_mini`, `icons/letters_mini`, `ui/f_pager`, `ui/g_left`, `ui/g_right`, `ui/f_back`, `ui/g_back`.
- **parent_academy_3** (PL/EN): `ui/p_content_header`, `ui/tile`, `icons/reading_mini`, `ui/switch_on`, `icons/colors_mini`, `icons/memory_mini`, `ui/switch_off`, `icons/logic_mini`, `ui/f_pager`, `ui/g_left`, `ui/g_right`, `ui/f_back`, `ui/g_back`.
- **parent_academy_4** (PL/EN): `ui/p_content_header`, `ui/tile`, `icons/nature_mini`, `ui/switch_on`, `icons/riddles_mini`, `icons/feelings_mini`, `icons/words_mini`, `ui/f_pager`, `ui/g_left`, `ui/f_pager_disabled`, `ui/g_right_disabled`, `ui/f_back`, `ui/g_back`.
- **parent_content_entry** (PL/EN): `ui/p_content_header`, `ui/tile`, `icons/academy_mini`, `ui/switch_on`, `ui/g_more`, `ui/shared_02_mine`, `ui/shared_03_woods`, `ui/shared_04_fishing`, `ui/shared_05_farm`, `ui/f_pager_disabled`, `ui/g_left_disabled`, `ui/f_pager`, `ui/g_right`, `ui/f_back`, `ui/g_back`.
- **parent_account_entry** (PL/EN): `ui/p_account_header`, `ui/tile`, `ui/g_more`, `ui/f_back`, `ui/g_back`.

## 8. Rozmiary plików

**797 natywnych PNG: 292,075 B (285.2 KiB).** Słownik: 500 PNG, 154,938 B, średnio 309.88 B, poniżej celu 400 B. Plansze: 36 PL + 35 EN, dodatkowo 30 referencji v3. 20 unikatowych pasków animacji i stanów, bez duplikatów klatek mobów.

Łącznie wszystkie pliki w pakiecie przed kompresją ZIP: **5,647,676 B**. Poniżej rzeczywiste rozmiary w bajtach.

```text
plik	bajty
assets/art/animation/card_flip.png	236
assets/art/animation/cart_actions.png	960
assets/art/animation/lantern.png	261
assets/art/animation/spark.png	186
assets/art/animation/walk_down.png	224
assets/art/animation/walk_left.png	196
assets/art/animation/walk_right.png	200
assets/art/animation/walk_up.png	210
assets/art/arcade/beam.png	123
assets/art/arcade/cave_ceiling.png	2859
assets/art/arcade/cave_depth_tile.png	967
assets/art/arcade/cave_floor.png	2102
assets/art/arcade/crystal.png	306
assets/art/arcade/fulcrum.png	202
assets/art/arcade/gap_marker.png	111
assets/art/arcade/heart.png	122
assets/art/arcade/plank.png	138
assets/art/arcade/rail.png	124
assets/art/arcade/ramp.png	178
assets/art/arcade/support.png	107
assets/art/clues/drop.png	183
assets/art/clues/fin.png	188
assets/art/clues/paw.png	166
assets/art/clues/size.png	157
assets/art/clues/sound.png	435
assets/art/clues/tail.png	418
assets/art/clues/wing.png	211
assets/art/emotion/angry.png	726
assets/art/emotion/calm.png	728
assets/art/emotion/disgust.png	743
assets/art/emotion/fear.png	735
assets/art/emotion/happy.png	711
assets/art/emotion/sad.png	734
assets/art/emotion/situation_argument.png	225
assets/art/emotion/situation_dark_room.png	174
assets/art/emotion/situation_fallen_tower.png	206
assets/art/emotion/situation_lost_toy.png	300
assets/art/emotion/situation_new_friend.png	221
assets/art/emotion/situation_present.png	186
assets/art/emotion/situation_sleep.png	189
assets/art/emotion/situation_win.png	212
assets/art/emotion/surprise.png	716
assets/art/emotion/tired.png	723
assets/art/icons/academy.png	409
assets/art/icons/academy_mini.png	329
assets/art/icons/balance.png	255
assets/art/icons/balance_mini.png	226
assets/art/icons/calendar.png	438
assets/art/icons/calendar_mini.png	376
assets/art/icons/cart.png	405
assets/art/icons/cart_mini.png	346
assets/art/icons/clock.png	480
assets/art/icons/clock_mini.png	396
assets/art/icons/coins.png	453
assets/art/icons/coins_mini.png	376
assets/art/icons/colors.png	244
assets/art/icons/colors_mini.png	216
assets/art/icons/compass.png	423
assets/art/icons/compass_mini.png	361
assets/art/icons/count.png	403
assets/art/icons/count_mini.png	349
assets/art/icons/feelings.png	434
assets/art/icons/feelings_mini.png	363
assets/art/icons/fractions.png	383
assets/art/icons/fractions_mini.png	317
assets/art/icons/letters.png	327
assets/art/icons/letters_mini.png	267
assets/art/icons/logic.png	346
assets/art/icons/logic_mini.png	308
assets/art/icons/math.png	428
assets/art/icons/math_mini.png	361
assets/art/icons/memory.png	269
assets/art/icons/memory_mini.png	234
assets/art/icons/nature.png	472
assets/art/icons/nature_mini.png	376
assets/art/icons/patterns.png	395
assets/art/icons/patterns_mini.png	312
assets/art/icons/reading.png	440
assets/art/icons/reading_mini.png	355
assets/art/icons/riddles.png	486
assets/art/icons/riddles_mini.png	371
assets/art/icons/shapes.png	360
assets/art/icons/shapes_mini.png	314
assets/art/icons/weight.png	412
assets/art/icons/weight_mini.png	332
assets/art/icons/words.png	486
assets/art/icons/words_mini.png	380
assets/art/lexicon/lex_001.png	310
assets/art/lexicon/lex_002.png	288
assets/art/lexicon/lex_003.png	335
assets/art/lexicon/lex_004.png	319
assets/art/lexicon/lex_005.png	337
assets/art/lexicon/lex_006.png	309
assets/art/lexicon/lex_007.png	308
assets/art/lexicon/lex_008.png	285
assets/art/lexicon/lex_009.png	254
assets/art/lexicon/lex_010.png	319
assets/art/lexicon/lex_011.png	328
assets/art/lexicon/lex_012.png	256
assets/art/lexicon/lex_013.png	300
assets/art/lexicon/lex_014.png	305
assets/art/lexicon/lex_015.png	297
assets/art/lexicon/lex_016.png	288
assets/art/lexicon/lex_017.png	248
assets/art/lexicon/lex_018.png	256
assets/art/lexicon/lex_019.png	311
assets/art/lexicon/lex_020.png	303
assets/art/lexicon/lex_021.png	331
assets/art/lexicon/lex_022.png	310
assets/art/lexicon/lex_023.png	326
assets/art/lexicon/lex_024.png	320
assets/art/lexicon/lex_025.png	311
assets/art/lexicon/lex_026.png	294
assets/art/lexicon/lex_027.png	271
assets/art/lexicon/lex_028.png	280
assets/art/lexicon/lex_029.png	256
assets/art/lexicon/lex_030.png	238
assets/art/lexicon/lex_031.png	286
assets/art/lexicon/lex_032.png	321
assets/art/lexicon/lex_033.png	342
assets/art/lexicon/lex_034.png	293
assets/art/lexicon/lex_035.png	328
assets/art/lexicon/lex_036.png	326
assets/art/lexicon/lex_037.png	349
assets/art/lexicon/lex_038.png	283
assets/art/lexicon/lex_039.png	300
assets/art/lexicon/lex_040.png	337
assets/art/lexicon/lex_041.png	316
assets/art/lexicon/lex_042.png	280
assets/art/lexicon/lex_043.png	341
assets/art/lexicon/lex_044.png	317
assets/art/lexicon/lex_045.png	279
assets/art/lexicon/lex_046.png	289
assets/art/lexicon/lex_047.png	354
assets/art/lexicon/lex_048.png	270
assets/art/lexicon/lex_049.png	338
assets/art/lexicon/lex_050.png	328
assets/art/lexicon/lex_051.png	293
assets/art/lexicon/lex_052.png	318
assets/art/lexicon/lex_053.png	285
assets/art/lexicon/lex_054.png	352
assets/art/lexicon/lex_055.png	319
assets/art/lexicon/lex_056.png	287
assets/art/lexicon/lex_057.png	237
assets/art/lexicon/lex_058.png	254
assets/art/lexicon/lex_059.png	246
assets/art/lexicon/lex_060.png	293
assets/art/lexicon/lex_061.png	321
assets/art/lexicon/lex_062.png	353
assets/art/lexicon/lex_063.png	319
assets/art/lexicon/lex_064.png	365
assets/art/lexicon/lex_065.png	321
assets/art/lexicon/lex_066.png	343
assets/art/lexicon/lex_067.png	352
assets/art/lexicon/lex_068.png	328
assets/art/lexicon/lex_069.png	323
assets/art/lexicon/lex_070.png	327
assets/art/lexicon/lex_071.png	350
assets/art/lexicon/lex_072.png	342
assets/art/lexicon/lex_073.png	305
assets/art/lexicon/lex_074.png	335
assets/art/lexicon/lex_075.png	300
assets/art/lexicon/lex_076.png	302
assets/art/lexicon/lex_077.png	353
assets/art/lexicon/lex_078.png	300
assets/art/lexicon/lex_079.png	321
assets/art/lexicon/lex_080.png	297
assets/art/lexicon/lex_081.png	348
assets/art/lexicon/lex_082.png	310
assets/art/lexicon/lex_083.png	297
assets/art/lexicon/lex_084.png	288
assets/art/lexicon/lex_085.png	289
assets/art/lexicon/lex_086.png	274
assets/art/lexicon/lex_087.png	267
assets/art/lexicon/lex_088.png	254
assets/art/lexicon/lex_089.png	241
assets/art/lexicon/lex_090.png	342
assets/art/lexicon/lex_091.png	335
assets/art/lexicon/lex_092.png	287
assets/art/lexicon/lex_093.png	351
assets/art/lexicon/lex_094.png	354
assets/art/lexicon/lex_095.png	318
assets/art/lexicon/lex_096.png	323
assets/art/lexicon/lex_097.png	367
assets/art/lexicon/lex_098.png	291
assets/art/lexicon/lex_099.png	345
assets/art/lexicon/lex_100.png	270
assets/art/lexicon/lex_101.png	357
assets/art/lexicon/lex_102.png	347
assets/art/lexicon/lex_103.png	368
assets/art/lexicon/lex_104.png	302
assets/art/lexicon/lex_105.png	331
assets/art/lexicon/lex_106.png	304
assets/art/lexicon/lex_107.png	301
assets/art/lexicon/lex_108.png	280
assets/art/lexicon/lex_109.png	295
assets/art/lexicon/lex_110.png	327
assets/art/lexicon/lex_111.png	307
assets/art/lexicon/lex_112.png	284
assets/art/lexicon/lex_113.png	341
assets/art/lexicon/lex_114.png	271
assets/art/lexicon/lex_115.png	295
assets/art/lexicon/lex_116.png	288
assets/art/lexicon/lex_117.png	306
assets/art/lexicon/lex_118.png	293
assets/art/lexicon/lex_119.png	288
assets/art/lexicon/lex_120.png	342
assets/art/lexicon/lex_121.png	320
assets/art/lexicon/lex_122.png	287
assets/art/lexicon/lex_123.png	366
assets/art/lexicon/lex_124.png	320
assets/art/lexicon/lex_125.png	287
assets/art/lexicon/lex_126.png	309
assets/art/lexicon/lex_127.png	335
assets/art/lexicon/lex_128.png	334
assets/art/lexicon/lex_129.png	351
assets/art/lexicon/lex_130.png	328
assets/art/lexicon/lex_131.png	318
assets/art/lexicon/lex_132.png	298
assets/art/lexicon/lex_133.png	280
assets/art/lexicon/lex_134.png	304
assets/art/lexicon/lex_135.png	323
assets/art/lexicon/lex_136.png	304
assets/art/lexicon/lex_137.png	265
assets/art/lexicon/lex_138.png	344
assets/art/lexicon/lex_139.png	282
assets/art/lexicon/lex_140.png	304
assets/art/lexicon/lex_141.png	264
assets/art/lexicon/lex_142.png	289
assets/art/lexicon/lex_143.png	284
assets/art/lexicon/lex_144.png	273
assets/art/lexicon/lex_145.png	258
assets/art/lexicon/lex_146.png	288
assets/art/lexicon/lex_147.png	279
assets/art/lexicon/lex_148.png	309
assets/art/lexicon/lex_149.png	284
assets/art/lexicon/lex_150.png	288
assets/art/lexicon/lex_151.png	277
assets/art/lexicon/lex_152.png	299
assets/art/lexicon/lex_153.png	285
assets/art/lexicon/lex_154.png	278
assets/art/lexicon/lex_155.png	267
assets/art/lexicon/lex_156.png	283
assets/art/lexicon/lex_157.png	268
assets/art/lexicon/lex_158.png	273
assets/art/lexicon/lex_159.png	328
assets/art/lexicon/lex_160.png	302
assets/art/lexicon/lex_161.png	242
assets/art/lexicon/lex_162.png	304
assets/art/lexicon/lex_163.png	249
assets/art/lexicon/lex_164.png	284
assets/art/lexicon/lex_165.png	248
assets/art/lexicon/lex_166.png	270
assets/art/lexicon/lex_167.png	264
assets/art/lexicon/lex_168.png	280
assets/art/lexicon/lex_169.png	288
assets/art/lexicon/lex_170.png	294
assets/art/lexicon/lex_171.png	311
assets/art/lexicon/lex_172.png	285
assets/art/lexicon/lex_173.png	281
assets/art/lexicon/lex_174.png	283
assets/art/lexicon/lex_175.png	276
assets/art/lexicon/lex_176.png	298
assets/art/lexicon/lex_177.png	286
assets/art/lexicon/lex_178.png	287
assets/art/lexicon/lex_179.png	289
assets/art/lexicon/lex_180.png	315
assets/art/lexicon/lex_181.png	295
assets/art/lexicon/lex_182.png	363
assets/art/lexicon/lex_183.png	266
assets/art/lexicon/lex_184.png	271
assets/art/lexicon/lex_185.png	335
assets/art/lexicon/lex_186.png	300
assets/art/lexicon/lex_187.png	282
assets/art/lexicon/lex_188.png	274
assets/art/lexicon/lex_189.png	270
assets/art/lexicon/lex_190.png	340
assets/art/lexicon/lex_191.png	339
assets/art/lexicon/lex_192.png	343
assets/art/lexicon/lex_193.png	293
assets/art/lexicon/lex_194.png	292
assets/art/lexicon/lex_195.png	303
assets/art/lexicon/lex_196.png	195
assets/art/lexicon/lex_197.png	294
assets/art/lexicon/lex_198.png	297
assets/art/lexicon/lex_199.png	274
assets/art/lexicon/lex_200.png	323
assets/art/lexicon/lex_201.png	281
assets/art/lexicon/lex_202.png	342
assets/art/lexicon/lex_203.png	314
assets/art/lexicon/lex_204.png	303
assets/art/lexicon/lex_205.png	307
assets/art/lexicon/lex_206.png	352
assets/art/lexicon/lex_207.png	356
assets/art/lexicon/lex_208.png	343
assets/art/lexicon/lex_209.png	344
assets/art/lexicon/lex_210.png	347
assets/art/lexicon/lex_211.png	344
assets/art/lexicon/lex_212.png	377
assets/art/lexicon/lex_213.png	347
assets/art/lexicon/lex_214.png	342
assets/art/lexicon/lex_215.png	340
assets/art/lexicon/lex_216.png	318
assets/art/lexicon/lex_217.png	296
assets/art/lexicon/lex_218.png	330
assets/art/lexicon/lex_219.png	313
assets/art/lexicon/lex_220.png	306
assets/art/lexicon/lex_221.png	306
assets/art/lexicon/lex_222.png	308
assets/art/lexicon/lex_223.png	302
assets/art/lexicon/lex_224.png	304
assets/art/lexicon/lex_225.png	316
assets/art/lexicon/lex_226.png	300
assets/art/lexicon/lex_227.png	345
assets/art/lexicon/lex_228.png	349
assets/art/lexicon/lex_229.png	343
assets/art/lexicon/lex_230.png	311
assets/art/lexicon/lex_231.png	338
assets/art/lexicon/lex_232.png	302
assets/art/lexicon/lex_233.png	348
assets/art/lexicon/lex_234.png	337
assets/art/lexicon/lex_235.png	336
assets/art/lexicon/lex_236.png	290
assets/art/lexicon/lex_237.png	328
assets/art/lexicon/lex_238.png	333
assets/art/lexicon/lex_239.png	348
assets/art/lexicon/lex_240.png	337
assets/art/lexicon/lex_241.png	333
assets/art/lexicon/lex_242.png	349
assets/art/lexicon/lex_243.png	335
assets/art/lexicon/lex_244.png	345
assets/art/lexicon/lex_245.png	316
assets/art/lexicon/lex_246.png	337
assets/art/lexicon/lex_247.png	317
assets/art/lexicon/lex_248.png	347
assets/art/lexicon/lex_249.png	340
assets/art/lexicon/lex_250.png	292
assets/art/lexicon/lex_251.png	345
assets/art/lexicon/lex_252.png	340
assets/art/lexicon/lex_253.png	332
assets/art/lexicon/lex_254.png	335
assets/art/lexicon/lex_255.png	324
assets/art/lexicon/lex_256.png	287
assets/art/lexicon/lex_257.png	336
assets/art/lexicon/lex_258.png	343
assets/art/lexicon/lex_259.png	341
assets/art/lexicon/lex_260.png	342
assets/art/lexicon/lex_261.png	306
assets/art/lexicon/lex_262.png	339
assets/art/lexicon/lex_263.png	328
assets/art/lexicon/lex_264.png	283
assets/art/lexicon/lex_265.png	340
assets/art/lexicon/lex_266.png	302
assets/art/lexicon/lex_267.png	328
assets/art/lexicon/lex_268.png	300
assets/art/lexicon/lex_269.png	328
assets/art/lexicon/lex_270.png	309
assets/art/lexicon/lex_271.png	342
assets/art/lexicon/lex_272.png	328
assets/art/lexicon/lex_273.png	331
assets/art/lexicon/lex_274.png	262
assets/art/lexicon/lex_275.png	333
assets/art/lexicon/lex_276.png	316
assets/art/lexicon/lex_277.png	328
assets/art/lexicon/lex_278.png	349
assets/art/lexicon/lex_279.png	260
assets/art/lexicon/lex_280.png	304
assets/art/lexicon/lex_281.png	312
assets/art/lexicon/lex_282.png	323
assets/art/lexicon/lex_283.png	364
assets/art/lexicon/lex_284.png	316
assets/art/lexicon/lex_285.png	300
assets/art/lexicon/lex_286.png	342
assets/art/lexicon/lex_287.png	339
assets/art/lexicon/lex_288.png	334
assets/art/lexicon/lex_289.png	301
assets/art/lexicon/lex_290.png	327
assets/art/lexicon/lex_291.png	329
assets/art/lexicon/lex_292.png	342
assets/art/lexicon/lex_293.png	302
assets/art/lexicon/lex_294.png	262
assets/art/lexicon/lex_295.png	264
assets/art/lexicon/lex_296.png	280
assets/art/lexicon/lex_297.png	321
assets/art/lexicon/lex_298.png	301
assets/art/lexicon/lex_299.png	320
assets/art/lexicon/lex_300.png	267
assets/art/lexicon/lex_301.png	340
assets/art/lexicon/lex_302.png	313
assets/art/lexicon/lex_303.png	361
assets/art/lexicon/lex_304.png	321
assets/art/lexicon/lex_305.png	317
assets/art/lexicon/lex_306.png	303
assets/art/lexicon/lex_307.png	295
assets/art/lexicon/lex_308.png	313
assets/art/lexicon/lex_309.png	294
assets/art/lexicon/lex_310.png	286
assets/art/lexicon/lex_311.png	301
assets/art/lexicon/lex_312.png	303
assets/art/lexicon/lex_313.png	315
assets/art/lexicon/lex_314.png	278
assets/art/lexicon/lex_315.png	310
assets/art/lexicon/lex_316.png	353
assets/art/lexicon/lex_317.png	298
assets/art/lexicon/lex_318.png	290
assets/art/lexicon/lex_319.png	341
assets/art/lexicon/lex_320.png	290
assets/art/lexicon/lex_321.png	296
assets/art/lexicon/lex_322.png	282
assets/art/lexicon/lex_323.png	286
assets/art/lexicon/lex_324.png	277
assets/art/lexicon/lex_325.png	278
assets/art/lexicon/lex_326.png	291
assets/art/lexicon/lex_327.png	283
assets/art/lexicon/lex_328.png	282
assets/art/lexicon/lex_329.png	301
assets/art/lexicon/lex_330.png	280
assets/art/lexicon/lex_331.png	294
assets/art/lexicon/lex_332.png	325
assets/art/lexicon/lex_333.png	350
assets/art/lexicon/lex_334.png	251
assets/art/lexicon/lex_335.png	310
assets/art/lexicon/lex_336.png	347
assets/art/lexicon/lex_337.png	305
assets/art/lexicon/lex_338.png	302
assets/art/lexicon/lex_339.png	249
assets/art/lexicon/lex_340.png	259
assets/art/lexicon/lex_341.png	302
assets/art/lexicon/lex_342.png	272
assets/art/lexicon/lex_343.png	267
assets/art/lexicon/lex_344.png	277
assets/art/lexicon/lex_345.png	273
assets/art/lexicon/lex_346.png	308
assets/art/lexicon/lex_347.png	276
assets/art/lexicon/lex_348.png	292
assets/art/lexicon/lex_349.png	300
assets/art/lexicon/lex_350.png	285
assets/art/lexicon/lex_351.png	253
assets/art/lexicon/lex_352.png	290
assets/art/lexicon/lex_353.png	301
assets/art/lexicon/lex_354.png	308
assets/art/lexicon/lex_355.png	282
assets/art/lexicon/lex_356.png	243
assets/art/lexicon/lex_357.png	317
assets/art/lexicon/lex_358.png	252
assets/art/lexicon/lex_359.png	287
assets/art/lexicon/lex_360.png	283
assets/art/lexicon/lex_361.png	354
assets/art/lexicon/lex_362.png	341
assets/art/lexicon/lex_363.png	348
assets/art/lexicon/lex_364.png	359
assets/art/lexicon/lex_365.png	338
assets/art/lexicon/lex_366.png	347
assets/art/lexicon/lex_367.png	319
assets/art/lexicon/lex_368.png	349
assets/art/lexicon/lex_369.png	354
assets/art/lexicon/lex_370.png	361
assets/art/lexicon/lex_371.png	358
assets/art/lexicon/lex_372.png	359
assets/art/lexicon/lex_373.png	343
assets/art/lexicon/lex_374.png	357
assets/art/lexicon/lex_375.png	353
assets/art/lexicon/lex_376.png	352
assets/art/lexicon/lex_377.png	340
assets/art/lexicon/lex_378.png	357
assets/art/lexicon/lex_379.png	364
assets/art/lexicon/lex_380.png	367
assets/art/lexicon/lex_381.png	339
assets/art/lexicon/lex_382.png	340
assets/art/lexicon/lex_383.png	342
assets/art/lexicon/lex_384.png	325
assets/art/lexicon/lex_385.png	350
assets/art/lexicon/lex_386.png	347
assets/art/lexicon/lex_387.png	334
assets/art/lexicon/lex_388.png	345
assets/art/lexicon/lex_389.png	351
assets/art/lexicon/lex_390.png	367
assets/art/lexicon/lex_391.png	363
assets/art/lexicon/lex_392.png	287
assets/art/lexicon/lex_393.png	320
assets/art/lexicon/lex_394.png	337
assets/art/lexicon/lex_395.png	255
assets/art/lexicon/lex_396.png	262
assets/art/lexicon/lex_397.png	258
assets/art/lexicon/lex_398.png	285
assets/art/lexicon/lex_399.png	292
assets/art/lexicon/lex_400.png	331
assets/art/lexicon/lex_401.png	330
assets/art/lexicon/lex_402.png	305
assets/art/lexicon/lex_403.png	302
assets/art/lexicon/lex_404.png	302
assets/art/lexicon/lex_405.png	246
assets/art/lexicon/lex_406.png	338
assets/art/lexicon/lex_407.png	251
assets/art/lexicon/lex_408.png	298
assets/art/lexicon/lex_409.png	292
assets/art/lexicon/lex_410.png	332
assets/art/lexicon/lex_411.png	376
assets/art/lexicon/lex_412.png	380
assets/art/lexicon/lex_413.png	366
assets/art/lexicon/lex_414.png	318
assets/art/lexicon/lex_415.png	338
assets/art/lexicon/lex_416.png	291
assets/art/lexicon/lex_417.png	268
assets/art/lexicon/lex_418.png	273
assets/art/lexicon/lex_419.png	337
assets/art/lexicon/lex_420.png	313
assets/art/lexicon/lex_421.png	288
assets/art/lexicon/lex_422.png	333
assets/art/lexicon/lex_423.png	286
assets/art/lexicon/lex_424.png	355
assets/art/lexicon/lex_425.png	337
assets/art/lexicon/lex_426.png	350
assets/art/lexicon/lex_427.png	340
assets/art/lexicon/lex_428.png	253
assets/art/lexicon/lex_429.png	281
assets/art/lexicon/lex_430.png	351
assets/art/lexicon/lex_431.png	318
assets/art/lexicon/lex_432.png	285
assets/art/lexicon/lex_433.png	320
assets/art/lexicon/lex_434.png	246
assets/art/lexicon/lex_435.png	264
assets/art/lexicon/lex_436.png	310
assets/art/lexicon/lex_437.png	242
assets/art/lexicon/lex_438.png	272
assets/art/lexicon/lex_439.png	292
assets/art/lexicon/lex_440.png	292
assets/art/lexicon/lex_441.png	301
assets/art/lexicon/lex_442.png	315
assets/art/lexicon/lex_443.png	305
assets/art/lexicon/lex_444.png	295
assets/art/lexicon/lex_445.png	232
assets/art/lexicon/lex_446.png	279
assets/art/lexicon/lex_447.png	315
assets/art/lexicon/lex_448.png	276
assets/art/lexicon/lex_449.png	264
assets/art/lexicon/lex_450.png	296
assets/art/lexicon/lex_451.png	326
assets/art/lexicon/lex_452.png	298
assets/art/lexicon/lex_453.png	270
assets/art/lexicon/lex_454.png	287
assets/art/lexicon/lex_455.png	287
assets/art/lexicon/lex_456.png	348
assets/art/lexicon/lex_457.png	308
assets/art/lexicon/lex_458.png	304
assets/art/lexicon/lex_459.png	286
assets/art/lexicon/lex_460.png	315
assets/art/lexicon/lex_461.png	320
assets/art/lexicon/lex_462.png	308
assets/art/lexicon/lex_463.png	342
assets/art/lexicon/lex_464.png	338
assets/art/lexicon/lex_465.png	324
assets/art/lexicon/lex_466.png	339
assets/art/lexicon/lex_467.png	326
assets/art/lexicon/lex_468.png	308
assets/art/lexicon/lex_469.png	278
assets/art/lexicon/lex_470.png	313
assets/art/lexicon/lex_471.png	339
assets/art/lexicon/lex_472.png	346
assets/art/lexicon/lex_473.png	284
assets/art/lexicon/lex_474.png	300
assets/art/lexicon/lex_475.png	289
assets/art/lexicon/lex_476.png	315
assets/art/lexicon/lex_477.png	335
assets/art/lexicon/lex_478.png	352
assets/art/lexicon/lex_479.png	330
assets/art/lexicon/lex_480.png	293
assets/art/lexicon/lex_481.png	341
assets/art/lexicon/lex_482.png	347
assets/art/lexicon/lex_483.png	310
assets/art/lexicon/lex_484.png	305
assets/art/lexicon/lex_485.png	318
assets/art/lexicon/lex_486.png	329
assets/art/lexicon/lex_487.png	329
assets/art/lexicon/lex_488.png	305
assets/art/lexicon/lex_489.png	309
assets/art/lexicon/lex_490.png	306
assets/art/lexicon/lex_491.png	330
assets/art/lexicon/lex_492.png	331
assets/art/lexicon/lex_493.png	360
assets/art/lexicon/lex_494.png	290
assets/art/lexicon/lex_495.png	328
assets/art/lexicon/lex_496.png	334
assets/art/lexicon/lex_497.png	320
assets/art/lexicon/lex_498.png	322
assets/art/lexicon/lex_499.png	316
assets/art/lexicon/lex_500.png	275
assets/art/logic/flag.png	344
assets/art/logic/grass.png	149
assets/art/logic/hero_down.png	196
assets/art/logic/hero_left.png	177
assets/art/logic/hero_right.png	179
assets/art/logic/hero_up.png	190
assets/art/logic/path.png	149
assets/art/logic/stone.png	149
assets/art/logic/water.png	149
assets/art/math/coin_10.png	162
assets/art/math/coin_15.png	200
assets/art/math/coin_22.png	233
assets/art/math/empty_sector_2.png	235
assets/art/math/empty_sector_3.png	250
assets/art/math/empty_sector_4.png	188
assets/art/math/empty_sector_8.png	191
assets/art/math/graph_axis.png	120
assets/art/math/graph_bar.png	102
assets/art/math/pizza_2.png	319
assets/art/math/pizza_3.png	322
assets/art/math/pizza_4.png	249
assets/art/math/pizza_8.png	234
assets/art/math/plate.png	410
assets/art/math/scale_base.png	120
assets/art/math/scale_beam.png	138
assets/art/math/scale_pan.png	200
assets/art/math/weight_18.png	168
assets/art/math/weight_22.png	176
assets/art/memory/card_back.png	165
assets/art/memory/card_empty.png	165
assets/art/scene/balance.png	8958
assets/art/scene/board_bottom_edge.png	696
assets/art/scene/board_bottom_left_corner.png	296
assets/art/scene/board_bottom_right_corner.png	321
assets/art/scene/board_green.png	4740
assets/art/scene/board_left.png	753
assets/art/scene/board_purple.png	2147
assets/art/scene/board_right.png	763
assets/art/scene/board_top_edge.png	537
assets/art/scene/board_top_left_corner.png	256
assets/art/scene/board_top_right_corner.png	263
assets/art/scene/cave.png	8888
assets/art/scene/library_left.png	1453
assets/art/scene/library_right.png	1444
assets/art/scene/library_window.png	2069
assets/art/scene/market.png	7917
assets/art/scene/meadow.png	7035
assets/art/scene/teacher_point.png	3686
assets/art/scene/wall_tile.png	837
assets/art/shapes/circle_black.png	187
assets/art/shapes/circle_blue.png	187
assets/art/shapes/circle_green.png	187
assets/art/shapes/circle_orange.png	187
assets/art/shapes/circle_purple.png	187
assets/art/shapes/circle_red.png	187
assets/art/shapes/circle_white.png	187
assets/art/shapes/circle_yellow.png	187
assets/art/shapes/heart_black.png	197
assets/art/shapes/heart_blue.png	197
assets/art/shapes/heart_green.png	197
assets/art/shapes/heart_orange.png	197
assets/art/shapes/heart_purple.png	197
assets/art/shapes/heart_red.png	197
assets/art/shapes/heart_white.png	197
assets/art/shapes/heart_yellow.png	197
assets/art/shapes/mosaic_empty.png	124
assets/art/shapes/mosaic_selected.png	124
assets/art/shapes/rectangle_black.png	146
assets/art/shapes/rectangle_blue.png	146
assets/art/shapes/rectangle_green.png	146
assets/art/shapes/rectangle_orange.png	146
assets/art/shapes/rectangle_purple.png	146
assets/art/shapes/rectangle_red.png	146
assets/art/shapes/rectangle_white.png	146
assets/art/shapes/rectangle_yellow.png	146
assets/art/shapes/square_black.png	146
assets/art/shapes/square_blue.png	146
assets/art/shapes/square_green.png	146
assets/art/shapes/square_orange.png	146
assets/art/shapes/square_purple.png	146
assets/art/shapes/square_red.png	146
assets/art/shapes/square_white.png	146
assets/art/shapes/square_yellow.png	146
assets/art/shapes/star_black.png	189
assets/art/shapes/star_blue.png	189
assets/art/shapes/star_green.png	189
assets/art/shapes/star_orange.png	189
assets/art/shapes/star_purple.png	189
assets/art/shapes/star_red.png	189
assets/art/shapes/star_white.png	189
assets/art/shapes/star_yellow.png	189
assets/art/shapes/triangle_black.png	181
assets/art/shapes/triangle_blue.png	181
assets/art/shapes/triangle_green.png	181
assets/art/shapes/triangle_orange.png	181
assets/art/shapes/triangle_purple.png	181
assets/art/shapes/triangle_red.png	181
assets/art/shapes/triangle_white.png	181
assets/art/shapes/triangle_yellow.png	181
assets/art/shapes/wool_00.png	157
assets/art/shapes/wool_01.png	157
assets/art/shapes/wool_02.png	157
assets/art/shapes/wool_03.png	157
assets/art/shapes/wool_04.png	157
assets/art/shapes/wool_05.png	157
assets/art/shapes/wool_06.png	157
assets/art/shapes/wool_07.png	157
assets/art/shapes/wool_08.png	157
assets/art/shapes/wool_09.png	157
assets/art/shapes/wool_10.png	157
assets/art/shapes/wool_11.png	157
assets/art/shapes/wool_12.png	157
assets/art/shapes/wool_13.png	157
assets/art/shapes/wool_14.png	157
assets/art/shapes/wool_15.png	157
assets/art/teacher/poses.png	6341
assets/art/time/calendar_card.png	159
assets/art/time/clock_face.png	506
assets/art/time/compass_face.png	590
assets/art/time/day_0.png	108
assets/art/time/day_1.png	108
assets/art/time/day_2.png	108
assets/art/time/day_3.png	108
assets/art/time/daypart_evening.png	173
assets/art/time/daypart_morning.png	178
assets/art/time/daypart_night.png	195
assets/art/time/daypart_noon.png	186
assets/art/time/hour_hand.png	120
assets/art/time/minute_hand.png	106
assets/art/time/needle.png	189
assets/art/time/pivot.png	117
assets/art/time/season_autumn.png	213
assets/art/time/season_spring.png	213
assets/art/time/season_summer.png	213
assets/art/time/season_winter.png	213
assets/art/ui/01_academy.png	327
assets/art/ui/11_hero.png	328
assets/art/ui/15_trophies.png	321
assets/art/ui/arrow_down.png	129
assets/art/ui/arrow_left.png	134
assets/art/ui/arrow_right.png	135
assets/art/ui/arrow_up.png	128
assets/art/ui/bubble.png	148
assets/art/ui/bubble_tail.png	121
assets/art/ui/check.png	126
assets/art/ui/cross.png	126
assets/art/ui/dot_off.png	128
assets/art/ui/dot_on.png	128
assets/art/ui/f_back.png	187
assets/art/ui/f_key.png	171
assets/art/ui/f_key_on.png	173
assets/art/ui/f_modal.png	194
assets/art/ui/f_ok.png	176
assets/art/ui/f_pager.png	155
assets/art/ui/f_pager_disabled.png	155
assets/art/ui/f_row_38.png	177
assets/art/ui/f_row_40.png	178
assets/art/ui/f_row_42.png	177
assets/art/ui/f_row_48.png	179
assets/art/ui/f_row_48_gold.png	179
assets/art/ui/f_row_56.png	179
assets/art/ui/f_row_56_gold.png	179
assets/art/ui/f_row_56_locked.png	179
assets/art/ui/f_row_64.png	180
assets/art/ui/g_back.png	123
assets/art/ui/g_del.png	145
assets/art/ui/g_left.png	110
assets/art/ui/g_left_disabled.png	110
assets/art/ui/g_minus.png	105
assets/art/ui/g_more.png	110
assets/art/ui/g_ok.png	122
assets/art/ui/g_plus.png	110
assets/art/ui/g_right.png	110
assets/art/ui/g_right_disabled.png	110
assets/art/ui/gold.png	148
assets/art/ui/green.png	148
assets/art/ui/locked.png	148
assets/art/ui/p_account.png	307
assets/art/ui/p_account_header.png	446
assets/art/ui/p_content.png	303
assets/art/ui/p_content_header.png	427
assets/art/ui/p_time.png	317
assets/art/ui/p_time_header.png	479
assets/art/ui/padlock.png	143
assets/art/ui/red.png	148
assets/art/ui/shared_02_mine.png	330
assets/art/ui/shared_03_woods.png	345
assets/art/ui/shared_04_fishing.png	330
assets/art/ui/shared_05_farm.png	373
assets/art/ui/star_5_empty.png	117
assets/art/ui/star_5_full.png	117
assets/art/ui/star_7_empty.png	124
assets/art/ui/star_7_full.png	124
assets/art/ui/switch_off.png	191
assets/art/ui/switch_on.png	191
assets/art/ui/sword_action.png	191
assets/art/ui/tile.png	148
assets/art/ui/xp_bar.png	124
assets/art/ui/xp_fill_column.png	109
assets/art/watchface_mobs/creepy.png	820
assets/art/watchface_mobs/gluciak.png	569
assets/art/watchface_mobs/piaskun.png	1042
assets/art/watchface_mobs/skeleton.png	906
assets/art/watchface_mobs/spider.png	728
assets/art/watchface_mobs/szroniak.png	923
assets/art/watchface_mobs/utopek.png	962
assets/art/watchface_mobs/wanderman.png	873
assets/art/watchface_mobs/zarek.png	917
assets/art/watchface_mobs/zefir.png	997
assets/art/watchface_mobs/zombie.png	848
boards/en/academy.png	23826
boards/en/age.png	5659
boards/en/balance.png	21192
boards/en/calendar.png	21504
boards/en/cart.png	21165
boards/en/clock.png	26177
boards/en/clock_set.png	25494
boards/en/coins.png	17800
boards/en/colors.png	25110
boards/en/compass.png	18327
boards/en/correct.png	27924
boards/en/count.png	26885
boards/en/feelings.png	22845
boards/en/fractions.png	25720
boards/en/game_end.png	20921
boards/en/hint.png	27421
boards/en/letters.png	25354
boards/en/level.png	22704
boards/en/logic.png	14477
boards/en/math.png	27781
boards/en/memory.png	25109
boards/en/nature.png	20389
boards/en/parent_academy_1.png	7655
boards/en/parent_academy_2.png	6679
boards/en/parent_academy_3.png	6219
boards/en/parent_academy_4.png	6799
boards/en/parent_account_entry.png	4012
boards/en/parent_content_entry.png	7301
boards/en/patterns.png	25347
boards/en/reading.png	26007
boards/en/riddles.png	21555
boards/en/round_end.png	26995
boards/en/shapes.png	19303
boards/en/time_format.png	5470
boards/en/weight.png	27145
boards/pl/academy.png	23809
boards/pl/age.png	5619
boards/pl/balance.png	21464
boards/pl/calendar.png	21481
boards/pl/cart.png	21179
boards/pl/clock.png	26272
boards/pl/clock_set.png	25712
boards/pl/coins.png	17911
boards/pl/colors.png	25145
boards/pl/compass.png	18485
boards/pl/correct.png	27826
boards/pl/count.png	26642
boards/pl/feelings.png	22953
boards/pl/fractions.png	25623
boards/pl/game_end.png	21217
boards/pl/hint.png	27361
boards/pl/letters.png	25375
boards/pl/level.png	22833
boards/pl/logic.png	14486
boards/pl/math.png	27681
boards/pl/memory.png	25102
boards/pl/nature.png	20454
boards/pl/parent_academy_1.png	7510
boards/pl/parent_academy_2.png	6529
boards/pl/parent_academy_3.png	6133
boards/pl/parent_academy_4.png	7852
boards/pl/parent_account_entry.png	4119
boards/pl/parent_content_entry.png	7344
boards/pl/patterns.png	25086
boards/pl/reading.png	25708
boards/pl/riddles.png	21625
boards/pl/round_end.png	26975
boards/pl/shapes.png	19632
boards/pl/time_format.png	5756
boards/pl/weight.png	27248
boards/pl/words.png	22282
fonts/Jersey10-OFL.txt	4395
fonts/Jersey10-Regular.ttf	77732
fonts/Jersey20-OFL.txt	4395
fonts/Jersey20-Regular.ttf	128576
lexicon/category_01.png	89403
lexicon/category_02.png	69440
lexicon/category_03.png	66042
lexicon/category_04.png	55443
lexicon/category_05.png	46793
lexicon/category_06.png	46619
lexicon/category_07.png	82329
lexicon/category_08.png	65418
lexicon/category_09.png	56576
lexicon/category_10.png	53223
lexicon/category_11.png	30917
lexicon/category_12.png	45196
lexicon/category_13.png	41323
lexicon/category_14.png	68779
lexicon/lexicon.json	91163
lexicon/source_words.md	12068
manifest.json	777461
previews/boards_en.png	442366
previews/boards_pl.png	450871
previews/creepy_v6_preview.png	14314
previews/emotions_refined.png	28055
previews/mobs_refined.png	62977
previews/target_scale_v4.png	72129
reference_v3/academy.png	29226
reference_v3/age.png	7571
reference_v3/balance.png	36534
reference_v3/calendar.png	27232
reference_v3/cart.png	34036
reference_v3/clock.png	32894
reference_v3/clock_set.png	32571
reference_v3/coins.png	30618
reference_v3/colors.png	31835
reference_v3/compass.png	33047
reference_v3/correct.png	34093
reference_v3/count.png	33157
reference_v3/feelings.png	29700
reference_v3/fractions.png	32157
reference_v3/game_end.png	32051
reference_v3/hint.png	33996
reference_v3/letters.png	35129
reference_v3/level.png	27727
reference_v3/logic.png	27339
reference_v3/math.png	33950
reference_v3/memory.png	32067
reference_v3/nature.png	36548
reference_v3/patterns.png	32024
reference_v3/reading.png	32737
reference_v3/riddles.png	38176
reference_v3/round_end.png	33904
reference_v3/shapes.png	25992
reference_v3/time_format.png	7278
reference_v3/weight.png	33012
reference_v3/words.png	28756
tools/render_from_manifest.py	3206
tools/verify.py	3259
README.md	57076
```
