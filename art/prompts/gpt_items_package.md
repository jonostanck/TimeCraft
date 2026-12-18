# TimeCraft — pakiet produkcyjny: przedmioty, zwierzęta i zbroje (polecenie dla GPT)

Wklej w nowej rozmowie z GPT i dołącz pliki z folderu `tmp/gpt_przedmioty`:
- `00_polecenie.md` (to polecenie);
- `01_items.md`: **lista przedmiotów** (jedyne źródło prawdy: id, nazwy PL / EN, sekcje);
- `02_ip_safe_renames.md`: zasady nazw;
- `10`–`17`: wcześniejsze plansze referencyjne (styl, nie lista);
- `20_pies_stoi_natywny.png`, `21_pies_spi_natywny.png`: obecny zwierzak w grze w rozmiarze ekranu, wzór
  rozmiaru i stylu figur (`20_pies_stoi.png`, `21_pies_spi.png`: te same powiększone ×4 do oglądania);
- `22_slownik_przyklad.png`: arkusz słownika Akademii, **wzór tylko układu arkusza** (numer, id, podpisy).
  Jego obrazki są za proste i nie są wzorem stylu;
- `30_wzorzec_24x22/` i `31_wzorzec_powiekszony_8x.png`: **ikony menu głównego, wzorzec jakości**;
- `32_bohater_piesek_4x.png` i `33_ekrany_gry/`: bohater, piesek i ekrany z gry, wzorzec jakości figur;
- `34_porownanie_stare_vs_v6_8x.png`: po lewej ikona z gry (tak ma być), dalej obrazki Akademii v6 (tak nie).
- `40_wzorzec_jakosci.png`, `41_wzorzec_w_skali_opaski.png`: **wycinki z plansz: wzorzec jakości** (najważniejsze).

---

Robimy grę TimeCraft na opaskę Xiaomi Smart Band 10 (ekran 212 × 520 px, dzieci 4–10 lat, PL i EN). Potrzebuję
**pakietu produkcyjnego wszystkich przedmiotów, zwierząt i zbroi** w tym samym formacie co pakiet Akademii v6:
natywne PNG, manifest, arkusze podglądu z podpisami, README z rozmiarami i `verify`.

## Jakość: najważniejsze

**Wzorzec jakości to plansze 10–17**, a najdokładniej wycinki w `40_wzorzec_jakosci.png` (bohater, zwierzęta,
jedzenie, narzędzia z planszy 16). `41_wzorzec_w_skali_opaski.png` to te same wycinki w wielkości, w jakiej
opaska pokaże Twoje ikony (×2). **Tak mają wyglądać Twoje pliki na ekranie.**

Te obrazki to sprite'y na siatce ok. 16–20 px, czyli **mniejsze niż Twoje 22 × 22**. Rozmiar wystarcza.
Poprzednie paczki (v6, próbka v7) wyszły źle, bo obrazki były płaskie i uproszczone, a nie dlatego, że
było za mało pikseli. Na planszach 10–17 każda rzecz ma:

- **Kontur:** ciemny, 1 px, zamknięty wokół całej sylwetki (na wycinkach: prawie czarny brąz / granat).
- **Cieniowanie:** 3–5 tonów każdego materiału (cień, baza, jasny, odblask).
  Światło z lewej góry. Odblask to 1–3 jasne piksele (jabłko, szmaragd, wiadro).
  Żadnych płaskich plam jednego koloru.
- **Charakter:** typowe cechy, które dziecko rozpozna od razu: łaty krowy, pręgi kota, grzebień kury,
  ryjek świni, pióra papugi, ziarenka truskawki, słoje drewna na trzonku narzędzia.
- **Kolory:** nasycone i jasne, jak na wycinkach.
  Każdy materiał ma swój stały zestaw tonów (drewno, kamień, żelazo, złoto, diament, neveryt).
- **Wypełnienie:** obiekt wypełnia pole, co najmniej 20 z 22 px w szerokości albo wysokości.
- **Figury zwierząt:** jak zwierzęta na wycinku „PETS & ANIMALS” i piesek z gry (pliki 20–21):
  duża głowa, wyraźne oko, kontur, cieniowanie sierści.
- **Bajty:** nie oszczędzaj ich kosztem wyglądu. Pakowanie robi build gry (bezstratnie).
- **Kontrola:** obok każdej swojej ikony ×8 połóż odpowiadający wycinek z `40_wzorzec_jakosci.png`.
  Jeśli Twoja ikona ma mniej tonów, słabszy kontur albo mniej charakteru, popraw ją przed wysłaniem.

Ikony menu głównego i bohater z gry (pliki 30–33) pokazują, że w tej grze ta jakość już jest.
Grafiki Akademii v6 i v7 **nie są wzorem**.

**Najpierw próbka:**
- 12 ikon: 3 narzędzia, 2 zbroje, 2 bloki, 2 jedzenie, 1 kwiat, 1 skarb, 1 ryba;
- do tego 2 zwierzęta (stojące i śpiące) i 2 ikony mobów.

Pokaż je na jednej planszy obok ikon z `30_wzorzec_24x22` i bohatera: w powiększeniu 8× i w skali ekranu (×2).
Cały pakiet dopiero po akceptacji próbki.

## Co narysować

1. **Ikona każdego przedmiotu z `01_items.md`**, każdy wiersz z id, także wiersze zbiorcze rozpisane na
   pojedyncze rzeczy: `<wood>_planks` = 11 desek, `<colour>_wool` = 16 wełen, `<tier>_pickaxe` / `_axe` /
   `_shovel` / `_hoe` / `_sword` = po 7 (wooden, golden, stone, copper, iron, diamond, neverite), zbroja
   `<tier>_helmet` / `_chestplate` / `_leggings` / `_boots` = 28 + `turtle_shell`, kwiaty (33), skarby (33),
   klejnoty światów (11), ryby, jedzenie, dekoracje, części domu. Sprawdź liczby z tabelą §27 „Counts”.
   Wiersze w nawiasach (np. „(milk, honey, …) see their sections”) to odsyłacze: bez nowych ikon.
2. **Zwierzęta (§9):** wszystkie 22 rodziny i **86 odmian kolorystycznych**, każda jako:
   - **figura stojąca** w rozmiarze i skali piksela psa z `20_pies_stoi.png` (60 × 59 px ekranu; zwierzęta
     większe lub mniejsze od psa zachowują proporcje, ale tę samą skalę piksela), łapy na dolnej krawędzi;
   - **figura śpiąca** jak `21_pies_spi.png`;
   - **ikona** 22 × 22 px grafiki (głowa lub całe zwierzę, jak ikony przedmiotów) do list, encyklopedii
     i Akademii;
   - **jajko** odmiany (§9: jajka wykluwają się od razu, ale skrzynia pokazuje jajko): 22 × 22.
   Ryby (11) jako figury pływające zamiast śpiących.
3. **Moby (§11):** tylko ikona 22 × 22 każdego z 11 mobów do encyklopedii.
   Figur mobów w tym pakiecie nie rysuj (osobne zamówienie).

## Format

- **Ikony: 22 × 22 px grafiki** (slot przedmiotu w grze ma 44 × 44 px).
  Jeden piksel grafiki = 2 × 2 px ekranu (opaska powiększa ×2), ta sama skala co ikony menu 24 × 22.
- **Wszystkie obrazki:** przezroczystość binarna, bez wygładzania i półprzezroczystych krawędzi.
  Cieniowanie rysowane pikselami, tak jak w ikonach menu.
  Limit kolorów: ≤ 32 na ikonę.
- **Figury zwierząt:** w natywnej skali piksela psa i bohatera, ≤ 48 kolorów.
  Jedna figura = jeden PNG, bez pustych marginesów.
- Nazwy plików = id z `01_items.md` (zwierzęta: `<rodzina>_<odmiana>` jak w §9, np. `cat_calico`,
  `cat_calico_sleep`, `cat_calico_icon`, `cat_calico_egg`).
- Arkusze podglądu po kategoriach (jak `22_slownik_przyklad.png`): numer, id, nazwa PL i EN pod każdą
  rzeczą. Nie pakować ich do gry.
- `manifest.json`: plik, rozmiar w px, bajty, sekcja, nazwy PL / EN; dla figur punkt podparcia (środek łap).
- README: liczby na sekcję zgodne z §27, suma bajtów, lista rzeczy, których nie dało się narysować
  czytelnie, z propozycją.

## Zasady

- **Nazwy wyłącznie z `01_items.md`** i zasad `02_ip_safe_renames.md`. Plansze 10–17 pokazują styl i dawne
  pomysły: ich nazwy (np. netherite, creeper, enderman, end stone) nie obowiązują. Własne projekty w stylu
  TimeCraft, bez kopiowania modeli, tekstur ani sprite'ów innej gry.
- Jeden styl dla wszystkich ikon: ten sam kąt (rzeczy lekko z boku, bloki jako ukośny sześcian jak na
  planszach), to samo światło z lewej góry, ciemny kontur.
- Odmiany tego samego (narzędzia 7 materiałów, 16 wełen, 11 desek, kolory zwierząt) rysuj z jednego wzoru
  ze zmienioną paletą, żeby były spójne i rozróżnialne po kolorze.
- Czytelność dla dziecka 4–8 lat na małym ekranie: wyraźna sylwetka i kontur. Szczegół i cieniowanie
  zostają, jak w ikonach menu. Prostota nie znaczy płaskich plam.
- Słownik Akademii to osobne zamówienie, nie ten pakiet.
- Przed oddaniem porównaj sam każdy arkusz z `40_wzorzec_jakosci.png` i `31_wzorzec_powiekszony_8x.png`.
  Co wygląda prościej niż ikony menu, popraw.

Na koniec: arkusze podglądu, ZIP z pakietem, README i wynik `verify`.
