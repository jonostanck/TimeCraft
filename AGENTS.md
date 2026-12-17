# Project instructions — TimeCraft

- This is the official work in progress (formerly the "tabula rasa" variant, moved here on 2026-12-17). v0.6.24 lives on only in git history (commit `430045f`).
- Owner decisions found only in chat or code comments, contradicting docs and open questions: `docs/OWNER_DECISIONS.md` (audit of 2026-12-17). Read it before changing art, worlds or screens; move items into their proper doc when touched.
- Game rules and numbers: `docs/GAME_RULES.md` (owner plan, ADR 0009). It overrides the handoff GDD where they differ; its numbers are fixed — implement them, do not tune balance during tests. Owner screen boards: `art/reference/boards/`.
- Before changing visuals, graphics formats, package previews or device behavior, read `docs/solutions/band10-graphics-handoff.md` for owner decisions and measured device results.
- Preserve the game behavior and the Jersey fonts (no third text font). The owner restored the placeholder-only baseline; add artwork only on request. Player text belongs in the PL and EN locale files; English for code and docs.
- `app/placeholders/assets.lua` records packaged image dimensions. `tools/placeholders.py` generates neutral replacement images at build time; keep sprite strips and their metadata compatible when replacing individual assets.
- Runtime is Lua 5.4 on the watch; Rust is host-only. Domain logic is pure Lua; device access goes through `app/lua/platform.lua`. Never invent device APIs. Platform facts: `docs/research/band10-platform.md`; unconfirmed device behavior remains unverified.
- Use `app/build.sh classic` and `cargo test` for validation. Build artifacts and simulator live in `dist/` and `tmp/`; distinguish simulator results from on-band verification.
- The simulator artifact is `cd19037b-141d-4dae-b67d-e4d4eced7cb1`; the old v0.6.24 site `fbef4f26-…` is history and stays untouched: republish `tmp/app_build_classic/simulator.html` there after every build the owner should see, and always give the owner its link.
