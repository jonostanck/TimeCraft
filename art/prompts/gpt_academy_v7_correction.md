# Akademia v7: poprawka po próbce (właściciel 2026-12-18: jakość za słaba)

Próbka v7 jest za słaba. Problemem nie jest liczba pikseli, tylko sposób rysowania: obrazki są płaskie, bez wyraźnego konturu i cieniowania. Dodatkowo powiększenie ×4 dało za grube piksele.

**Wzorzec jakości:** `40_wzorzec_jakosci.png`, czyli wycinki z plansz właściciela: bohater, zwierzęta, jedzenie i narzędzia. `41_wzorzec_w_skali_opaski.png` pokazuje te same wycinki w wielkości, w jakiej zobaczy je dziecko na opasce. Sprite'y na tych planszach mają ok. 16–20 px, a mimo to każdy jest od razu rozpoznawalny. Tak samo mają wyglądać złożone ekrany z `10_plansze_zaakceptowane/` (kot, szmaragdy, jabłko, krowa).

## Specyfikacja (zastępuje wszystkie wcześniejsze rozmiary)

- **Każdy obrazek słownika i przedmiot gry: 24 × 24 px natywnie.** Bez większych płócien.
  - Na opasce: ×3 na tablicy (72 px), ×2 w odpowiedziach i kartach (48 px), zawsze zoom całkowity.
  - Nigdy ×4.
- **Kontur:** ciemny, 1 px, zamknięty wokół całej sylwetki.
- **Cieniowanie:** 3–5 tonów każdego materiału, światło z lewej góry, odblask 1–3 jasnymi pikselami. Żadnych płaskich plam.
- **Charakter:** typowe cechy, które dziecko rozpozna od razu: łaty i rogi krowy, pręgi i wąsy kota, grzebień kury, ryjek świni, ziarenka truskawki, kapsel butelki.
- **Wypełnienie:** obiekt wypełnia pole, co najmniej 22 z 24 px w szerokości albo wysokości.
- Twarze emocji zostają 34 × 34 w tej samej zasadzie: kontur, cieniowanie, wyraźna mina. Moby zostają w swoich rozmiarach.
- Tło przezroczyste, alfa binarna, bez limitu bajtów. Pakowanie robi build gry.
- **Kontrola przed oddaniem:** każdy obrazek ×8 obok odpowiadającego wycinka z `40_wzorzec_jakosci.png`. Jeśli wygląda prościej, popraw go.
- Plansze próbne złóż z tych plików w skali opaski (×3 / ×2) i połóż obok `10_plansze_zaakceptowane/`.
- **Najpierw próbka:** te same 12 słów, 7 przedmiotów i 2 twarze. Dopiero po akceptacji reszta 500.
