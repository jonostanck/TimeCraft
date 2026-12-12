//! LVGL v9 binary image encoder (indexed I4/I8, optional RLE).
//!
//! Layout follows lvgl `scripts/LVGLImage.py` (release/v9.1):
//! header `<BBHHHHH`: magic 0x19, color format, flags, w, h, stride, reserved.
//! Indexed data = palette (ncolors × BGRA) followed by pixel rows.
//! Compressed (flag 0x08): `<III` method, compressed_len, raw_len, then RLE of (palette+pixels).

use anyhow::{bail, Result};

pub const MAGIC: u8 = 0x19;
pub const FLAG_COMPRESSED: u16 = 0x08;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ColorFormat {
    I4 = 0x09,
    I8 = 0x0A,
}

impl ColorFormat {
    pub fn ncolors(self) -> usize {
        match self {
            ColorFormat::I4 => 16,
            ColorFormat::I8 => 256,
        }
    }
    pub fn stride(self, w: usize) -> usize {
        match self {
            ColorFormat::I4 => w.div_ceil(2),
            ColorFormat::I8 => w,
        }
    }
}

/// An RGBA image in memory.
#[derive(Clone, Debug)]
pub struct Rgba {
    pub w: usize,
    pub h: usize,
    pub px: Vec<[u8; 4]>,
}

impl Rgba {
    /// Nearest-neighbour integer upscale.
    pub fn scale(&self, k: usize) -> Rgba {
        let (w, h) = (self.w * k, self.h * k);
        let mut px = Vec::with_capacity(w * h);
        for y in 0..h {
            for x in 0..w {
                px.push(self.px[(y / k) * self.w + x / k]);
            }
        }
        Rgba { w, h, px }
    }
}

/// Fully transparent pixels collapse to one palette entry.
fn canon(p: [u8; 4]) -> [u8; 4] {
    if p[3] == 0 { [0, 0, 0, 0] } else { p }
}

/// Build a palette in first-seen order.
pub fn palette(img: &Rgba) -> Vec<[u8; 4]> {
    let mut pal: Vec<[u8; 4]> = Vec::new();
    for &p in &img.px {
        let p = canon(p);
        if !pal.contains(&p) {
            pal.push(p);
        }
    }
    pal
}

/// Encode an image; `cf = None` picks I4 when ≤16 colours, else I8.
pub fn encode(img: &Rgba, cf: Option<ColorFormat>, rle: bool) -> Result<Vec<u8>> {
    let pal = palette(img);
    let cf = match cf {
        Some(c) => c,
        None if pal.len() <= 16 => ColorFormat::I4,
        None => ColorFormat::I8,
    };
    if pal.len() > cf.ncolors() {
        bail!("{} colours do not fit {:?}", pal.len(), cf);
    }
    let stride = cf.stride(img.w);
    let mut data = Vec::with_capacity(cf.ncolors() * 4 + stride * img.h);
    for i in 0..cf.ncolors() {
        let [r, g, b, a] = pal.get(i).copied().unwrap_or([0, 0, 0, 0]);
        data.extend_from_slice(&[b, g, r, a]);
    }
    let index = |p: [u8; 4]| pal.iter().position(|&q| q == canon(p)).unwrap() as u8;
    for y in 0..img.h {
        let row = &img.px[y * img.w..(y + 1) * img.w];
        match cf {
            ColorFormat::I8 => data.extend(row.iter().map(|&p| index(p))),
            ColorFormat::I4 => {
                for pair in row.chunks(2) {
                    let hi = index(pair[0]);
                    let lo = pair.get(1).map(|&p| index(p)).unwrap_or(0);
                    data.push((hi << 4) | lo);
                }
            }
        }
    }
    let flags = if rle { FLAG_COMPRESSED } else { 0 };
    let mut out = Vec::new();
    out.push(MAGIC);
    out.push(cf as u8);
    for v in [flags, img.w as u16, img.h as u16, stride as u16, 0] {
        out.extend_from_slice(&v.to_le_bytes());
    }
    if rle {
        // LVGLImage.py pads to the block size; for 1-byte blocks it always adds one byte.
        data.push(0);
        let comp = rle_compress(&data);
        // every compressed picture must unpack to itself (v0.6.24: a broken block went unnoticed)
        anyhow::ensure!(rle_decompress(&comp) == data, "RLE round trip failed");
        out.extend_from_slice(&1u32.to_le_bytes());
        out.extend_from_slice(&(comp.len() as u32).to_le_bytes());
        out.extend_from_slice(&(data.len() as u32).to_le_bytes());
        out.extend_from_slice(&comp);
    } else {
        out.extend_from_slice(&data);
    }
    Ok(out)
}

const THRESHOLD: usize = 16;

fn repeat_count(d: &[u8]) -> usize {
    let Some(&first) = d.first() else { return 0 };
    d.iter().take(127).take_while(|&&b| b == first).count()
}

fn nonrepeat_count(d: &[u8]) -> usize {
    if d.is_empty() {
        return 0;
    }
    let mut pre = d[0];
    let (mut n, mut rep) = (0usize, 0usize);
    let mut i = 0;
    loop {
        let v = d[i];
        if v == pre {
            rep += 1;
            if rep > THRESHOLD {
                break;
            }
        } else {
            pre = v;
            n += 1 + rep;
            rep = 0;
            if n >= 127 {
                n = 127;
                break;
            }
        }
        i += 1;
        if i >= d.len() {
            // (the tail's repeats join the block, which still holds at most 127 bytes: v0.6.24,
            // a tail block over 127 wrapped its length byte and broke the picture on the band)
            n = (n + rep).min(127);
            break;
        }
    }
    n
}

/// LVGL RLE with 1-byte blocks (port of `RLEImage.rle_compress`).
pub fn rle_compress(d: &[u8]) -> Vec<u8> {
    let mut out = Vec::new();
    let mut i = 0;
    while i < d.len() {
        let rep = repeat_count(&d[i..]);
        if rep == 0 {
            break;
        } else if rep < THRESHOLD {
            let n = nonrepeat_count(&d[i..]).min(d.len() - i);
            out.push(n as u8 | 0x80);
            out.extend_from_slice(&d[i..i + n]);
            i += n;
        } else {
            out.push(rep as u8);
            out.push(d[i]);
            i += rep;
        }
    }
    out
}

/// Inverse of [`rle_compress`], used by tests and `inspect`.
pub fn rle_decompress(c: &[u8]) -> Vec<u8> {
    let mut out = Vec::new();
    let mut i = 0;
    while i < c.len() {
        let ctrl = c[i];
        i += 1;
        if ctrl & 0x80 != 0 {
            let n = (ctrl & 0x7f) as usize;
            out.extend_from_slice(&c[i..i + n]);
            i += n;
        } else {
            out.extend(std::iter::repeat(c[i]).take(ctrl as usize));
            i += 1;
        }
    }
    out
}

/// Decode back to RGBA (for previews and round-trip tests).
pub fn decode(bin: &[u8]) -> Result<Rgba> {
    if bin.len() < 12 || bin[0] != MAGIC {
        bail!("not an LVGL v9 image");
    }
    let u16at = |o: usize| u16::from_le_bytes([bin[o], bin[o + 1]]) as usize;
    let cf = match bin[1] {
        0x09 => ColorFormat::I4,
        0x0A => ColorFormat::I8,
        x => bail!("unsupported colour format {x:#x}"),
    };
    let (flags, w, h, stride) = (u16at(2), u16at(4), u16at(6), u16at(8));
    let data = if flags as u16 & FLAG_COMPRESSED != 0 {
        let clen = u32::from_le_bytes(bin[16..20].try_into()?) as usize;
        rle_decompress(&bin[24..24 + clen])
    } else {
        bin[12..].to_vec()
    };
    let pal: Vec<[u8; 4]> = data[..cf.ncolors() * 4]
        .chunks(4)
        .map(|c| [c[2], c[1], c[0], c[3]])
        .collect();
    let pix = &data[cf.ncolors() * 4..];
    let mut px = Vec::with_capacity(w * h);
    for y in 0..h {
        for x in 0..w {
            let i = match cf {
                ColorFormat::I8 => pix[y * stride + x],
                ColorFormat::I4 => {
                    let b = pix[y * stride + x / 2];
                    if x % 2 == 0 { b >> 4 } else { b & 0x0f }
                }
            };
            px.push(pal[i as usize]);
        }
    }
    Ok(Rgba { w, h, px })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sample() -> Rgba {
        let mut px = vec![[0, 0, 0, 0]; 16 * 16];
        for (i, p) in px.iter_mut().enumerate() {
            if (i / 16 + i % 16) % 5 == 0 {
                *p = [200, 30, 30, 255];
            } else if i % 7 == 0 {
                *p = [20, 200, 90, 128];
            }
        }
        Rgba { w: 16, h: 16, px }
    }

    #[test]
    fn round_trip_all_formats() {
        let img = sample();
        for cf in [Some(ColorFormat::I4), Some(ColorFormat::I8), None] {
            for rle in [false, true] {
                let bin = encode(&img, cf, rle).unwrap();
                let back = decode(&bin).unwrap();
                assert_eq!(back.px, img.px, "{cf:?} rle={rle}");
            }
        }
    }

    #[test]
    fn header_matches_lvgl_layout() {
        let bin = encode(&sample(), Some(ColorFormat::I8), false).unwrap();
        assert_eq!(&bin[..12], &[0x19, 0x0A, 0, 0, 16, 0, 16, 0, 16, 0, 0, 0]);
        assert_eq!(bin.len(), 12 + 1024 + 256);
    }

    #[test]
    fn rle_round_trips_a_long_varied_tail() {
        // a non-repeating tail longer than one block (g_left, btn_p, isle_s broke in v0.6.23)
        for len in 100..300u32 {
            for run in [1u32, 5, 12, 15] {
                let mut d: Vec<u8> = (0..20).map(|_| 7).collect();
                d.extend((0..len).map(|i| (i * 37 % 251) as u8));
                d.extend((0..run).map(|_| 9));
                assert_eq!(rle_decompress(&rle_compress(&d)), d, "len {len} run {run}");
            }
        }
    }

    #[test]
    fn rle_shrinks_flat_images() {
        let img = Rgba { w: 64, h: 64, px: vec![[10, 20, 30, 255]; 64 * 64] };
        let raw = encode(&img, Some(ColorFormat::I8), false).unwrap();
        let rle = encode(&img, Some(ColorFormat::I8), true).unwrap();
        assert!(rle.len() * 10 < raw.len(), "{} vs {}", rle.len(), raw.len());
    }

    #[test]
    fn too_many_colours_for_i4_fails() {
        let px = (0..32).map(|i| [i as u8 * 7, 0, 0, 255]).collect();
        assert!(encode(&Rgba { w: 32, h: 1, px }, Some(ColorFormat::I4), false).is_err());
    }
}
