# TimeCraft — podglądy gier edukacyjnych i zręcznościowych (polecenie dla GPT)

Wklej całość do GPT razem z załącznikami: menu v7 (`art/source/menu/menu_pl_1.png`), pakiet sekcji v3
(`art/source/sections/boards/worlds_pl_1.png`, `parent_pl_panel.png`, `break_pl.png`) i referencjami
wybranymi przez właściciela (plansza AKADEMIA — MINIGRY EDUKACYJNE, LICZENIE / ZEGAR / RÓWNOWAGA w drewnie,
ACADEMY: MATH i ACADEMY: PATTERNS z nauczycielem, UI KIT, MINECART RUN).

---

Przygotuj **podglądy ekranów** (na tym etapie same plansze, bez pakietu assetów) wszystkich gier
edukacyjnych i zręcznościowych TimeCraft: tarczy i gry na opaskę Xiaomi Smart Band 10 dla dzieci 4–8 lat.
Po akceptacji podglądów zamówię z nich pakiet produkcyjny, tak jak przy Światach i Panelu rodzica (v3).

## Zasady wspólne (jak w pakietach v1–v3, obowiązkowe)

- **Ekran 212 × 520 px, pionowy (≈ 0,41).** Referencje pokazują szerszy zegarek (≈ 0,6): bierz z nich
  tylko styl, **nigdy proporcje**. Każdy ekran rysuj w 212 × 520 (albo 424 × 1040 i dokładnie 2×).
- **1 piksel grafiki = 2 × 2 px ekranu**, siatka jak w menu v7. Bez antyaliasingu, binarna alfa,
  skalowanie wyłącznie nearest-neighbor.
- **Ekran to pigułka.** Pełna szerokość tylko między y 100 a 420; góra i dół to półelipsy 100 px wysokie
  (promień x 106). Pierwszy widoczny x: y 10 → ~60, y 20 → ~42, y 40 → ~22, y 60 → ~12, y 80 → ~4 (dół
  lustrzanie). W wycięte rogi nic poza tłem #1D1828.
- **Ramy ekranu bierz z naszego UI, nie rysuj ich od nowa:** tło #1D1828, kolorowa ikona działu
  wyśrodkowana w górnym zwężeniu (48 × 44 przy x 82, y 10), tytuł pod nią (środek y 68, Jersey 20, biały,
  ciemny cień), linia 2 px #77698D na y 90 od x 14 do 198, na dole WRÓĆ 120 × 46 przy x 46, y 440,
  pager 30 × 30. Ramki kafelków i wierszy jak w menu v7 (fiolet #443B55, rant #B2A1C0); wciśnięty lub
  dobry kafelek **zielony jak w menu** (#407C1E, rant #B1DF78).
- **Tylko dwa fonty: Jersey 20 i Jersey 10.** Tekst rysuje gra (PL i EN), więc na planszach przykładowy
  tekst po polsku, ale żaden napis nie może być częścią grafiki.
- **Cele dotyku co najmniej 40 × 40 px.** Odpowiedź to zawsze „dotknij jednej z trzech” (albo dotknij
  kilku rzeczy, ustaw wskazówki, dotknij strzałek). Bez klawiatury. Słowa tylko tam, gdzie czytanie jest
  umiejętnością; poza tym obrazki, liczby i symbole.
- Pixel art w duchu gier blokowych, ale oryginalny: **bez nazw, logo i tekstur Minecrafta**, bez smoka.
  Waluta to zielone szmaragdy.

## Estetyka (najbliżej referencji właściciela)

- Pole gry każdej gry to **mała ilustrowana scena** jak na referencjach: tablica szkolna w drewnianej
  ramie i stary nauczyciel z siwą brodą przy biurku z globusem i książkami (rachunki); biblioteczka z oknem,
  księgą i piórem (wzory); kamienne tło z drewnianymi przyciskami i szmaragdami (liczenie); duży zegar w
  drewnianej oprawie na ścianie z kamienia (zegar); kryształ na desce nad trawą i ziemią (równowaga);
  wagonik w kopalni z belkami, latarnią, stalaktytami i kryształami (wagonik).
- Wspólny wygląd Akademii: fioletowo-granatowy, z drewnem i kamieniem jako ramami pola gry, tak jak na
  planszy AKADEMIA — MINIGRY EDUKACYJNE. Każda gra ma własną kolorową ikonę w nagłówku.
- Pod linią nagłówka **pasek postępu rundy** z segmentami (runda ma 3–5 zadań, np. 3 / 5).
- Dobra odpowiedź: kafelek zielony z ptaszkiem. Zła: krótko czerwony, bez kary, można spróbować dalej.
- Wszystko musi pasować do obecnej gry: tła ekranów, ramki, przyciski i nagłówki jak w ŚWIATACH i
  PANELU RODZICA.

## Plansza 1 — AKADEMIA: wejście i wspólne ekrany (5 ekranów)

1. **AKADEMIA** — wybór gry: lista lub kafelki z ikoną i nazwą gry; przy każdej gwiazdki poziomu (1–5);
   gra zablokowana przyciemniona z kłódką i numerem poziomu w prawym górnym rogu; pager 1 / 3.
2. **Wybór poziomu** jednej gry (np. ZEGAR): poziomy 1–5, ukończone z gwiazdką, następny podświetlony.
3. **Dobra odpowiedź** w trakcie rundy (na przykładzie RACHUNKÓW): zielony kafelek z ptaszkiem, mała iskra.
4. **Podpowiedź** po złej odpowiedzi (na przykładzie LICZENIA): jedna błędna odpowiedź wyszarzona, nauczyciel
   wskazuje.
5. **Koniec rundy:** „SUPER!” z nauczycielem, zdobyte +10 XP i pasek poziomu, przycisk DALEJ (zielony).

## Plansze 2–4 — 14 gier Akademii (po jednym ekranie na grę, 5 ekranów na planszę)

Na każdym ekranie przykładowe zadanie z podanego poziomu i trzy odpowiedzi.

| Gra | Ekran przykładowy |
|---|---|
| LICZENIE | „ILE?” — 3 szmaragdy w drewnianej ramce, odpowiedzi 2 / 3 / 4 (poziom 1) |
| RACHUNKI | tablica „7 + 5 = ?” z jabłkami pod spodem, odpowiedzi 11 / 12 / 13 (poziom 2) |
| SKLEPIK | jabłko za 3 szmaragdy i sakiewka z 5, „STAĆ CIĘ?” — TAK / NIE (poziom 2) |
| ZEGAR | duży zegar z tarczą, „KTÓRA GODZINA?” — 3:00 / 3:30 / 4:00 (poziom 2) |
| KALENDARZ | kartka kalendarza z dniem tygodnia, „JAKI DZIEŃ PO WTORKU?” (poziom 2) |
| WZORY | rząd ■ ▲ ■ ▲ ?, odpowiedzi ■ / ▲ / ● (poziom 2) |
| LITERY | obrazek kota, „NA JAKĄ LITERĘ?” — K / M / L (poziom 2) |
| CZYTANIE | dymek „KOT ŚPI NA KOCU.”, „O CZYM TO ZDANIE?” — dwa obrazki (poziom 4) |
| KOLORY | „KTÓRY INNY?” — trzy czerwone klocki i jeden niebieski (poziom 2) |
| PAMIĘĆ | siatka 3 × 2 zakrytych kart, dwie odkryte pary (poziom 2) |
| LOGIKA | ścieżka na trawie z kamieniami, bohater i flaga, strzałki ↑ → ↓ do ułożenia (poziom 3) |
| PRZYRODA | „KTO DAJE MLEKO?” — krowa / kura / świnka (poziom 1) |
| ZAGADKI | trzy obrazki-wskazówki (ogon, mleko, miauczy), „KTO TO?” — trzy zwierzęta (poziom 1) |
| SŁÓWKA | obrazek jabłka, „PO ANGIELSKU?” — APPLE / DOG / RED (poziom 1) |

Kolejność: plansza 2 LICZENIE, RACHUNKI, SKLEPIK, ZEGAR, KALENDARZ; plansza 3 WZORY, LITERY, CZYTANIE,
KOLORY, PAMIĘĆ; plansza 4 LOGIKA, PRZYRODA, ZAGADKI, SŁÓWKA i ZEGAR poziom 4 (ustawianie wskazówek
przeciąganiem albo strzałkami).

## Plansza 5 — gry zręcznościowe (5 ekranów)

Nagłówek z ikoną działu jak wszędzie; sterowanie dotykiem duże, przechylanie nadgarstka tylko jako dodatek.
Bez limitu czasu i bez przegrywania na stałe.

1. **WAGONIK** — jazda w kopalni (jak MINECART RUN): bohater w wagoniku, szyny na belkach, szmaragdy do
   zebrania, kryształy, latarnia; u góry 3 serca i licznik; na dole dwa przyciski SKOK i SCHYL.
2. **WAGONIK — koniec przejazdu:** zebrane szmaragdy, +5 XP, ZAGRAJ JESZCZE / WRÓĆ.
3. **RÓWNOWAGA** — kryształ na desce nad trawą (jak na referencji), przechyl nadgarstek, żeby utrzymać go na
   jednym z trzech szerokich pól; strzałki ◀ ▶ jako zapas.
4. **ŁOWISKO** — staw z pomostem, spławik z bąbelkiem, przyciski ZARZUĆ / WYCIĄGNIJ (bez refleksu).
5. **KOMPAS** — kompas na środku, strzałka do wskazanej strony świata, „OBRÓĆ SIĘ NA PÓŁNOC”.

## Czego oczekuję

- 5 plansz PNG, na każdej 5 ekranów 212 × 520 obok siebie (albo 2×: 424 × 1040), z podpisem pod każdym
  ekranem (nazwa ekranu, jedno zdanie, co robi gracz).
- Wspólna paleta i ramki z naszego UI; na każdej planszy ta sama górna i dolna część ekranu.
- Krótka lista: jakie elementy graficzne będą potrzebne do każdego ekranu (tło sceny, ramki, ikony,
  postacie, animacje), żeby z niej powstał pakiet produkcyjny.
