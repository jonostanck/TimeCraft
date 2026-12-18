//! `tc` — TimeCraft host tool.
//!
//! tc img <in.png> <out.bin> [--i4|--i8] [--rle] [--scale N]
//! tc pack <app_dir> <preview.png> <out.face> --id <digits> --title <text> [--compressed-preview]
//! tc slice <sheet.png> <out_dir> --grid CxR --size WxH --names a,b,c [--colors N] [--anchor-bottom] [--texel PX [--texel-exact]] [--trim] (or --blobs GAP [--cols N] instead of --grid)
//! tc font <glyphs.txt> <out_dir> --name N --ink RRGGBB [--shadow RRGGBB]
//! tc stretch <in.png> <out.png> --width W --left L --right R   (3-slice: middle column repeated)
//! tc patch <file.png> <patch.txt>   (lines "x,y #RRGGBB" or "x,y clear"; edits in place)
//! tc render <scene.txt> <png_dir> <out.png>   (composite a scene dump from the Lua mock; desktop preview)
//! tc inspect <file.face|file.bin> [--extract <dir>]
//! tc quant <in.png> <out.png> [--quality MIN-MAX]   (lossy palette PNG with alpha, libimagequant)

mod face;
mod font;
mod lvimg;
mod slice;

use anyhow::{bail, Context, Result};
use lvimg::{ColorFormat, Rgba};
use std::fs;
use std::path::{Path, PathBuf};

pub fn read_png(path: &Path) -> Result<Rgba> {
    let dec = png::Decoder::new(fs::File::open(path).with_context(|| format!("open {}", path.display()))?);
    let mut dec = dec;
    dec.set_transformations(png::Transformations::EXPAND | png::Transformations::STRIP_16);
    let mut reader = dec.read_info()?;
    let mut buf = vec![0; reader.output_buffer_size()];
    let info = reader.next_frame(&mut buf)?;
    let (w, h) = (info.width as usize, info.height as usize);
    let px = match info.color_type {
        png::ColorType::Rgba => buf.chunks(4).take(w * h).map(|c| [c[0], c[1], c[2], c[3]]).collect(),
        png::ColorType::Rgb => buf.chunks(3).take(w * h).map(|c| [c[0], c[1], c[2], 255]).collect(),
        png::ColorType::GrayscaleAlpha => buf.chunks(2).take(w * h).map(|c| [c[0], c[0], c[0], c[1]]).collect(),
        png::ColorType::Grayscale => buf.iter().take(w * h).map(|&g| [g, g, g, 255]).collect(),
        t => bail!("unsupported PNG colour type {t:?}"),
    };
    Ok(Rgba { w, h, px })
}

pub fn write_png(path: &Path, img: &Rgba) -> Result<()> {
    let mut enc = png::Encoder::new(fs::File::create(path)?, img.w as u32, img.h as u32);
    enc.set_color(png::ColorType::Rgba);
    enc.set_depth(png::BitDepth::Eight);
    let data: Vec<u8> = img.px.iter().flatten().copied().collect();
    enc.write_header()?.write_image_data(&data)?;
    Ok(())
}

fn flag(args: &[String], name: &str) -> bool {
    args.iter().any(|a| a == name)
}

fn opt<'a>(args: &'a [String], name: &str) -> Option<&'a str> {
    args.iter().position(|a| a == name).and_then(|i| args.get(i + 1)).map(|s| s.as_str())
}

fn walk(dir: &Path, base: &Path, out: &mut Vec<(String, Vec<u8>)>) -> Result<()> {
    let mut entries: Vec<PathBuf> = fs::read_dir(dir)?.map(|e| e.map(|e| e.path())).collect::<Result<_, _>>()?;
    entries.sort();
    for p in entries {
        if p.is_dir() {
            walk(&p, base, out)?;
        } else {
            let rel = p.strip_prefix(base)?.to_string_lossy().replace('\\', "/");
            out.push((format!("lua/{rel}"), fs::read(&p)?));
        }
    }
    Ok(())
}

fn main() -> Result<()> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    match args.first().map(|s| s.as_str()) {
        Some("img") => {
            let (src, dst) = (Path::new(&args[1]), Path::new(&args[2]));
            let mut img = read_png(src)?;
            if let Some(k) = opt(&args, "--scale") {
                img = img.scale(k.parse()?);
            }
            let cf = if flag(&args, "--i4") {
                Some(ColorFormat::I4)
            } else if flag(&args, "--i8") {
                Some(ColorFormat::I8)
            } else {
                None
            };
            let bin = lvimg::encode(&img, cf, flag(&args, "--rle"))?;
            fs::write(dst, &bin)?;
            println!("{} -> {} ({}x{}, {} bytes)", src.display(), dst.display(), img.w, img.h, bin.len());
        }
        Some("pack") => {
            let (app, preview, out) = (Path::new(&args[1]), Path::new(&args[2]), Path::new(&args[3]));
            let id = opt(&args, "--id").context("--id required")?;
            let title = opt(&args, "--title").unwrap_or("TimeCraft");
            let mut files = Vec::new();
            walk(app, app, &mut files)?;
            let pv = read_png(preview)?;
            let rgba: Vec<u8> = pv.px.iter().flatten().copied().collect();
            let mode = if flag(&args, "--preview-indexed") { face::PreviewMode::Indexed }
                else if flag(&args, "--preview-rle-bgra") { face::PreviewMode::RleBgra }
                else if flag(&args, "--compressed-preview") { face::PreviewMode::AutoRle }
                else { face::PreviewMode::Raw };
            let blob = face::pack(&files, &rgba, id, title, mode)?;
            let check = face::unpack(&blob)?;
            if check.files.len() != files.len() {
                bail!("verification failed");
            }
            if let Some(dir) = out.parent() {
                fs::create_dir_all(dir)?;
            }
            fs::write(out, &blob)?;
            println!("packed {} files, {} bytes -> {}", files.len(), blob.len(), out.display());
        }
        Some("slice") => {
            let sheet = read_png(Path::new(&args[1]))?;
            let out = Path::new(&args[2]);
            fs::create_dir_all(out)?;
            let pair = |s: &str| -> Result<(usize, usize)> {
                let (a, b) = s.split_once('x').context("expected AxB")?;
                Ok((a.parse()?, b.parse()?))
            };
            let blobs = opt(&args, "--blobs").map(|g| g.parse::<usize>()).transpose()?;
            let (cols, rows) = match blobs {
                Some(_) => (opt(&args, "--cols").unwrap_or("8").parse()?, 1),
                None => pair(opt(&args, "--grid").context("--grid or --blobs GAP")?)?,
            };
            let (tw, th) = pair(opt(&args, "--size").unwrap_or("16x16"))?;
            let names: Vec<&str> = opt(&args, "--names").map(|n| n.split(',').collect()).unwrap_or_default();
            let o = slice::Options { cols, rows, target_w: tw, target_h: th, max_colors: opt(&args, "--colors").unwrap_or("12").parse()?, anchor_bottom: flag(&args, "--anchor-bottom"), texel: opt(&args, "--texel").map(|t| t.parse()).transpose()?, texel_exact: flag(&args, "--texel-exact"), trim: flag(&args, "--trim") };
            let sprites = match blobs {
                Some(gap) => slice::slice_blobs(&sheet, &o, gap, opt(&args, "--min-area").unwrap_or("12").parse()?)?,
                None => slice::slice(&sheet, &o)?,
            };
            if !names.is_empty() && names.len() != sprites.len() {
                println!("WARNING: {} objects found, {} names given", sprites.len(), names.len());
            }
            let rows = sprites.len().div_ceil(cols).max(rows);
            let mut preview = Rgba { w: cols * (tw * 6 + 8), h: rows * (th * 6 + 8), px: vec![[40, 42, 50, 255]; cols * (tw * 6 + 8) * rows * (th * 6 + 8)] };
            for (i, sp) in sprites.iter().enumerate() {
                let name = names.get(i).map(|s| s.to_string()).unwrap_or(format!("cell_{i:02}"));
                let Some(sp) = sp else { println!("{name}: empty"); continue };
                write_png(&out.join(format!("{name}.png")), &sp.img)?;
                let colors = lvimg::palette(&sp.img).len() - 1;
                println!("{name}: texel {:.2}px, {}x{} texels, {colors} colours {}", sp.texel, sp.size.0, sp.size.1, sp.warnings.join("; "));
                let big = sp.img.scale(6);
                if big.w > tw * 6 || big.h > th * 6 {
                    continue;
                }
                let (px0, py0) = ((i % cols) * (tw * 6 + 8) + 4, (i / cols) * (th * 6 + 8) + 4);
                for y in 0..big.h {
                    for x in 0..big.w {
                        let p = big.px[y * big.w + x];
                        let checker = if ((x / 6) + (y / 6)) % 2 == 0 { [70, 72, 84, 255] } else { [56, 58, 68, 255] };
                        preview.px[(py0 + y) * preview.w + px0 + x] = if p[3] > 0 { p } else { checker };
                    }
                }
            }
            write_png(&out.join("_preview.png"), &preview)?;
        }
        Some("font") => {
            let glyphs = font::parse(&fs::read_to_string(&args[1])?)?;
            let out = Path::new(&args[2]);
            fs::create_dir_all(out)?;
            let name = opt(&args, "--name").context("--name")?;
            let ink = font::hex(opt(&args, "--ink").unwrap_or("F5EDD8"))?;
            let shadow = opt(&args, "--shadow").map(font::hex).transpose()?;
            let (img, lua) = font::build(&glyphs, ink, shadow, name);
            write_png(&out.join(format!("{name}.png")), &img)?;
            fs::write(out.join(format!("{name}.lua")), lua)?;
            println!("{name}: {} glyphs, atlas {}x{}", glyphs.len(), img.w, img.h);
        }
        Some("stretch") => {
            let src = read_png(Path::new(&args[1]))?;
            let w: usize = opt(&args, "--width").context("--width")?.parse()?;
            let l: usize = opt(&args, "--left").context("--left")?.parse()?;
            let r: usize = opt(&args, "--right").context("--right")?.parse()?;
            if l + r >= src.w || w < l + r {
                bail!("bad slice: image {} wide, left {l}, right {r}, target {w}", src.w);
            }
            let mid = src.w - l - r;
            let mut out = Rgba { w, h: src.h, px: vec![[0; 4]; w * src.h] };
            for y in 0..src.h {
                for x in 0..w {
                    let sx = if x < l { x } else if x >= w - r { src.w - (w - x) } else { l + (x - l) % mid };
                    out.px[y * w + x] = src.px[y * src.w + sx];
                }
            }
            write_png(Path::new(&args[2]), &out)?;
        }
        Some("patch") => {
            let path = Path::new(&args[1]);
            let mut img = read_png(path)?;
            let mut n = 0;
            for line in fs::read_to_string(&args[2])?.lines() {
                let t = line.trim();
                if t.is_empty() || t.starts_with("//") {
                    continue;
                }
                let (xy, val) = t.split_once(' ').context("expected 'x,y value'")?;
                let (x, y) = xy.split_once(',').context("expected x,y")?;
                let (x, y): (usize, usize) = (x.parse()?, y.parse()?);
                if x >= img.w || y >= img.h {
                    bail!("{x},{y} outside {}x{}", img.w, img.h);
                }
                let v = val.split_whitespace().next().unwrap_or("");
                img.px[y * img.w + x] = if v == "clear" { [0; 4] } else { font::hex(v)? };
                n += 1;
            }
            write_png(path, &img)?;
            println!("patched {n} pixels in {}", path.display());
        }
        Some("render") => {
            let scene = fs::read_to_string(&args[1])?;
            let dir = Path::new(&args[2]);
            let (w, h) = (212usize, 520usize);
            let mut out = Rgba { w, h, px: vec![[0, 0, 0, 255]; w * h] };
            let mut cache: std::collections::HashMap<String, Rgba> = Default::default();
            for line in scene.lines() {
                let f: Vec<&str> = line.split_whitespace().collect();
                if f.is_empty() {
                    continue;
                }
                let n = |i: usize| -> Result<i64> { Ok(f.get(i).context("short line")?.parse::<f64>()? as i64) };
                let (x, y) = (n(1)?, n(2)?);
                let blend = |out: &mut Rgba, px: i64, py: i64, c: [u8; 4], opa: i64, clip: (i64, i64, i64, i64)| {
                    if px < clip.0.max(0) || py < clip.1.max(0) || px >= clip.2.min(w as i64) || py >= clip.3.min(h as i64) {
                        return;
                    }
                    let a = c[3] as i64 * opa / 255;
                    let d = &mut out.px[py as usize * w + px as usize];
                    for k in 0..3 {
                        d[k] = ((c[k] as i64 * a + d[k] as i64 * (255 - a)) / 255) as u8;
                    }
                };
                match f[0] {
                    "rect" => {
                        let (rw, rh) = (n(3)?, n(4)?);
                        let c = font::hex(f[5])?;
                        let opa = n(6)?;
                        let clip = (n(8)?, n(9)?, n(10)?, n(11)?);
                        // field 7 = corner radius: LVGL clamps it to half the shorter side and
                        // anti-aliases the arc (coverage from the distance to the corner circle)
                        let r = n(7)?.min(rw / 2).min(rh / 2).max(0) as f64;
                        for py in y..y + rh {
                            for px in x..x + rw {
                                let (fx, fy) = ((px - x) as f64 + 0.5, (py - y) as f64 + 0.5);
                                let cx = if fx < r { r } else if fx > rw as f64 - r { rw as f64 - r } else { fx };
                                let cy = if fy < r { r } else if fy > rh as f64 - r { rh as f64 - r } else { fy };
                                let d = ((fx - cx).powi(2) + (fy - cy).powi(2)).sqrt();
                                let cov = if r > 0.0 { (r - d + 0.5).clamp(0.0, 1.0) } else { 1.0 };
                                if cov > 0.0 {
                                    blend(&mut out, px, py, c, (opa as f64 * cov).round() as i64, clip);
                                }
                            }
                        }
                    }
                    "img" | "zimg" => {
                        let z = if f[0] == "zimg" { f.last().context("zoom")?.parse::<i64>()? } else { 1 };
                        let f = if z > 1 { &f[..f.len() - 1] } else { &f[..] };
                        let name = f[3].trim_end_matches(".bin").trim_end_matches(".png").rsplit('/').next().unwrap_or("").to_string();
                        if !cache.contains_key(&name) {
                            let img = read_png(&dir.join(format!("{name}.png"))).with_context(|| format!("image {name}"))?;
                            cache.insert(name.clone(), img);
                        }
                        let img = &cache[&name];
                        let opa = n(4)?;
                        let clip = (n(5)?, n(6)?, n(7)?, n(8)?);
                        // optional image recolor (LVGL: mix towards the colour by its opa)
                        let rc = if f.len() > 10 { Some((font::hex(f[9])?, n(10)?.clamp(0, 255) as u32)) } else { None };
                        for iy in 0..img.h {
                            for ix in 0..img.w {
                                let mut p = img.px[iy * img.w + ix];
                                if let Some((c, ro)) = rc {
                                    for k in 0..3 {
                                        p[k] = ((p[k] as u32 * (255 - ro) + c[k] as u32 * ro + 127) / 255) as u8;
                                    }
                                }
                                for dy in 0..z {
                                    for dx in 0..z {
                                        blend(&mut out, x + ix as i64 * z + dx, y + iy as i64 * z + dy, p, opa, clip);
                                    }
                                }
                            }
                        }
                    }
                    other => bail!("unknown scene op {other}"),
                }
            }
            write_png(Path::new(&args[3]), &out)?;
        }
        Some("inspect") => {
            let blob = fs::read(&args[1])?;
            if blob.first() == Some(&lvimg::MAGIC) {
                let img = lvimg::decode(&blob)?;
                println!("LVGL image {}x{}, {} bytes", img.w, img.h, blob.len());
                if let Some(o) = opt(&args, "--png") {
                    write_png(Path::new(o), &img)?;
                }
                return Ok(());
            }
            let u = face::unpack(&blob)?;
            println!("id={} title={:?} files={} entry={}", u.id, u.title, u.files.len(), u.files[u.entry_index].0);
            for (name, data) in &u.files {
                println!("  {:>8}  {name}", data.len());
            }
            if let Some(dir) = opt(&args, "--extract") {
                for (name, data) in &u.files {
                    let p = Path::new(dir).join(name);
                    fs::create_dir_all(p.parent().unwrap())?;
                    fs::write(p, data)?;
                }
            }
        }
        Some("quant") => {
            let (src, dst) = (args.get(1).context("in.png")?, args.get(2).context("out.png")?);
            let q = opt(&args, "--quality").unwrap_or("85-100");
            let (lo, hi) = q.split_once('-').context("--quality MIN-MAX")?;
            let img = read_png(Path::new(src))?;
            let mut liq = imagequant::new();
            liq.set_quality(lo.parse()?, hi.parse()?)?;
            liq.set_speed(1)?;
            let px: Vec<imagequant::RGBA> = img.px.iter().map(|p| imagequant::RGBA::new(p[0], p[1], p[2], p[3])).collect();
            let mut li = liq.new_image(px, img.w, img.h, 0.0)?;
            let mut res = match liq.quantize(&mut li) {
                Ok(r) => r,
                Err(imagequant::Error::QualityTooLow) => { println!("{src}: kept (quality {q} not reachable)"); return Ok(()); }
                Err(e) => return Err(e.into()),
            };
            res.set_dithering_level(0.0)?;
            let (pal, idx) = res.remapped(&mut li)?;
            let mut enc = png::Encoder::new(fs::File::create(dst)?, img.w as u32, img.h as u32);
            enc.set_color(png::ColorType::Indexed);
            enc.set_depth(png::BitDepth::Eight);
            enc.set_compression(png::Compression::Best);
            enc.set_palette(pal.iter().flat_map(|c| [c.r, c.g, c.b]).collect::<Vec<u8>>());
            enc.set_trns(pal.iter().map(|c| c.a).collect::<Vec<u8>>());
            enc.write_header()?.write_image_data(&idx)?;
            println!("{src}: {} colours, quality {}", pal.len(), res.quantization_quality().unwrap_or(0));
        }
        _ => {
            eprintln!("usage: tc img|pack|inspect ... (see tools/tc/src/main.rs)");
            std::process::exit(2);
        }
    }
    Ok(())
}
