//! Xiaomi Smart Band 10 watchface container (EasyFace Gen2 ".face"), main screen only.
//!
//! Port of the hardware-proven layout in RedBand-GB `RedBandLuaWatchface/build_face.py`
//! (MIT, © 2026 Ryntra). Facts that matter on the band:
//! * magic `5A A5 34 12`, 272-byte header, 16-byte entry per file;
//! * a sentinel entry pointing at the index of `lua/main.lua` (otherwise the face boots black);
//! * files sorted by name (EasyFace-built faces put files after `lua/main.lua`, so it need not be last);
//! * a 212×520 preview at the end, raw or Xiaomi RLE-compressed BGRA.

use anyhow::{bail, ensure, Result};
use std::collections::HashMap;

pub const W: usize = 212;
pub const H: usize = 520;
pub const ENTRY: &str = "lua/main.lua";

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum PreviewMode { Raw, AutoRle, Indexed, RleBgra }

fn align4(n: usize) -> usize {
    (n + 3) & !3
}

fn fixed(s: &str, n: usize) -> Vec<u8> {
    let mut b: Vec<u8> = s.bytes().take(n).collect();
    b.resize(n, 0);
    b
}

/// `files`: (path inside the package, e.g. `lua/main.lua`, bytes). `preview_rgba`: 212×520×4.
pub fn pack(files: &[(String, Vec<u8>)], preview_rgba: &[u8], id: &str, title: &str, mode: PreviewMode) -> Result<Vec<u8>> {
    ensure!(preview_rgba.len() == W * H * 4, "preview must be 212x520");
    ensure!(id.len() <= 10 && id.bytes().all(|b| b.is_ascii_digit()), "id must be up to 10 digits");
    let mut files: Vec<&(String, Vec<u8>)> = files.iter().collect();
    files.sort_by(|a, b| a.0.cmp(&b.0));
    let Some(main_index) = files.iter().position(|f| f.0 == ENTRY) else { bail!("{ENTRY} missing") };
    for (name, data) in &files {
        ensure!(name.is_ascii() && name.len() < 256, "bad file name {name}");
        ensure!(data.len() < 1 << 24, "{name} is larger than 16 MiB");
    }

    let n = files.len();
    let idx = 272;
    let desc = idx + n * 16;
    let mut cur = desc + 16;
    let mut listing = Vec::with_capacity(n);
    for (name, data) in &files {
        let len = 20 + name.len() + data.len();
        listing.push((cur, len));
        cur = align4(cur + len);
    }

    let mut out: Vec<u8> = vec![0x5a, 0xa5, 0x34, 0x12];
    out.extend_from_slice(&[0, 10]);
    out.extend_from_slice(&[0; 10]);
    out.extend_from_slice(&0x800u32.to_le_bytes());
    out.extend_from_slice(&[0; 8]);
    out.extend_from_slice(&1u16.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    out.extend_from_slice(&(cur as u32).to_le_bytes());
    out.extend_from_slice(&[0; 4]);
    out.extend(fixed(id, 10));
    out.extend_from_slice(&[0; 14]);
    out.extend_from_slice(&[0; 40]);
    out.extend(fixed(title, 16));
    out.extend_from_slice(&[0; 52]);
    let mut meta: Vec<u32> = vec![
        cur as u32, 1, (idx - 16) as u32, 0, idx as u32, 0, idx as u32, 0, idx as u32, 0, idx as u32, n as u32,
        idx as u32, 0,
    ];
    for _ in 0..4 {
        meta.extend([desc as u32, 0]);
    }
    for v in meta.into_iter().chain([0, desc as u32, 16]) {
        out.extend_from_slice(&v.to_le_bytes());
    }
    ensure!(out.len() == 272, "header is {} bytes", out.len());

    let entry = |out: &mut Vec<u8>, i: usize, off: usize, size: usize| {
        out.extend_from_slice(&(i as u16).to_le_bytes());
        out.extend_from_slice(&0x0500u16.to_le_bytes());
        out.extend_from_slice(&0u32.to_le_bytes());
        out.extend_from_slice(&(off as u32).to_le_bytes());
        out.extend_from_slice(&(size as u32).to_le_bytes());
    };
    for (i, &(off, size)) in listing.iter().enumerate() {
        entry(&mut out, i, off, size);
    }
    entry(&mut out, main_index, 0, 0);

    for ((name, data), &(off, size)) in files.iter().zip(&listing) {
        ensure!(out.len() == off);
        out.extend_from_slice(&(data.len() as u32).to_le_bytes()[..3]);
        out.push(name.len() as u8);
        out.extend_from_slice(&[0; 16]);
        out.extend_from_slice(name.as_bytes());
        out.extend_from_slice(data);
        out.resize(align4(off + size), 0);
    }
    ensure!(out.len() == cur);

    let mut raw = Vec::with_capacity(preview_rgba.len());
    for p in preview_rgba.chunks_exact(4) { raw.extend_from_slice(&[p[2], p[1], p[0], p[3]]); }
    // Xiaomi RLE v1, as used for preview blocks by band10-toolkit. Keep raw when smaller.
    let mut rle = Vec::new();
    let mut i = 0;
    while i < raw.len() {
        let mut end = i + 4;
        while end < raw.len() && end - i < 127 * 4 && raw[end..end + 4] == raw[i..i + 4] { end += 4; }
        rle.push(((end - i) / 4) as u8);
        rle.extend_from_slice(&raw[i..i + 4]);
        i = end;
    }
    // Indexed previews use the toolkit's 256-entry BGRA palette and RLE v2.
    let mut palette = HashMap::new();
    let mut indexed = vec![0u8; 1024];
    for pixel in raw.chunks_exact(4) {
        let key: [u8; 4] = pixel.try_into().unwrap();
        let index = if let Some(&index) = palette.get(&key) { index } else {
            if palette.len() == 256 { indexed.clear(); break; }
            let index = palette.len() as u8;
            indexed[index as usize * 4..index as usize * 4 + 4].copy_from_slice(&key);
            palette.insert(key, index);
            index
        };
        indexed.push(index);
    }
    let mut rle_indexed = Vec::new();
    let mut pos = 0;
    while pos < indexed.len() {
        let mut repeat = 1;
        while repeat < 127 && pos + repeat < indexed.len() && indexed[pos + repeat] == indexed[pos] { repeat += 1; }
        if repeat >= 3 {
            rle_indexed.extend_from_slice(&[repeat as u8, indexed[pos]]);
            pos += repeat;
        } else {
            let start = pos;
            pos += repeat;
            while pos < indexed.len() && pos - start < 127 {
                let mut next = 1;
                while next < 3 && pos + next < indexed.len() && indexed[pos + next] == indexed[pos] { next += 1; }
                if next >= 3 { break; }
                pos += next.min(127 - (pos - start));
            }
            rle_indexed.push(0x80 | (pos - start) as u8);
            rle_indexed.extend_from_slice(&indexed[start..pos]);
        }
    }
    if mode == PreviewMode::Indexed { ensure!(!indexed.is_empty(), "indexed preview needs at most 256 RGBA colors"); }
    let use_indexed = mode == PreviewMode::Indexed || (mode == PreviewMode::AutoRle && !indexed.is_empty() && rle_indexed.len() < rle.len() && rle_indexed.len() + 8 < raw.len());
    let compressed = mode == PreviewMode::RleBgra || (mode == PreviewMode::AutoRle && (use_indexed || rle.len() + 8 < raw.len()));
    out.extend_from_slice(&(if use_indexed && compressed { 0x410u32 } else if use_indexed { 0x10 } else if compressed { 0x400 } else { 0 }).to_le_bytes());
    out.extend_from_slice(&(W as u16).to_le_bytes());
    out.extend_from_slice(&(H as u16).to_le_bytes());
    out.extend_from_slice(&(if use_indexed && compressed { rle_indexed.len() + 8 } else if use_indexed { indexed.len() } else if compressed { rle.len() + 8 } else { raw.len() } as u32).to_le_bytes());
    if compressed {
        out.extend_from_slice(&[0xe0, 0x21, 0xa5, 0x5a]);
        let (uncompressed_len, bpp, data) = if use_indexed { (indexed.len(), 1, &rle_indexed) } else { (raw.len(), 4, &rle) };
        out.extend_from_slice(&(((uncompressed_len as u32) << 4) | bpp).to_le_bytes());
        out.extend_from_slice(data);
    } else { out.extend_from_slice(if use_indexed { &indexed } else { &raw }); }
    Ok(out)
}

/// Parsed view of a packed face, used to verify every build.
#[derive(Debug)]
pub struct Unpacked {
    pub id: String,
    pub title: String,
    pub files: Vec<(String, Vec<u8>)>,
    pub entry_index: usize,
}

pub fn unpack(blob: &[u8]) -> Result<Unpacked> {
    ensure!(blob.len() > 272 && blob[..4] == [0x5a, 0xa5, 0x34, 0x12], "bad magic");
    let u16at = |o: usize| u16::from_le_bytes([blob[o], blob[o + 1]]) as usize;
    let u32at = |o: usize| u32::from_le_bytes(blob[o..o + 4].try_into().unwrap()) as usize;
    ensure!((u16at(28), u16at(30)) == (1, 0), "only main-screen packages are supported");
    let cstr = |b: &[u8]| String::from_utf8_lossy(b.split(|&c| c == 0).next().unwrap()).into_owned();
    let n = u32at(216);
    let mut files = Vec::with_capacity(n);
    for i in 0..n {
        let e = 272 + i * 16;
        ensure!(u16at(e) == i && u16at(e + 2) == 0x0500, "bad entry {i}");
        let (off, size) = (u32at(e + 8), u32at(e + 12));
        ensure!(off + size <= blob.len(), "entry {i} out of range");
        let len = blob[off] as usize | (blob[off + 1] as usize) << 8 | (blob[off + 2] as usize) << 16;
        let nl = blob[off + 3] as usize;
        let name = String::from_utf8(blob[off + 20..off + 20 + nl].to_vec())?;
        ensure!(20 + nl + len == size, "size mismatch in {name}");
        files.push((name, blob[off + 20 + nl..off + 20 + nl + len].to_vec()));
    }
    let entry_index = u16at(272 + n * 16);
    ensure!(files.get(entry_index).map(|f| f.0.as_str()) == Some(ENTRY), "entry sentinel does not point at {ENTRY}");
    let preview_offset = u32at(32);
    ensure!(preview_offset <= blob.len() && blob.len() - preview_offset >= 12, "missing preview");
    let tail = &blob[preview_offset..];
    let width = u16::from_le_bytes([tail[4], tail[5]]) as usize;
    let height = u16::from_le_bytes([tail[6], tail[7]]) as usize;
    ensure!(width > 0 && height > 0, "bad preview dimensions");
    let pixels = width * height;
    let size = u32::from_le_bytes(tail[8..12].try_into().unwrap()) as usize;
    ensure!(size == tail.len() - 12, "bad preview length");
    if tail[1] == 4 {
        ensure!(size >= 8 && tail[12..16] == [0xe0, 0x21, 0xa5, 0x5a], "bad preview RLE");
        let indexed = tail[0] == 0x10;
        ensure!(indexed || tail[0] == 0, "bad preview format");
        let expected = if indexed { 1024 + pixels } else { pixels * 4 };
        let bpp = if indexed { 1 } else { 4 };
        ensure!(u32::from_le_bytes(tail[16..20].try_into().unwrap()) == ((expected as u32) << 4 | bpp as u32), "bad preview RLE size");
        let (mut pos, mut decoded) = (20, 0usize);
        while pos < tail.len() {
            let control = tail[pos]; pos += 1;
            let count = (control & 127) as usize;
            ensure!(count > 0, "bad preview RLE packet");
            let bytes = if indexed && control & 128 != 0 { count } else { bpp };
            ensure!((indexed || control & 128 == 0) && bytes <= tail.len() - pos, "bad preview RLE packet");
            pos += bytes;
            decoded += count * bpp;
            ensure!(decoded <= expected, "preview RLE overflow");
        }
        ensure!(decoded == expected, "bad preview pixel count");
    } else {
        ensure!((tail[0..4] == [0, 0, 0, 0] && size == pixels * 4) || (tail[0..4] == [0x10, 0, 0, 0] && size == 1024 + pixels), "unsupported preview");
    }
    Ok(Unpacked { id: cstr(&blob[0x28..0x32]), title: cstr(&blob[0x68..0x78]), files, entry_index })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pack_unpack_round_trip() {
        let files = vec![
            ("lua/main.lua".to_string(), b"print(1)".to_vec()),
            ("lua/a.bin".to_string(), vec![1, 2, 3]),
            ("lua/lib/x.lua".to_string(), b"return {}".to_vec()),
        ];
        let blob = pack(&files, &vec![7; W * H * 4], "123456789", "TEST", PreviewMode::AutoRle).unwrap();
        let u = unpack(&blob).unwrap();
        assert_eq!(u.id, "123456789");
        assert_eq!(u.title, "TEST");
        assert_eq!(u.files.len(), 3);
        assert_eq!(u.files[u.entry_index].1, b"print(1)");
    }

    #[test]
    fn reads_third_party_layout() {
        let files = vec![("lua/main.lua".into(), b"m".to_vec()), ("lua/zz/x.lua".into(), b"x".to_vec())];
        let u = unpack(&pack(&files, &vec![0; W * H * 4], "1", "T", PreviewMode::Raw).unwrap()).unwrap();
        assert_eq!(u.files[u.entry_index].0, ENTRY);
    }

    #[test]
    fn preview_encodings_and_corruption() {
        let files = vec![(ENTRY.to_string(), b"return".to_vec())];
        let pixels = vec![40; W * H * 4];
        let encoded = pack(&files, &pixels, "1", "T", PreviewMode::AutoRle).unwrap();
        let offset = u32::from_le_bytes(encoded[32..36].try_into().unwrap()) as usize;
        assert_eq!(&encoded[offset..offset + 2], &[0x10, 4]);
        assert!(encoded.len() < 10_000);
        assert!(unpack(&encoded).is_ok());
        let mut damaged = encoded.clone();
        damaged[offset + 20] = 0;
        assert!(unpack(&damaged).is_err());
        let raw = pack(&files, &pixels, "1", "T", PreviewMode::Raw).unwrap();
        assert_eq!(&raw[offset..offset + 2], &[0, 0]);
        assert!(unpack(&raw).is_ok());
        let mut smaller = raw.clone();
        let (w, h) = (106u16, 260u16);
        let len = w as u32 * h as u32 * 4;
        smaller[offset + 4..offset + 6].copy_from_slice(&w.to_le_bytes());
        smaller[offset + 6..offset + 8].copy_from_slice(&h.to_le_bytes());
        smaller[offset + 8..offset + 12].copy_from_slice(&len.to_le_bytes());
        smaller.truncate(offset + 12 + len as usize);
        assert!(unpack(&smaller).is_ok());
        smaller.pop();
        assert!(unpack(&smaller).is_err());
        let varied: Vec<u8> = (0..W * H).flat_map(|i| [(i & 255) as u8, ((i >> 8) & 255) as u8, 0, 255]).collect();
        let fallback = pack(&files, &varied, "1", "T", PreviewMode::AutoRle).unwrap();
        assert_eq!(&fallback[offset..offset + 2], &[0, 0]);
        assert!(unpack(&fallback).is_ok());
        let indexed = pack(&files, &pixels, "1", "T", PreviewMode::Indexed).unwrap();
        assert_eq!(&indexed[offset..offset + 2], &[0x10, 0]);
        assert!(unpack(&indexed).is_ok());
        assert!(pack(&files, &varied, "1", "T", PreviewMode::Indexed).is_err());
        let bgra = pack(&files, &pixels, "1", "T", PreviewMode::RleBgra).unwrap();
        assert_eq!(&bgra[offset..offset + 2], &[0, 4]);
        assert!(unpack(&bgra).is_ok());
    }
}
