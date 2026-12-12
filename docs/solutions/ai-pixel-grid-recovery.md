# Native pixels from AI pixel-art sheets (v0.7 art pilot)

**Problem.** Asked for "16x16 sprites", the image model draws big pixels of 9–17 px that are neither a
whole number nor square (e.g. 14.6 px wide, 15.2 px tall), and the sprite is often 12–14 modules, not
16. Box-downscaling to a fixed size blurs edges; nearest-neighbour at a guessed scale tears them.

**Fix.** `tools/degrid.py`: find the module size and phase from where the colour changes (edges lie on
module borders), per axis, and sample each module at its centre. Force one module size per sheet
(median of the sprites) so sprites drawn the same size come out the same size; sheets with mixed
icon sizes (UI icons) are measured per icon. Then zoom by an integer on the band (x2 menu icons,
x3 items in 44 px slots, x5 the hero).

**Pitfall.** The best-fitting module has harmonics (m/2, m/3 fit as well): take the largest m whose
fit is close to the best, and check the result's size against the sprite's on-screen size.
