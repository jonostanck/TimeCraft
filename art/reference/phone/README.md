# Phone companion render

`tc_band_render_transparent.png` in the Android drawable resources is a generated product visualization, not a photograph or a device screenshot. The original dark-background result is `band10-menu-render-opaque.png`; `legacy-ui-illustration.png` is the illustration used in the earlier UI preview. The render references `art/source/menu/menu_pl_1.png` and `art/reference/boards/my-world-menu.png`.

Generated with the built-in image generation tool. Prompt: realistic 3D product render of a dark graphite Xiaomi Smart Band 10 with black silicone strap, showing the supplied TimeCraft pixel-art menu as faithfully as possible, front-facing with a subtle angle, studio rim light, dark background, no external copy or extra objects. A subsequent edit requested removal of only the background, preserving the device, pose and screen content, with transparent output.

## Detailed phone icons

The `tc_icon_*_hd.png` Android resources are generated from the matching original TimeCraft menu icons. Built-in image generation prompt: preserve the icon's subject, palette and composition while adding finer pixel details on a regular square grid, with consistent dark outlines, transparent background and no antialiasing, blur or external shadow. Runtime rendering samples each detailed image onto a 64×64 grid (48×48 on lower-density displays), makes transparency binary, and uses nearest-neighbor integer scaling; the original watch assets are unchanged.
