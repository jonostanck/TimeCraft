# Akademia v7 — poprawka po próbce (właściciel 2026-12-18: jakość za słaba)

Próbka v7 jest nie do przyjęcia, a błąd jest w moim poprzednim zamówieniu, nie w Twoim rysunku: 24×24 powiększone ×4 daje piksel 4×4 na ekranie. To za mało pikseli na rozpoznawalny obrazek i za grubo w porównaniu z resztą Akademii, gdzie piksel ma 2×2.

Wzorem jakości są złożone ekrany z zaakceptowanych plansz (`10_plansze_zaakceptowane/`), np. kot w LITERACH, szmaragdy w LICZENIU, jabłko w MONETACH i krowa, kura i świnia w PRZYRODZIE. Tak mają wyglądać na opasce: tyle samo szczegółu, cieniowania i charakteru. Potem zostało to spłaszczone do 22–24 px i dlatego wyszło źle. Nie upraszczaj.

## Nowa specyfikacja (zastępuje 24×24 ×4 / ×2)

- **Każdy obrazek słownika i przedmiot gry: jeden plik 40×40 px natywnie.** Rysuj go na tej siatce od zera; nie skaluj obrazka z 24 px.
  - Na tablicy wyświetlany ×2, czyli 80×80 na ekranie, piksel 2×2 jak cała Akademia.
  - W kafelkach odpowiedzi i kartach pamięci wyświetlany ×1, czyli 40×40.
- Obiekt wypełnia płótno: najdłuższy bok ma 34–40 px, z przezroczystym marginesem 0–3 px. Tło przezroczyste, alfa binarna.
- Paleta nie ma twardego limitu. Liczy się cieniowanie z 3–4 tonami na barwę, jasne światło, czytelny kontur i typowe cechy rzeczy (kot: pręgi, wąsy, oczy; krowa: łaty, rogi, wymię). Bez dithera i bez szumu.
- Twarze emocji: 40×40 w tej samej zasadzie. Moby zostają w swoich zatwierdzonych rozmiarach.
- Kontrola przed oddaniem: plansze próbne złożone z TYCH plików. Obrazek na tablicy ×2, odpowiedzi ×1, tylko całkowity zoom. Obok każdej plansza zaakceptowana 1:1. Jeśli twój obrazek jest bardziej kanciasty albo mniej szczegółowy od tego na planszy, popraw go przed wysłaniem.
- Najpierw ta sama próbka: 12 słów, 7 przedmiotów i 2 twarze w nowym rozmiarze, plus 4 ekrany porównawcze. Dopiero po akceptacji reszta 500.
