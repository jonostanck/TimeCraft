# TimeCraft — Panel rodzica v3

## 1. Treści / Content
- Menu w normalnej kolejności 6 + 6 + 5. Akademia, Kopalnia, Las (dział pozyskiwania drewna, nie biom!), Łowisko, Farma, Spacer; Warsztat, Plecak, Zwierzaki, Dom, Bohater, Światy; Skrzynia, Zadania, Trofea, Targ, Encyklopedia. Ustawienia są zawsze dostępne, zabezpieczone PIN-em.
- Każdy przełącznik odpowiada stabilnemu ID tile z menu v7. Domyślnie wszystkie włączone. Przykładowe stany OFF na planszach służą ilustracji.
- W przypadku wyłączenia działu dziecko nadal widzi kafelek, ale przygaszony, z kłódką; przy próbie wejścia komunikat „Wyłączone przez rodzica”. Nie udostępniaj obejścia przez zadania lub skróty. Przechowuj ACL w trwałych ustawieniach aplikacji. Wyłączony dział nie usuwa danych i nie blokuje wewnętrznych zależności, np. wyłączenie Plecaka nie usuwa ekwipunku i nie zatrzymuje craftingu; wyłączenie Światów blokuje zmianę biomu, nie usuwa obecnego świata; wyłączenie Spaceru blokuje ekran aktywności, nie zwykły odczyt kroków na tarczy.
- Nie generuj obowiązkowych lub nieosiągalnych zadań wymagających wyłączonego działu. Po ponownym włączeniu stan nie ulega zmianie. Wyłączenie nie wpływa na uprawnienia wynikające z poziomu postaci.
- Widok trzech stron, 6 wierszy 188×42 px max, x=12; y=102+48*i; ikona 30×28; kontrolki 40×22. Pager y=394.

## 2. Postępy / Progress
Jednolity zakres ostatnich 7 dni kalendarzowych, w tym dzisiaj, według lokalnej strefy czasu. Statystyki aktywności w grze, a nie rzeczywiste czasy aktywności urządzenia: czas gry obejmuje czas spędzony w aktywnej sekcji, bez przerwy, tarczy zegara i ustawień rodzica. Spacer: licz kroki odnotowane przez funkcję Spacer; jeżeli czujnik obejmuje wszystkie kroki, opisz zakres bez mylenia go z czasem gry.
- Strona 1: całkowity czas gry, 7 słupków, liczba minut nad każdym, skrót dnia pod nim, ostatni słupek (dziś) w niebieskim kolorze, średnia dzienna. Przy wartościach większych niż 60 skaluj wysokość do maksimum na wykresie, bez obcinania wartości liczbowej. Przykład: 15+36+23+54+42+30+10 = 210 min = 3 h 30 min; średnia 30 min.
- Strona 2: nauka, ruch i zbieranie — ukończone lekcje, wykopane bloki, zebrane drewno, złowione ryby, zebrane plony, kroki na spacerze.
- Strona 3: rozwój i odkrycia — stworzone przedmioty, interakcje opieki, postawione bloki, zdobyte elementy bohatera, liczba unikalnych odwiedzonych światów, nowe wpisy encyklopedii.
- Strona 4: nagrody i handel — otwarte skrzynie, ukończone zadania, zdobyte trofea, transakcje.
- Plecak nie ma osobnego licznika czynności, bo jest widokiem stanu ekwipunku, nie aktywnością. Nie sumuj różnych jednostek w jedną liczbę.
- Dane przykładowe na planszach są tylko do demonstracji. Implementacja nie powinna kopiować przykładowych wartości.
- Oszczędność pamięci: 7 dziennych rekordów w buforze pierścieniowym, licznik sekund aktywnej gry i liczniki zdarzeń per dzień; deduplikuj odwiedzone światy przez maskę bitową. Zapisuj stan okresowo i przy wyjściu, z obsługą zmiany daty. Nie zapisuj historii każdego pojedynczego kliknięcia ani danych poza urządzeniem tylko po to, aby narysować wykres. 
- Wykres rysowany programowo, sprite'y bez tekstu. Liczniki krótkie, np. 8 420; jeśli większe niż dostępna szerokość użyj uzgodnionego kompaktowego formatu, a nie mniejszej nieczytelnej czcionki.

## 3. Czas gry i ustawienia
- Ręczna blokada rozgrywki — WSTRZYMAJ GRĘ / PAUSE PLAY w sekcji CZAS GRY — do odwołania przez rodzica; pozostawia normalną funkcję zegara.
- BLOKADA USTAWIEŃ to osobna funkcja w sekcji KONTO, nie w CZAS GRY. PIN jest obowiązkowy i nie ma przełącznika OFF. Przycisk otwiera zmianę PIN po wcześniejszym uwierzytelnieniu. Pierwsze uruchomienie wymaga ustanowienia PIN-u i powtórzenia go; przejście z panelu do dziecka zamyka sesję rodzica.
- ZMIANA PIN: rodzic potwierdza dotychczasowy PIN, następnie nowy PIN dwukrotnie. Po kilku błędnych próbach wprowadź czasowe opóźnienie (np. 5 błędów → 60 s); blokada prób nie może zniknąć po zwykłym zamknięciu ekranu. Nie przechowuj PIN jawnie, wykorzystaj dostępny mechanizm platformy.
- ZAPOMNIANY PIN: brak uniwersalnego kodu ani resetu z niezabezpieczonego ekranu gry. Ostateczny powrót do stanu początkowego przez dostępną właścicielowi procedurę resetu urządzenia lub trwałego stanu aplikacji, z utratą postępu i konfiguracji. Trzeba zweryfikować możliwości Xiaomi Smart Band 10 oraz zakres skutków resetu przed wdrożeniem; nie zakładać, że reset zachowa watchface lub na pewno usunie jego dane. Po resecie rodzic musi ponownie ustawić PIN.
- ZACZNIJ OD NOWA dostępne tylko po PIN, potwierdzane dwa razy. Normalny reset postępu gry nie powinien samoczynnie wyłączać ochrony rodzicielskiej.
