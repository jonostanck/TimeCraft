# TimeCraft — podglądy gier edukacyjnych i zręcznościowych (polecenie dla GPT)

Wklej całość do GPT razem z plikami z folderu `tmp/gpt_gry` (01 menu v7, 02–04 ŚWIATY, PANEL RODZICA,
PRZERWA z pakietu v3, 15–16 panel rodzica TREŚCI i CZAS GRY (wzór wiersza z − +), 05–14 referencje wybrane przez właściciela (plansza AKADEMIA — MINIGRY EDUKACYJNE, LICZENIE / ZEGAR / RÓWNOWAGA w drewnie,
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

## Plansza 1 — AKADEMIA: wejście i wspólne ekrany (6 ekranów)

1. **AKADEMIA** — wybór gry: lista lub kafelki z ikoną i nazwą gry; przy każdej gwiazdki poziomu (1–6);
   gra zablokowana przyciemniona z kłódką i numerem poziomu w prawym górnym rogu; pager 1 / 4.
2. **Wybór poziomu** jednej gry (np. ZEGAR): poziomy 1–6, ukończone z gwiazdką, następny podświetlony.
3. **Dobra odpowiedź** w trakcie rundy (na przykładzie RACHUNKÓW): zielony kafelek z ptaszkiem, mała iskra.
4. **Podpowiedź** po złej odpowiedzi (na przykładzie LICZENIA): jedna błędna odpowiedź wyszarzona, nauczyciel
   wskazuje.
5. **Koniec rundy:** „SUPER!” z nauczycielem, zdobyte +10 XP i pasek poziomu, przycisk DALEJ (zielony).
6. **WIEK DZIECKA** w panelu rodzica (USTAWIENIA → TREŚCI), w wyglądzie panelu v3: wiersz WIEK z wartością
   4–5 / 6 / 7–8 / 9–10 i przyciskami − +; pod spodem krótko, co się zmienia (które gry i poziomy).

## Plansze 2–5 — 16 gier Akademii (po jednym ekranie na grę, plus 3 dodatkowe; 5 ekranów na planszę)

Na każdym ekranie przykładowe zadanie z podanego poziomu i trzy odpowiedzi. Napisy rysuje gra (gra wyjdzie po
polsku i angielsku, później w innych językach), więc **żadnych słów w grafice**: obrazki, cyfry i symbole muszą
być zrozumiałe w każdym języku.

**Zadania będą generowane kodem**, a nie zapisane na sztywno (plik gry ma być jak najlżejszy). Dlatego rysuj
grafikę z **małych, powtarzalnych klocków**, z których gra sama złoży dowolne zadanie: pojedyncze przedmioty
do liczenia (szmaragd, jabłko, klocek), cyfry i znaki działań na tablicy, pojedyncze kształty i kolory,
pojedyncze monety, ciężarki z miejscem na liczbę, karty pamięci, kratki mozaiki, buzie z osobnymi minami,
osobne wskazówki zegara. Jeden obrazek na jedną rzecz, a nie gotowe ilustracje całych zadań.

| Gra | Ekran przykładowy |
|---|---|
| LICZENIE | „ILE?” — 3 szmaragdy w drewnianej ramce, odpowiedzi 2 / 3 / 4 (poziom 1) |
| RACHUNKI | tablica „7 + 5 = ?” z jabłkami pod spodem, odpowiedzi 11 / 12 / 13 (poziom 2) |
| RACHUNKI: WAGA | waga szalkowa: na jednej szalce ciężarek 3 i 2, na drugiej „?”, „CO ZRÓWNOWAŻY WAGĘ?” — 4 / 5 / 6 |
| RACHUNKI: UŁAMKI | pizza podzielona na 4, dwie części zjedzone, „ILE ZOSTAŁO?” — ½ / ¼ / ¾ (poziom 6, 9–10 lat) |
| MONETY | **udawane złote monety 1, 2, 5 bez nazwy waluty i bez szmaragdów** (nie może się mylić z TARGIEM, gdzie płaci się naprawdę): na straganie jabłko z karteczką 3, „KTÓRE MONETY?” — trzy zestawy monet (poziom 2) |
| ZEGAR | duży zegar w drewnianej oprawie, „KTÓRA GODZINA?” — 3:00 / 3:30 / 4:00 (poziom 2) |
| ZEGAR: USTAW | zegar z dużymi wskazówkami do przestawiania strzałkami, cel „7:15” (poziom 4) |
| KALENDARZ | kartka kalendarza z kolorowymi kropkami dni, „JAKI DZIEŃ PO WTORKU?” (poziom 2) |
| WZORY | rząd ■ ▲ ■ ▲ ?, odpowiedzi ■ / ▲ / ● (poziom 2) |
| KSZTAŁTY | mozaika 4 × 4 z kolorowych klocków, lewa połowa gotowa, „DOKOŃCZ JAK W LUSTRZE”, pod spodem paleta 3 kolorów (poziom 3) |
| LITERY | obrazek kota, „NA JAKĄ LITERĘ?” — trzy litery (poziom 2); w podpisie: ten sam ekran służy też rymom i sylabom |
| CZYTANIE | dymek „KOT ŚPI NA KOCU.”, „O CZYM TO ZDANIE?” — dwa obrazki (poziom 4) |
| KOLORY | „KTÓRY INNY?” — trzy czerwone klocki i jeden niebieski (poziom 2) |
| PAMIĘĆ | siatka 3 × 2 zakrytych kart, dwie odkryte pary (poziom 2) |
| LOGIKA | ścieżka na trawie z kamieniami, bohater i flaga, strzałki ↑ → ↓ do ułożenia (poziom 3) |
| PRZYRODA | „KTO DAJE MLEKO?” — krowa / kura / świnka (poziom 1) |
| ZAGADKI | trzy obrazki-wskazówki (ogon, mleko, miauczy), „KTO TO?” — trzy zwierzęta (poziom 1) |
| UCZUCIA | duża buzia bohatera (smutna), „JAK SIĘ CZUJE?” — trzy buzie: radość / smutek / złość (poziom 1) |
| SŁÓWKA | nauka angielskiego (tylko w polskiej wersji gry; w angielskiej tej gry nie ma): obrazek jabłka, „PO ANGIELSKU?” — trzy słowa (poziom 1) |

Kolejność: plansza 2 LICZENIE, RACHUNKI, RACHUNKI: WAGA, RACHUNKI: UŁAMKI, MONETY; plansza 3 ZEGAR,
ZEGAR: USTAW, KALENDARZ, WZORY, KSZTAŁTY; plansza 4 LITERY, CZYTANIE, KOLORY, PAMIĘĆ, LOGIKA; plansza 5
PRZYRODA, ZAGADKI, UCZUCIA, SŁÓWKA.

## Plansza 6 — gry zręcznościowe (4 ekrany)

Nagłówek z ikoną działu jak wszędzie; sterowanie dotykiem duże, przechylanie nadgarstka tylko jako dodatek.
Bez limitu czasu i bez przegrywania na stałe.

1. **WAGONIK** — jazda w kopalni (jak MINECART RUN): bohater w wagoniku, szyny na belkach, szmaragdy do
   zebrania, kryształy, latarnia; u góry 3 serca i licznik przejechanych metrów; na dole trzy przyciski SKOK,
   SCHYL i MIECZ. Trasa jest losowana z kawałków (dziura w torach, nisko zawieszona belka, wzniesienie,
   szmaragdy) i robi się trudniejsza im dalej. Na torach stają też **moby ze światów, które dziecko już
   odblokowało** (np. zombie z Równin, pająk z Lasu, szkielet z Kopalni): przeskakuje je albo uderza mieczem.
   Pokaż na ekranie dziurę w torach i moba przed wagonikiem. Kawałki trasy i moby rysuj jako osobne,
   powtarzalne elementy (mob: 2 klatki ruchu i klatka trafienia).
2. **RÓWNOWAGA** — kryształ na desce nad trawą (jak na referencji), przechyl nadgarstek, żeby utrzymać go na
   jednym z trzech szerokich pól; strzałki ◀ ▶ jako zapas.
3. **KOMPAS** — kompas na środku, strzałka do wskazanej strony świata, „OBRÓĆ SIĘ NA PÓŁNOC”.
4. **Koniec gry** (wspólny dla wszystkich gier zręcznościowych, na przykładzie WAGONIKA): zebrane szmaragdy,
   najlepszy wynik, +5 XP, ZAGRAJ JESZCZE / WRÓĆ.

## Czego oczekuję

- 6 plansz PNG, na każdej 4–6 ekranów 212 × 520 obok siebie (albo 2×: 424 × 1040), z podpisem pod każdym
  ekranem (nazwa ekranu, jedno zdanie, co robi gracz).
- Wspólna paleta i ramki z naszego UI; na każdej planszy ta sama górna i dolna część ekranu.
- Krótka lista: jakie elementy graficzne będą potrzebne do każdego ekranu (tło sceny, ramki, ikony,
  postacie, animacje), żeby z niej powstał pakiet produkcyjny.
