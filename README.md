# TimeCraft

A pixel-art block-world watchface for the **Xiaomi Smart Band 10** (212×520) with a built-in, child-friendly game for ages 4–8. The watchface shows the time, date, steps, battery, the player's home, hero and pet. A **PLAY / GRAJ** button opens the game (mine, craft, trade, pets, build, academy) on the same screen. No death, no pressure, parental time controls. Polish and English UI.

**First user-visible result:** a `.face` file that installs on a real Band 10 and shows the day/night TimeCraft watchface with a working PLAY button.

## Layout
- `docs/TimeCraft_Claude_Handoff/` — original design handoff (GDD, catalog, art references, provisional v1.4 assets).
- `docs/research/` — verified platform research; `docs/LINKS.md` — sources; `docs/adr/` — decisions.
- `app/lua/` — on-device code (Lua 5.4 + luavgl) *(coming)*.
- `tools/`, `sim/` — Rust host tooling: asset pipeline, `.face` packer, validator, desktop simulator *(coming)*.

Status: pre-alpha. Nothing has been tested on hardware yet.
