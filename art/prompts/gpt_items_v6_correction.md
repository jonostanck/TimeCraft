# TimeCraft Items v6: ostatnia poprawka po v5 (tylko 11 plików)

v5 jest przyjęte: kilofy, łopaty, motyki, miecze, zbroje, szmaragd, aksolotle, lamy, owce i króliki są dobre i zostają bez zmian (`11_v5_dobre.png`). Popraw tylko to, co poniżej. Zachowaj ID, ścieżki, 22 × 22, paletę i alfę 0/255.

1. **Siekiery** (`wooden/stone/copper/iron/golden/diamond/neverite_axe`): wciąż wyglądają jak młotki, bo główka to symetryczny prostokąt (`10_v5_do_poprawy.png`, górny rząd).
   - Rysuj siekierę jak na planszy 16: ostrze tylko z jednej strony trzonka, szerokie i zakrzywione, w kształcie półksiężyca lub klina;
   - jasna krawędź tnąca po zewnętrznej stronie;
   - z drugiej strony trzonka nic albo mały obuch.
2. **Kusza** (`crossbow`): ma być poziomym łukiem na kolbie z naciągniętą cięciwą i bełtem, a nie skrzyżowanymi kijami.
3. **Papugi: ikony i figury** (`parrot_blue/gray/green/yellow` + `_icon`, `_sleep`): tylko czerwona czyta się jako papuga. Pozostałe wyglądają jak smoki lub dinozaury.
   - Użyj dokładnie sylwetki czerwonej papugi: zakrzywiony dziób, oko, skrzydło i długi ogon. Zmień tylko kolory.
   - Każda odmiana ma kontrastowe skrzydło lub ogon, tak jak czerwona ma niebiesko-żółte.
4. **Kontrola:** każdy plik ×8 obok planszy 16 i obok dobrej ikony v5. Odeślij tylko zmienione pliki, `CHANGES_V6.json` i wynik `verify`.
