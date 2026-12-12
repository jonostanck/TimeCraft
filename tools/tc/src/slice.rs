//! Turn an AI-generated sprite sheet into clean native-resolution sprites.
//!
//! Sheet contract (see art/prompts/): solid #FF00FF background, `cols × rows` equal cells,
//! one object per cell drawn on a square texel grid (each texel = a block of screen pixels).
//! Steps per cell: key out the background, find the object's bounding box, search the texel
//! size and grid phase that make blocks most uniform, sample each block's dominant colour,
//! drop isolated stray texels, centre the result on a `target × target` canvas, and reduce
//! near-duplicate colours.

use crate::lvimg::Rgba;
use anyhow::{bail, Result};

#[derive(Clone, Debug)]
pub struct Options {
    pub cols: usize,
    pub rows: usize,
    pub target_w: usize,
    pub target_h: usize,
    /// Maximum colours per sprite after merging (transparent not counted).
    pub max_colors: usize,
    /// Characters/animation frames: bottom-anchored, cell-relative x. Icons: centred.
    pub anchor_bottom: bool,
    /// Expected texel size in sheet pixels (from the prompt contract); limits the search to
    /// 0.75..1.35 of it so periodic textures (bricks, planks) are not mistaken for texels.
    pub texel: Option<f32>,
    /// Use `texel` as the exact grid size (resample to it) instead of searching around it.
    pub texel_exact: bool,
    /// Output exactly the object's size instead of a fixed canvas.
    pub trim: bool,
}

#[derive(Debug)]
pub struct Sprite {
    pub img: Rgba,
    pub texel: f32,
    /// Object size in texels before padding.
    pub size: (usize, usize),
    pub warnings: Vec<String>,
}

fn is_background(p: [u8; 4]) -> bool {
    let [r, g, b, a] = p.map(|v| v as i32);
    if a < 128 {
        return true;
    }
    // magenta and pinkish anti-aliased fringe: strong red+blue, weak green
    r > 150 && b > 150 && g < 110 && (r - g) > 90 && (b - g) > 90
}

fn dist2(a: [u8; 4], b: [u8; 4]) -> i32 {
    (0..3).map(|i| (a[i] as i32 - b[i] as i32).pow(2)).sum()
}

/// Dominant colour of a block: the most common colour after coarse bucketing, averaged.
fn dominant(px: &[[u8; 4]]) -> Option<[u8; 4]> {
    let solid: Vec<[u8; 4]> = px.iter().copied().filter(|&p| !is_background(p)).collect();
    if solid.len() * 2 < px.len() {
        return None;
    }
    let key = |p: [u8; 4]| (p[0] >> 4, p[1] >> 4, p[2] >> 4);
    let mut counts: std::collections::HashMap<(u8, u8, u8), usize> = std::collections::HashMap::new();
    for &p in &solid {
        *counts.entry(key(p)).or_insert(0) += 1;
    }
    let (&k, _) = counts.iter().max_by_key(|(k, n)| (**n, std::cmp::Reverse(**k)))?;
    let members: Vec<_> = solid.iter().filter(|&&q| key(q) == k).collect();
    let avg = |i: usize| (members.iter().map(|p| p[i] as u32).sum::<u32>() / members.len() as u32) as u8;
    Some([avg(0), avg(1), avg(2), 255])
}

struct Cell<'a> {
    img: &'a Rgba,
    x0: usize,
    y0: usize,
    w: usize,
    h: usize,
    /// Blob mode: per-sheet-pixel blob labels and the label this cell keeps.
    mask: Option<(&'a [u32], u32)>,
}

impl Cell<'_> {
    fn at(&self, x: usize, y: usize) -> [u8; 4] {
        let i = (self.y0 + y) * self.img.w + self.x0 + x;
        match self.mask {
            Some((labels, keep)) if labels[i] != keep => [255, 0, 255, 255],
            _ => self.img.px[i],
        }
    }
    fn bbox(&self) -> Option<(usize, usize, usize, usize)> {
        let (mut x0, mut y0, mut x1, mut y1) = (usize::MAX, usize::MAX, 0, 0);
        for y in 0..self.h {
            for x in 0..self.w {
                if !is_background(self.at(x, y)) {
                    x0 = x0.min(x);
                    y0 = y0.min(y);
                    x1 = x1.max(x);
                    y1 = y1.max(y);
                }
            }
        }
        (x0 != usize::MAX).then_some((x0, y0, x1 + 1, y1 + 1))
    }
    /// Weighted positions of colour edges along x (between x-1 and x) and along y.
    fn edges(&self, bb: (usize, usize, usize, usize)) -> (Vec<(f32, f32)>, Vec<(f32, f32)>) {
        let (bx0, by0, bx1, by1) = bb;
        let x0 = bx0.saturating_sub(1);
        let y0 = by0.saturating_sub(1);
        let (x1, y1) = ((bx1 + 1).min(self.w), (by1 + 1).min(self.h));
        let diff = |a: [u8; 4], b: [u8; 4]| -> f32 {
            match (is_background(a), is_background(b)) {
                (true, true) => 0.0,
                (false, false) => (dist2(a, b) as f32).sqrt(),
                _ => 120.0,
            }
        };
        let (mut ex, mut ey) = (Vec::new(), Vec::new());
        for y in y0..y1 {
            for x in x0 + 1..x1 {
                let d = diff(self.at(x - 1, y), self.at(x, y));
                if d > 40.0 {
                    ex.push((x as f32, d));
                }
            }
        }
        for y in y0 + 1..y1 {
            for x in x0..x1 {
                let d = diff(self.at(x, y - 1), self.at(x, y));
                if d > 40.0 {
                    ey.push((y as f32, d));
                }
            }
        }
        (ex, ey)
    }
}

/// Circular concentration (0..1) and mean phase (pixels) of edge positions modulo `s`.
fn periodicity(edges: &[(f32, f32)], s: f32) -> (f32, f32) {
    let (mut c, mut sn, mut w) = (0f64, 0f64, 0f64);
    for &(pos, wt) in edges {
        let a = (pos / s).fract() as f64 * std::f64::consts::TAU;
        c += wt as f64 * a.cos();
        sn += wt as f64 * a.sin();
        w += wt as f64;
    }
    if w == 0.0 {
        return (0.0, 0.0);
    }
    let r = ((c * c + sn * sn).sqrt() / w) as f32;
    let mut phase = sn.atan2(c) / std::f64::consts::TAU;
    if phase < 0.0 {
        phase += 1.0;
    }
    (r, phase as f32 * s)
}

pub fn slice(sheet: &Rgba, opt: &Options) -> Result<Vec<Option<Sprite>>> {
    if opt.cols == 0 || opt.rows == 0 {
        bail!("grid must be at least 1x1");
    }
    // cell edges at floor(i * size / n): works for sizes not divisible by the grid
    let edge = |i: usize, size: usize, n: usize| i * size / n;
    let cells: Vec<Cell> = (0..opt.rows)
        .flat_map(|r| (0..opt.cols).map(move |c| (r, c)))
        .map(|(r, c)| {
            let (x0, y0) = (edge(c, sheet.w, opt.cols), edge(r, sheet.h, opt.rows));
            Cell { img: sheet, x0, y0, w: edge(c + 1, sheet.w, opt.cols) - x0, h: edge(r + 1, sheet.h, opt.rows) - y0, mask: None }
        })
        .collect();
    // pass 1: independent estimates; pass 2: every cell uses the sheet's median texel size
    run(&cells, opt)
}

/// Blob mode: find separate objects (connected non-background areas, parts closer than `gap`
/// pixels merged), order them in reading order and slice each one in isolation.
pub fn slice_blobs(sheet: &Rgba, opt: &Options, gap: usize, min_area: usize) -> Result<Vec<Option<Sprite>>> {
    let (w, h) = (sheet.w, sheet.h);
    let solid: Vec<bool> = sheet.px.iter().map(|&p| !is_background(p)).collect();
    // dilate by gap/2 (separable box max) so parts closer than `gap` join one component
    let r = (gap / 2).max(1);
    let mut tmp = vec![false; w * h];
    for y in 0..h {
        let mut last: isize = -(r as isize) - 1; // last solid x seen
        let mut next = vec![usize::MAX; w];
        let mut nx = usize::MAX;
        for x in (0..w).rev() {
            if solid[y * w + x] {
                nx = x;
            }
            next[x] = nx;
        }
        for x in 0..w {
            if solid[y * w + x] {
                last = x as isize;
            }
            tmp[y * w + x] = (x as isize - last) <= r as isize || next[x].saturating_sub(x) <= r;
        }
    }
    let mut dil = vec![false; w * h];
    for x in 0..w {
        let mut last: isize = -(r as isize) - 1;
        let mut next = vec![usize::MAX; h];
        let mut ny = usize::MAX;
        for y in (0..h).rev() {
            if tmp[y * w + x] {
                ny = y;
            }
            next[y] = ny;
        }
        for y in 0..h {
            if tmp[y * w + x] {
                last = y as isize;
            }
            dil[y * w + x] = (y as isize - last) <= r as isize || next[y].saturating_sub(y) <= r;
        }
    }
    let mut parent: Vec<u32> = (0..(w * h) as u32).collect();
    fn find(p: &mut [u32], mut x: u32) -> u32 {
        while p[x as usize] != x {
            p[x as usize] = p[p[x as usize] as usize];
            x = p[x as usize];
        }
        x
    }
    for y in 0..h {
        for x in 0..w {
            let i = y * w + x;
            if !dil[i] {
                continue;
            }
            if x > 0 && dil[i - 1] {
                let (a, b) = (find(&mut parent, i as u32), find(&mut parent, (i - 1) as u32));
                parent[a as usize] = b;
            }
            if y > 0 && dil[i - w] {
                let (a, b) = (find(&mut parent, i as u32), find(&mut parent, (i - w) as u32));
                parent[a as usize] = b;
            }
        }
    }
    // groups = dilated components that contain enough real (undilated) pixels
    let mut boxes: std::collections::BTreeMap<u32, (usize, usize, usize, usize, usize)> = Default::default();
    for y in 0..h {
        for x in 0..w {
            let i = y * w + x;
            if solid[i] {
                let r = find(&mut parent, i as u32);
                let b = boxes.entry(r).or_insert((x, y, x, y, 0));
                b.0 = b.0.min(x);
                b.1 = b.1.min(y);
                b.2 = b.2.max(x);
                b.3 = b.3.max(y);
                b.4 += 1;
            }
        }
    }
    let groups: Vec<(Vec<u32>, (usize, usize, usize, usize))> =
        boxes.iter().filter(|(_, b)| b.4 >= min_area).map(|(&r, b)| (vec![r], (b.0, b.1, b.2, b.3))).collect();
    // labels: group index + 1 for every pixel of the group's components, 0 elsewhere
    let mut root_group = std::collections::HashMap::new();
    for (gi, g) in groups.iter().enumerate() {
        for &r in &g.0 {
            root_group.insert(r, gi as u32 + 1);
        }
    }
    let mut labels = vec![0u32; w * h];
    for i in 0..w * h {
        if solid[i] {
            let r = find(&mut parent, i as u32);
            labels[i] = *root_group.get(&r).unwrap_or(&0);
        }
    }
    // reading order: rows by vertical overlap, then left to right
    let mut order: Vec<usize> = (0..groups.len()).collect();
    order.sort_by_key(|&i| groups[i].1 .1);
    let mut rows: Vec<Vec<usize>> = Vec::new();
    for i in order {
        let b = groups[i].1;
        let cy = (b.1 + b.3) / 2;
        match rows.iter_mut().find(|r| r.iter().any(|&k| groups[k].1 .1 <= cy && cy <= groups[k].1 .3)) {
            Some(r) => r.push(i),
            None => rows.push(vec![i]),
        }
    }
    let labels = labels; // freeze
    let mut cells = Vec::new();
    for mut r in rows {
        r.sort_by_key(|&i| groups[i].1 .0);
        for i in r {
            let b = groups[i].1;
            let pad = gap;
            let (x0, y0) = (b.0.saturating_sub(pad), b.1.saturating_sub(pad));
            let (x1, y1) = ((b.2 + 1 + pad).min(w), (b.3 + 1 + pad).min(h));
            cells.push((x0, y0, x1 - x0, y1 - y0, i as u32 + 1));
        }
    }
    let cells: Vec<Cell> =
        cells.into_iter().map(|(x0, y0, cw, ch, l)| Cell { img: sheet, x0, y0, w: cw, h: ch, mask: Some((&labels, l)) }).collect();
    run(&cells, opt)
}

fn run(cells: &[Cell], opt: &Options) -> Result<Vec<Option<Sprite>>> {
    let mut sizes: Vec<f32> = cells.iter().filter_map(|c| slice_cell(c, opt, None).ok().flatten()).map(|s| s.texel).collect();
    sizes.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let hint = sizes.get(sizes.len() / 2).copied();
    let mut out = Vec::new();
    for c in cells {
        out.push(slice_cell(c, opt, hint)?);
    }
    Ok(out)
}

fn slice_cell(cell: &Cell, opt: &Options, texel_hint: Option<f32>) -> Result<Option<Sprite>> {
    let Some(bb) = cell.bbox() else { return Ok(None) };
    let (bx0, by0, bx1, by1) = bb;
    let mut warnings = Vec::new();
    let span = (bx1 - bx0).max(by1 - by0) as f32;
    let (lo, hi) = match (opt.texel_exact, opt.texel, texel_hint) {
        (true, Some(t), _) => (t, t),
        (_, _, Some(t)) => (t - 0.2, t + 0.2),
        _ => match opt.texel {
            Some(t) => (t * 0.75, t * 1.35),
            None => ((span / (opt.target_w.max(opt.target_h) as f32 + 2.0)).max(3.0), span / 4.0),
        },
    };
    // Edges of upscaled pixel art fall on grid lines, so their positions modulo the texel size
    // cluster. Divisors of the true size (s/2, s/3) cluster equally well and multiples do not,
    // hence: the LARGEST size whose concentration is close to the best one.
    let (ex, ey) = cell.edges(bb);
    let mut per_size: Vec<(f32, f32, f32, f32)> = Vec::new();
    let mut s = lo.max(3.0);
    while s <= hi {
        let (rx, px) = periodicity(&ex, s);
        let (ry, py) = periodicity(&ey, s);
        per_size.push(((rx + ry) / 2.0, s, px, py));
        s += 0.05;
    }
    let best_r = per_size.iter().map(|b| b.0).fold(0f32, f32::max);
    let (_, s, phx, phy) = *per_size.iter().rev().find(|b| b.0 >= best_r * 0.92).unwrap();
    // grid origin: the grid line at or just before the bounding box
    let ox = phx + ((bx0 as f32 - phx) / s).round() * s;
    let oy = phy + ((by0 as f32 - phy) / s).round() * s;
    let nx = ((bx1 as f32 - ox) / s).round() as usize;
    let ny = ((by1 as f32 - oy) / s).round() as usize;
    let mut tex = vec![[0u8; 4]; nx * ny];
    for ty in 0..ny {
        for tx in 0..nx {
            // sample the inner 60% of each block to avoid seams
            let cx0 = (ox + (tx as f32 + 0.2) * s).round() as isize;
            let cy0 = (oy + (ty as f32 + 0.2) * s).round() as isize;
            let cx1 = (ox + (tx as f32 + 0.8) * s).round() as isize;
            let cy1 = (oy + (ty as f32 + 0.8) * s).round() as isize;
            let mut px = Vec::new();
            for y in cy0.max(0)..cy1.min(cell.h as isize) {
                for x in cx0.max(0)..cx1.min(cell.w as isize) {
                    px.push(cell.at(x as usize, y as usize));
                }
            }
            if let Some(c) = dominant(&px) {
                tex[ty * nx + tx] = c;
            }
        }
    }
    // remove isolated single texels (specks from JPEG-like noise or fringe)
    let solid = |t: &Vec<[u8; 4]>, x: isize, y: isize| {
        x >= 0 && y >= 0 && (x as usize) < nx && (y as usize) < ny && t[y as usize * nx + x as usize][3] > 0
    };
    let snapshot = tex.clone();
    for y in 0..ny as isize {
        for x in 0..nx as isize {
            if solid(&snapshot, x, y) {
                let neighbours = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, 1), (-1, 1), (1, -1)]
                    .iter()
                    .filter(|(dx, dy)| solid(&snapshot, x + dx, y + dy))
                    .count();
                if neighbours == 0 {
                    tex[y as usize * nx + x as usize] = [0; 4];
                }
            }
        }
    }
    // magenta fringe: outline texels mixed with the key colour (purple-ish, touching transparency)
    for _ in 0..2 {
        let snap = tex.clone();
        for y in 0..ny as isize {
            for x in 0..nx as isize {
                let i = y as usize * nx + x as usize;
                let [r, g, b, a] = snap[i].map(|v| v as i32);
                let fringe_colour = a > 0 && r > g + 25 && b > g + 25 && (r - b).abs() < 80;
                let edge = [(-1, 0), (1, 0), (0, -1), (0, 1)].iter().any(|(dx, dy)| !solid(&snap, x + dx, y + dy));
                if fringe_colour && edge {
                    tex[i] = [0; 4];
                }
            }
        }
    }
    reduce_colors(&mut tex, opt.max_colors);
    // trim empty borders, then centre on the target canvas (bottom-aligned if taller)
    let (mut tx0, mut ty0, mut tx1, mut ty1) = (nx, ny, 0, 0);
    for y in 0..ny {
        for x in 0..nx {
            if tex[y * nx + x][3] > 0 {
                tx0 = tx0.min(x);
                ty0 = ty0.min(y);
                tx1 = tx1.max(x + 1);
                ty1 = ty1.max(y + 1);
            }
        }
    }
    if tx1 == 0 {
        return Ok(None);
    }
    let (ow, oh) = (tx1 - tx0, ty1 - ty0);
    let (tw, th) = if opt.trim { (ow, oh) } else { (opt.target_w, opt.target_h) };
    if !opt.trim && (ow > opt.target_w || oh > opt.target_h) {
        warnings.push(format!("object is {ow}x{oh} texels, larger than {}x{}; cropped", opt.target_w, opt.target_h));
    }
    let mut img = Rgba { w: tw, h: th, px: vec![[0; 4]; tw * th] };
    // Animation-safe placement: feet on the canvas bottom, horizontal position kept relative to
    // the cell centre (so sway between frames survives); icons are simply centred.
    let (dx, dy) = if opt.anchor_bottom {
        let obj_left_px = ox + tx0 as f32 * s; // in cell pixels
        let rel = ((obj_left_px - cell.w as f32 / 2.0) / s).round() as isize;
        (tw as isize / 2 + rel, th as isize - oh as isize)
    } else {
        ((tw as isize - ow as isize) / 2, (th as isize - oh as isize + 1) / 2)
    };
    for y in 0..oh {
        for x in 0..ow {
            let (px, py) = (x as isize + dx, y as isize + dy);
            if px >= 0 && py >= 0 && (px as usize) < tw && (py as usize) < th {
                img.px[py as usize * tw + px as usize] = tex[(ty0 + y) * nx + tx0 + x];
            }
        }
    }
    Ok(Some(Sprite { img, texel: s, size: (ow, oh), warnings }))
}

/// Merge the closest colour pairs until at most `max` colours remain (keeping the more used
/// colour of each pair); colours closer than ~12 per channel are merged regardless.
pub fn reduce_colors(px: &mut [[u8; 4]], max: usize) {
    // pre-merge near-identical colours (5 bits per channel) so the pairwise search stays small
    let mut buckets: std::collections::HashMap<(u8, u8, u8), ([u32; 3], u32)> = std::collections::HashMap::new();
    for p in px.iter().filter(|p| p[3] > 0) {
        let e = buckets.entry((p[0] >> 3, p[1] >> 3, p[2] >> 3)).or_insert(([0; 3], 0));
        for i in 0..3 {
            e.0[i] += p[i] as u32;
        }
        e.1 += 1;
    }
    for p in px.iter_mut().filter(|p| p[3] > 0) {
        let (sum, n) = buckets[&(p[0] >> 3, p[1] >> 3, p[2] >> 3)];
        *p = [(sum[0] / n) as u8, (sum[1] / n) as u8, (sum[2] / n) as u8, 255];
    }
    let mut counts: std::collections::HashMap<[u8; 4], usize> = std::collections::HashMap::new();
    for &p in px.iter().filter(|p| p[3] > 0) {
        *counts.entry(p).or_insert(0) += 1;
    }
    let mut pal: Vec<([u8; 4], usize)> = counts.into_iter().collect();
    pal.sort();
    // remap[i] = final colour of original palette entry i
    let originals: Vec<[u8; 4]> = pal.iter().map(|p| p.0).collect();
    let mut owner: Vec<usize> = (0..pal.len()).collect(); // original -> current entry index
    let mut alive: Vec<bool> = vec![true; pal.len()];
    loop {
        let live: Vec<usize> = (0..pal.len()).filter(|&i| alive[i]).collect();
        let mut best: Option<(usize, usize, i32)> = None;
        for (ai, &i) in live.iter().enumerate() {
            for &j in &live[ai + 1..] {
                let d = dist2(pal[i].0, pal[j].0);
                if best.map_or(true, |b| d < b.2) {
                    best = Some((i, j, d));
                }
            }
        }
        let Some((i, j, d)) = best else { break };
        if live.len() <= max && d > 12 * 12 * 3 {
            break;
        }
        let (keep, gone) = if pal[i].1 >= pal[j].1 { (i, j) } else { (j, i) };
        pal[keep].1 += pal[gone].1;
        alive[gone] = false;
        for o in owner.iter_mut() {
            if *o == gone {
                *o = keep;
            }
        }
    }
    let map: std::collections::HashMap<[u8; 4], [u8; 4]> =
        originals.iter().enumerate().map(|(k, &c)| (c, pal[owner[k]].0)).collect();
    for p in px.iter_mut() {
        if p[3] > 0 {
            *p = map[p];
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Render a known 8x8 sprite at texel size 11 with an odd offset; slicing must recover it.
    #[test]
    fn recovers_sprite_from_scaled_sheet() {
        let red = [200, 40, 40, 255];
        let dark = [90, 20, 20, 255];
        let mut src = vec![[0u8; 4]; 64];
        for y in 1..7 {
            for x in 2..6 {
                src[y * 8 + x] = if y == 6 || x == 2 { dark } else { red };
            }
        }
        let (cw, s, ox, oy) = (200usize, 11usize, 37usize, 53usize);
        let mut sheet = Rgba { w: cw, h: cw, px: vec![[255, 0, 255, 255]; cw * cw] };
        for y in 0..8 * s {
            for x in 0..8 * s {
                let p = src[(y / s) * 8 + x / s];
                if p[3] > 0 {
                    sheet.px[(oy + y) * cw + ox + x] = p;
                }
            }
        }
        let opt = Options { cols: 1, rows: 1, target_w: 8, target_h: 8, max_colors: 8, anchor_bottom: false, texel: None, texel_exact: false, trim: false };
        let sp = slice(&sheet, &opt).unwrap().remove(0).unwrap();
        assert!((sp.texel - 11.0).abs() < 0.6, "texel {}", sp.texel);
        assert_eq!(sp.size, (4, 6));
        let solid = sp.img.px.iter().filter(|p| p[3] > 0).count();
        assert_eq!(solid, 24);
        assert!(sp.img.px.contains(&dark) && sp.img.px.contains(&red));
    }
}
