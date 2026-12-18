# TimeCraft — Akademia i gry zręcznościowe: lista potrzebnych assetów v3

## Wspólne dla wszystkich ekranów

- UI v7/v3: tło, nagłówek i linia, ramka kafelka standardowego/zielonego/przyciemnionego, złoty i czerwony wariant, przyciski WRÓĆ / DALEJ, pager (włącznie z nieaktywną strzałką), steppper −/+, kłódka, ptaszek, pasek XP, segmenty postępu i gwiazdki.
- Drewno: osobne narożniki, krawędzie i wypełnienie ramki pola gry. Kamień, drewno i tablica do składania scen.
- Każda ikona nagłówka jako osobny sprite; grafika na siatce 2 × 2 px ekranowych, krawędzie bez antyaliasingu, alfa binarna. Tekst dynamiczny w Jersey 10 / Jersey 20, PL i EN; cyfry, znaki działań i tekst odpowiedzi nie są wypalane w spritach.
- Pola dotyku co najmniej 40 × 40 px (w tym rozszerzony niewidoczny obszar pagera 30 × 30 px).
- Wspólny efekt dobrej odpowiedzi: zielony stan i ptaszek; zła odpowiedź: chwilowy czerwony stan i możliwość ponownej próby. Nauczyciel: spoczynek, wskazanie i radość jako oddzielne klatki.
- Integralne pionowe sceny od nagłówka / postępu aż do dolnej krawędzi pigułki (nauczyciel z globusem i książkami, biblioteczka z oknem i piórem, stragan, las, jaskinia, grota). Tablica jest elementem sceny, odpowiedzi znajdują się na tablicy. Żadnych odrębnych banerów. Konstrukcja modułowa: skalowalna pusta tablica, ściana, wyposażenie, postać, oddzielne obiekty gry; bez zapisywania gotowych pytań. Na ekranach rodzica zachować istniejące proste tło v3. Gwiazdki na liście: około 10 × 10 px, na kaflu poziomu około 14 × 14 px, wykonane na drobniejszej siatce 1 px (świadomy wyjątek dla mikroznamion).

## Reguły układu v3 (w pikselach ekranu 212 × 520)

- Ilustracje postaci, biurka, globusa, książek i biblioteki mają zachowane proporcje. Nie rozciągać ich niesymetrycznie. Dopasowanie wysokości przez regulację **pustego pola tablicy**, a w razie potrzeby przycięcie dolnej sceny do pigułki.
- Nagłówek jak dotychczas. Pod linią y=90 osobny pas kamiennej ściany (y=92–132); postęp 3–5 zadań na ścianie (około y=102–118), nie na drewnie. Sceny plenerowe mają analogiczny ciemny pas na postęp.
- Tablica z naturalnymi drewnianymi narożnikami: bezpieczne pole treści x≈28–184 (pola szczególnie szerokich siatek x≈26–184). Odpowiedzi 3 obok siebie: 48 × 44 px, x=28/82/136. Osobne odpowiedzi słowne: 152 × 40 px, po jednej na wiersz. Zostawić widoczną przestrzeń pomiędzy dolną krawędzią kafelków a drewnianym rantem oraz górną krawędzią grafiki i tekstem.
- Wielowierszowe polecenia w Jersey 20: interlinia dopasowana do faktycznego glifu, około 15–16 px w prezentowanych rozmiarach 20–22. Łamanie w naturalnych miejscach, np. „DOKOŃCZ JAK” / „W LUSTRZE”. Nie zmniejszać fontu do nieczytelnej wielkości wyłącznie po to, aby wszystko zmieścić w pojedynczej linii.
- KONIEC RUNDY: SUPER!, +10 XP, pasek rzeczywistej wartości (40/60 = 2/3 wypełnienia jako przykład) i DALEJ. Gwiazdki wyłącznie dla ukończonych poziomów, nie jako dodatkowy miernik rundy.
- Główne gry zręcznościowe nadal bez ram pola gry; tło skalowane proporcjonalnie i przycinane, sterowanie nałożone na scenę.

## Plansza 1 — wejście i stany wspólne

| Ekran | Potrzebne elementy |
|---|---|
| AKADEMIA | Ikona Akademii, ikony poszczególnych gier z listy poniżej, stan blokady i mała gwiazdka pełna/pusta, wspólny wiersz i pager. |
| WYBÓR POZIOMU | Wspólna ikona gry, stan normalny/ukończony/następny/zablokowany, gwiazdka i kłódka; liczby i etykiety dynamiczne. |
| DOBRA ODPOWIEDŹ | Tablica, jabłko, nauczyciel, ptaszek, iskra (np. 3–4 klatki), zielony stan odpowiedzi. |
| PODPOWIEDŹ | Szmaragd, nauczyciel wskazujący, przyciemniona opcja. |
| KONIEC RUNDY | Nauczyciel w pozie radości przy biurku, pasek poziomu. Nie dodawać gwiazdek rundy: w pierwotnym briefie gwiazdki oznaczają ukończenie poziomów w wyborze gry i poziomu. |
| WIEK DZIECKA | Tarcza ochrony, ikona Akademii, wiersz ustawień z −/+, panel podsumowania do dynamicznego wyświetlenia zakresu gier i poziomów. |

## Plansza 2 — liczby i rachunki

| Ekran | Potrzebne elementy |
|---|---|
| LICZENIE | Pojedynczy szmaragd i inne przedmioty do liczenia (np. jabłko, klocek), kamienne tło i drewniana oprawa. |
| RACHUNKI | Jabłko, tablica, nauczyciel przy biurku, znaki działań i liczby generowane tekstem. |
| RACHUNKI: WAGA | Podstawa, belka wagi i dwie szalki niezależnie od siebie, ciężarek z pustym polem na dynamiczną liczbę; wychylenie belki. |
| RACHUNKI: UŁAMKI | Talerz, jedna ćwiartka, obroty/odbicia ćwiartki i pusty sektor; dowolna liczba części generowana kodem. |
| MONETY | Stragan, pojedyncze jabłko, karteczka z ceną, neutralna złota moneta z dynamiczną liczbą 1, 2 lub 5 (bez symbolu waluty). |

## Plansza 3 — czas i wzory

| Ekran | Potrzebne elementy |
|---|---|
| ZEGAR | Drewniana oprawa, tarcza z podziałką, wskazówka godzinowa, minutowa i oś osobno; położenia obliczane kodem. Cyfry odpowiedzi zależne od formatu 24 h/12 h; przy nauce 24 h podawać porę dnia umożliwiającą rozróżnienie np. 03:30 i 15:30. |
| ZEGAR: USTAW | Jak ZEGAR, plus podświetlenie aktywnej wskazówki i strzałki. |
| KALENDARZ | Ikona kalendarza, pusta kartka, kolorowe znaczniki dni i podświetlenie. Nazwy skrócone na kartce, pełne nazwy dni w trzech osobnych wierszach odpowiedzi. |
| WZORY | Kwadrat, trójkąt, koło w powtarzalnej palecie; puste pole z pytajnikiem rysowanym przez grę. |
| KSZTAŁTY | Pusta kratka mozaiki, kolorowe klocki, pionowa linia symetrii, próbki kolorów. |
| FORMAT GODZINY | Nowy ekran rodzica (proponowana ścieżka: RODZIC → KONTO → FORMAT GODZINY), trzy wiersze AUTO / 24 H / 12 H; bez nowych ilustracji. Automatycznie: format systemowy zegarka, jeśli dostępny przez API; w przeciwnym razie format regionu wybranego miasta, np. 24 h w Polsce. Ręczny wybór ma pierwszeństwo. |

## Plansza 4 — język i logika

| Ekran | Potrzebne elementy |
|---|---|
| LITERY | Ikona książki i ołówka; pojedyncze ilustracje słów, m.in. kot; ten sam układ do sylab oraz rymów. |
| CZYTANIE | Ikona księgi z piórem, skalowalny pusty dymek, zestaw ilustracji słów: np. kot, drzewo. |
| KOLORY | Ikona kolorowych figur, identyczne klocki w różnych kolorach, osobne stany zaznaczenia. |
| PAMIĘĆ | Ikona dwóch kart, rewers i awers karty, małe ilustracje do par; obrót karty/odsłonięcie jako 2–3 klatki. |
| LOGIKA | Trawa, kamień, ścieżka, bohater, flaga, strzałki ruchu; ruch bohatera na siatce i 2 klatki chodu. |

## Plansza 5 — przyroda, zagadki i uczucia

| Ekran | Potrzebne elementy |
|---|---|
| PRZYRODA | Ikona krowy, zwierzęta (krowa, kura, świnia), butelka mleka; wymienne obrazki następnych pytań i tło łąki. |
| ZAGADKI | Zwierzęta, ogon, mleko, symbol dźwięku (do wskazówki „miauczy”); zestaw wymiennych wskazówek. |
| UCZUCIA | Jedna twarz bohatera w kilku wariantach jako bodziec. Na odpowiedziach pełne słowne nazwy emocji (RADOŚĆ, SMUTEK, ZŁOŚĆ), po jednym przycisku na wiersz; nie dopasowywać identycznych obrazków. Dla niższego wieku do ustalenia wariant nieczytelniczy z różnymi symbolami sytuacji. |
| SŁÓWKA | Ikona dźwięku/dymka, ilustracje słownictwa; etykiety odpowiedzi jako tekst w osobnych wierszach, aby pomieścić dłuższe słowa. Gra obecna wyłącznie w polskiej wersji TimeCraft. |

## Plansza 6 — zręczność

Bez oprawy pola gry. Cały obszar poniżej stałego nagłówka jest jedną sceną. Licznik, serca, sterowanie i WRÓĆ są nakładane na tło gry.

| Ekran | Potrzebne elementy |
|---|---|
| WAGONIK | Osobne, powtarzalne moduły trasy: proste szyny, wzniesienie, luka, niska belka, podpory i kryształy; tło jaskini, latarnia z migotaniem, osobne szmaragdy. Wagonik, bohater: jazda/skok/schylanie/miecz; serca. Moby (zombie, pająk, szkielet) z biomów dostępnych graczowi: po 2 klatki ruchu i 1 klatce trafienia. |
| RÓWNOWAGA | Tło trawy i ziemi, podpora, ruchoma deska z trzema czytelnymi polami, niebieski kryształ, strzałki. Przechylenie deski i przesunięcie kryształu obliczane kodem. |
| KOMPAS | Tło lasu, tarcza z podziałką, ruchoma igła i oś; dynamiczny znacznik celu, opcjonalne strzałki. |
| KONIEC GRY | Ikona danej gry, szmaragd, flaga, trofeum, wspólny pasek nagród/XP, wariant ilustracji gry. |

## Do akceptacji przed produkcją

- Podglądy to statyczne makiety. Przykładowe nagrody, wyniki, odblokowania i zakres poziomów dla wieku 6 lat nie przesądzają jeszcze parametrów gry. Docelowy zakres dla wieku 4–5 / 6 / 7–8 / 9–10 należy ustalić osobno. Poziom 6 ułamków przeznaczony jest dla 9–10 lat.
- Weryfikacja dostępu do formatu czasu systemowego opaski (alternatywa: ustawienie regionu miasta) oraz do czujników opaski przed implementacją kompasu i przechyłu. Sterowanie dotykowe pozostaje dostępne; w razie braku rzeczywistego kierunku świata kompas ma być ćwiczeniem z wirtualną orientacją, nie pomiarem fizycznej północy.
- Makiety v3: 30 ekranów, 6 plansz, jeden nowy ekran rodzica. Pełnoekranowe tła koncepcyjne powstały z ilustracji wygenerowanych w stylu oryginalnego TimeCraft: pionowe tablice w kamiennej szkole, nauczyciel, biblioteka, stragan, kopalnia, łąka i grota. Obiekty zadań i tekst nałożono osobno. Wszystkie grafiki przyszłego pakietu produkcyjnego będą odseparowane od tekstów oraz parametrów zadań. Obecne ilustracje i układy są wyłącznie podglądami, nie gotowymi arkuszami sprite'ów.
