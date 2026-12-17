# TimeCraft — raw-preview size test

These variants retain the exact Lua and PNG resource bytes of `TimeCraft_PNG_Test_0.6.24.face`. Their package IDs and titles are distinct; they use the same test save files as the earlier PNG face. Only the package preview is resized and remains raw 32-bit BGRA. They were experimental; the owner's subsequent preview result is recorded below.

| Variant | File | Preview | Package ID |
| --- | --- | --- | --- |
| D | `dist/TimeCraft_Preview_D.face` | 106×260 | 726310996 |
| E | `dist/TimeCraft_Preview_E.face` | 53×130 | 726310997 |

Rebuild after `dist/TimeCraft_PNG_Test_0.6.24.face` exists: `python3 -I experiments/preview_size/build.py`. That script extracts its raw preview and updates ID/title while leaving the game/resource block intact.

First try D in the same installer and note whether the preview is visible and whether the file is accepted. If it is visible, try E to see how small it can be while still being useful. If D is not visible, E tests an additional size but is not expected to prove that all smaller resolutions fail. Installation and running the face with these dimensions are separate checks; the watch may have stricter requirements than the phone app.

## Local verification

A structural check compared every byte of the game/resources, metadata and offsets up to the preview against the known PNG face, except for the deliberately changed title and ID. Both raw preview headers and lengths were checked. `tc inspect` now accepts structurally valid raw previews at smaller dimensions; this does not prove device compatibility.

## Owner's result

The owner reported that both D and E previews work and are stretched in the installer. The owner judged D (106×260) acceptable and E (53×130) already too visually degraded. This confirms preview display on the owner's installation path; the report did not separately detail full gameplay or long-term stability for these variants.
