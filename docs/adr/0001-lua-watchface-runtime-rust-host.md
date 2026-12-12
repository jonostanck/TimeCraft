# 0001 — Game runs as Lua inside the watchface; Rust is host tooling

Date: 2026-12-11 · Status: accepted

The Band 10 stock firmware runs third-party code only as Lua 5.4.0 (luavgl/LVGL) inside a watchface, or as JS quickapps that a watchface cannot reliably launch. No supported native or WASM path exists (see `docs/research/band10-platform.md`). The owner preferred Rust; we use it for the asset pipeline, `.face` packer, validator and desktop simulator (embedding Lua 5.4 via `mlua`). The PLAY button swaps the clock panel for the game panel on the same screen.
