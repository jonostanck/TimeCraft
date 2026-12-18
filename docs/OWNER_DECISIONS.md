# Owner decisions not yet in the other docs

Audit of every owner message from 2026-12-11 to 2026-12-17 (all chat sessions) against the repository,
done on 2026-12-17. The rules recorded elsewhere (GAME_RULES, ADRs, design briefs, content lists,
platform research) are not repeated here: this file holds what was found **only in chat, only in the
assistant's memory, or only as a code comment**, plus the docs that now contradict the owner.

Order of authority: a later owner message overrides an earlier one; `docs/GAME_RULES.md` and ADR 0009
keep their fixed numbers. When an item here is moved into its proper doc, delete it here.
Quotes are the owner's words (Polish), with the date.

## 1. Art and graphics rules

- **Animations are drawn frames, not code effects.** "nie skryptem! to mają być dodatkowe klatki
  animacji" (12-14). Code may move, fade or cycle drawn pixels, never draw the effect itself.
- **Owner pictures go in whole:** no crop, trim or rescale; a side margin is needed for panning
  ("NIE PRZYCINAJ ASSETÓW, nie kadruj … musimy mieć zapas po bokach", 12-14). Only invisible compression.
- **Missing picture areas** (sides, uncrop) are redrawn by Vercel from the whole picture, never patched by
  copy and paste (12-15).
- **Every image-model request includes the owner's reference image(s)**, not only a prompt
  ("koniecznie musisz mu wysyłać referencje! sam opis nie wystarczy", 12-14).
- **Models:** transparent art uses `openai/gpt-image-2.6-sunburst`; `gpt-image-2` and Muse return no alpha.
  The owner liked Muse's price (12-13) but rejected its redraw ("cofaj", 12-14). `tools/imagegen.sh` still
  defaults to `gpt-image-2`.
- **Propose before spending money** on image generation; batch sheets (up to 48 items a sheet), show the
  first sheet of each group, short prompts (12-12).
- **Night pictures:** a world that needs its own night gets Vercel redraws of each day layer, with the same
  shapes registered to the day ("warstwy powinny się pokrywać swoimi kształtami", 12-15). No night made by
  darkening the day ("noc to przyciemniony dzień, tak nie można!", 12-12). The day/night change stays soft.
  `docs/solutions/night-from-day.md` still recommends local grading: outdated.
- **Pixel look, not identical pixel sizes** ("chodzi tylko o EFEKT pikselowatości", 12-14). Finer detail
  (crystals) may use a smaller grain. This relaxes ADR 0008 rule 1.
- **No heavy dark outlines** around shapes in world art; follow the reference's soft edges (12-14).
- **No stretching, flat fills or mirrored fills**; natural transitions; no magenta fringes (12-11/12).
- **Worlds must make sense:** no sky underground, no cabin in a cave (12-12). Minerals have light glints in
  every world (12-12). Figures stand on the ground, never float; the boy stands on the rail track in the
  mine; feet are derived from the ground's top grass row (12-12, 12-17).
- **Small tool icons** in the mine are downscaled smoothly, "like Photoshop" (12-12).
- **Icons made with Vercel are allowed but must match the set**: grid, palette, outline ("PASOWAŁY", 12-17).
- **References give style and layout, not content** ("nie przenoś contentu całego na pałę, chociaż układy
  tak", 12-12), yet everything shown on the owner's reference boards must exist in the game ("wszystko co
  mamy w referencji ma się znaleźć u nas. kropka", 12-12).
- **The centred view of each world copies its reference** ("możliwie identyczny", 12-15); compare render and
  reference side by side, at 1:1 and 3×, before sending. Describe only what the image actually shows.
- **PNG packing:** keep transparency; lossy `tc quant --quality 70-88`; zopfli on every PNG; the result must
  be no larger than tinypng.com's ("zopfli ma być w każdym png", 12-15). The build must not silently skip
  zopfli (`tools/optimize_png_lossless.py` currently does when it is missing).
- **Builds redo only what changed** (art by input hash in `tmp/art_stamps`, PNGs by `tmp/png_cache`);
  never wipe `art/new` without need (12-15).

## 2. Watchface and worlds

- **The per-world specs live in code comments:** `app/lua/app/content/layout_classic.lua` and the headers of
  `art/build_*.sh` (plains, cave, snow, jungle, desert, ocean, cherry, Never, Starfall Isles). The checklist
  `docs/operator/v0.7.0-watchface.md` stops at the ocean: cherry, Never and Starfall Isles need sections.
- **Clock and date sit in a calm, dark gap** of each scene; nothing animated crosses them (12-14, 12-15).
- **No small contrasting fragments cut by the pill's edge**; lone bright tips at the rounded corners look
  like dead pixels (12-15).
- **Night life per world** (12-12): no fireflies in caves, Never or Starfall Isles, scary shadows instead;
  many more in the Lush Caves. Bees do not fly at night (12-17, code `watchface.lua`).
- **Figures at night** darken with the scene, softened to a 20 % shade (12-14, code).
- **Armour is not worn asleep:** at night it hangs on a stand (12-16). Every companion animal has a sleeping
  pose (code only).
- **Weather is dropped:** "ten watchface ma działać bez telefonu" (12-16).
- **Steps:** Jersey 20 digits, white, no shadow, as tall as the feet icon, 7 px gap; digits without a
  thousands space ("6482, nie 6 482"), right-aligned (12-11, 12-13/14).
- **Date font:** Cantarell Medium is the one approved exception to "two text fonts" (12-13).
- **Boy, heart and dog** are centred on the screen as a group (12-14).
- **World loader:** the logo's watch with turning hands on the full backdrop (12-17).
- **Only the current world is built**; the old one is removed first (the band restarted on world switches,
  12-17). Animated images stay at most ~450 KB decoded (Never and forest stuttered; `tests/redraw_cost.lua`).
- **Size per world:** ~220 KB is "trochę dużo"; each new world reports its KB and aims well below (12-14/15).
- **Starfall Isles:** islands drift in several directions (12-12). No dragon, not even a distant silhouette
  (owner 2026-12-18).
- **No emerald counter on the watchface** (owner 2026-12-18).

## 3. Game and screens

- **Mine:** shows GŁĘBOKOŚĆ n (POZIOM is only the hero's XP level, 12-12); no status bar for food, energy or
  emeralds (12-12). ADR 0005 still says "POZIOM n".
- **Hero screen:** the counters row was removed ("nie wiem co to jest i po co", 12-12); armour sprites match
  their icons and fit, the helmet hides the hair like a mask ("jakby się w nich urodził", 12-12).
- **Buttons:** action buttons (ZRÓB, NAPRAW) are a different kind from WRÓĆ (green vs grey); arrows without a
  black outline, with a nearly black drop shadow (12-12). The break screen's button is centred on the screen.
- **Main menu:** plain, without depth notes (12-12). Pagers wrap around; arrows are never dimmed (12-17).
- **Notification light** of the band sits at the top centre (y ≈ 7–17): no key UI there; a larger gap between
  the header icon and the title (12-12).
- **Break screen:** "BOHATER TEŻ ODPOCZYWA!" kept; texts in the normal font (done 12-17); the padlock is shown
  on the ordinary break too once a PIN is set; "RODZIC WSTRZYMAŁ GRĘ" in three big lines; the return clock
  only when the end is known (12-17).
- **Parent panel:** POSTĘPY period chooser (today, 7 days, month, year, from the start); KONTO has MIASTO,
  PIN, ZACZNIJ OD NOWA, no IMIĘ row; counters up to 7 digits on the name line; "ZBROJA I NARZĘDZIA" (12-17).
- **Cities:** 222 places on 6 continents: each capital, one city per time zone in multi-zone countries,
  Kosovo and Taiwan included, Poland = Warsaw only in every language (12-17). The clock uses the band's own
  time zone; the city gives only the position for sunrise and sunset; done 12-18: the sun's hours use the
  band's zone (summer time included, no per-city rules); no city picked: the first in the list with the band's
  standard zone (UTC+1: Warsaw); the temporary "TZ …" line on KONTO was
  removed on 12-18 (its band result is in docs/research/band10-platform.md).
- **Item names:** in Polish "zbroja" (chestplate) and "spodnie" (leggings), so every name fits a workshop row
  in the normal font (12-17).
- **Testing builds:** all worlds and tiles open, the break switched off (`Gate.OFF`); tests switch it on.

## 4. Process

- **Build report:** Polish; "w moim renderze" vs "na opasce jeszcze nie testowałem"; give the `.face` path
  with its size and share of 3.5 MB, renders, the simulator zip and the simulator link; say "zaktualizowałem",
  never "opublikowałem" (12-13, 12-17).
- **Change only what was asked**; keep font, colour and style unless told otherwise (12-13).
- **Code short, simple and readable;** delete unused machinery instead of hiding it behind flags (12-13).
- **Zero junk in the repository** ("każdy śmieć … w github, to zło", 12-13).
- **Minimal owner interaction:** the owner only tests, builds should be as final as possible (12-11).
- **Record every on-band result in the docs the same day** (12-17).

## 5. Docs that contradict the owner (to fix)

| Doc | Outdated text | Owner's current rule |
|---|---|---|
| `AGENTS.md`, `README.md`, `docs/solutions/band10-graphics-handoff.md` | "placeholder-only baseline", Geist Pixel, 60 % shade, no worlds | eleven world watchfaces done (ADR 0009); two text fonts + Cantarell date; 20 % figure shade |
| `docs/design/main-menu-brief.md` | LAS/WOODS, dimmed pager arrows | pagers wrap |
| `docs/design/parent-panel-brief.md` | IMIĘ row, a week only | §3 above |
| `docs/design/break-screen-brief.md` | "ODPOCZNIJ…" | §3 above |
| `docs/solutions/night-from-day.md` | local night grading | Vercel night layers (§1) |
| `docs/research/band10-platform.md` | AstroBox as a route | owner rejected AstroBox |
| ADR 0005 | "POZIOM n" in the mine, hero counters row | §3 above |
| ADR 0007 | progress up to v0.6.21, code 118 KB | code ceiling 150 KB stripped; slim the code before new sections |

## 6. Answered on 2026-12-18

- **No auto-equip:** crafted tools and armour go to the bag; the child puts them on (done in `M.craft`, ADR 0005).
- **No visible arrows** for panning the watchface (GAME_RULES §2).
- **No dragon** in Starfall Isles; **no emerald counter** on the watchface.
- **Glows of the heavy worlds** (Never, Starfall Isles, ocean and desert at night): the worlds are done; the
  open point is only their drawing cost (`tmp/app_build_classic/redraw_cost.txt`: Never and Starfall Isles
  blend ~1.2–1.6 MPx/s against plains' 0.2). To optimise only if the band stutters or the battery suffers.
- **Locked-item window artwork:** the owner had said he would send its look with new GPT assets (12-17); the
  window works with the current look until then.
