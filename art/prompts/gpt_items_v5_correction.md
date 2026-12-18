# TimeCraft Items v5: poprawka po v4 (tylko wskazane grafiki)

Pakiet v4 jest w większości bardzo dobry. Klejnoty, skarby, kwiaty, dekoracje, ryby, materiały, łupy, jedzenie i bloki zostają bez zmian, a **wzorem jakości dla poprawek są właśnie one** (`11_v4_dobre_wzor.png`) oraz plansze właściciela (`12_wzorzec_plansze.png`).

Popraw tylko to, co poniżej. Zachowaj ID, ścieżki, rozmiary (22 × 22), limity palety i alfę 0/255.

1. **Narzędzia i broń** (`<tier>_pickaxe/_axe/_shovel/_hoe/_sword`, 7 materiałów, oraz `bow`, `crossbow`). Teraz są za cienkie, bez konturu i mało kontrastowe, a siekiery wyglądają jak buławy (`10_v4_narzedzia_slabe.png`).
   - Rysuj jak na planszy 16 („TOOLS & WEAPONS”): ukośnie od lewego dołu do prawej góry, trzonek 2 px z ciemnym konturem, głowica wyraźna i większa, z 3–4 tonami materiału i 1–2 pikselami odblasku.
   - Każde narzędzie rozpoznawalne po sylwetce:
     - kilof: łuk z dwoma szpicami;
     - siekiera: szerokie ostrze z jednej strony;
     - łopata: łopatka;
     - motyka: poprzeczna płaska główka;
     - miecz: ostrze z jelcem.
   - Neweryt: ciemny fiolet, ale z jasnym konturem wewnętrznym albo odblaskiem, żeby był widoczny na ciemnym tle.
2. **Zbroje** (29 ikon): dodaj cieniowanie (3 tony i odblask) oraz ciemny kontur. Teraz to płaskie sylwetki.
3. **Szmaragd** (`emerald`, waluta): ma być oszlifowanym klejnotem z widocznymi fasetami i odblaskiem, jak „emerald” na planszy 16, a nie kulką.
4. **Zwierzęta: figury i ikony** do poprawy:
   - aksolotle (5 odmian): nieczytelne plamy, mają być widoczne skrzela, oczy i ogon;
   - papuga, lama, królik, owca: głowa i oko czytelne jak u kota, konia i świni z tego pakietu;
   - ta sama skala piksela co pies.
5. **Kontrola:** każdą poprawioną ikonę połóż ×8 obok odpowiednika z planszy 16 i obok dobrych ikon v4. Odeślij tylko zmienione pliki, nową listę zmian (`CHANGES_V5.json`) i wynik `verify`.
