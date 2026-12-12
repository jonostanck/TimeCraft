# 0006 — Every resource has a source fitted to an activity

Status: accepted as the plan (owner request 2026-12-12).

The catalog marks almost everything `source: mine`. The owner wants each kind of resource tied to
a fitting activity (fish by fishing, vegetables/fruit/wheat by walking and farming, ...), every
one obtainable, rare things harder, in the spirit of the block-building game.

Decision: the rules and the activity table in `docs/design/resource-sources.md`; the checker
`tools/check_sources.py` applies them to the catalog (all 635 items have a source today) and writes
`docs/design/resource-sources-table.md`. New modules must provide what their row promises; the
checker gains module flags and recipe/quest reachability when those modules arrive. The catalog's
`source` field stays as the handoff wrote it; these rules override it where they differ.
