//! Xiaomi Smart Band 10 watchface container (EasyFace Gen2 ".face"), main screen only.
//!
//! Port of the hardware-proven layout in RedBand-GB `RedBandLuaWatchface/build_face.py`
//! (MIT, © 2026 Ryntra). Facts that matter on the band:
//! * magic `5A A5 34 12`, 272-byte header, 16-byte entry per file;
//! * a sentinel entry pointing at the index of `lua/main.lua` (otherwise the face boots black);
//! * files sorted by name (EasyFace-built faces put files after `lua/main.lua`, so it need not be last);
//! * a raw BGRA 212×520 preview at the end.

use anyhow::{bail, ensure, Result};

pub const W: usize = 212;
pub const H: usize = 520;
pub const ENTRY: &str = "lua/main.lua";

fn align4(n: usize) -> usize {
    (n + 3) & !3
}

fn fixed(s: &str, n: usize) -> Vec<u8> {
    let mut b: Vec<u8> = s.bytes().take(n).collect();
    b.resize(n, 0);
    b
}

/// `files`: (path inside the package, e.g. `lua/main.lua`, bytes). `preview_rgba`: 212×520×4.
pub fn pack(files: &[(String, Vec<u8>)], preview_rgba: &[u8], id: &str, title: &str) -> Result<Vec<u8>> {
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

    out.extend_from_slice(&0u32.to_le_bytes());
    out.extend_from_slice(&(W as u16).to_le_bytes());
    out.extend_from_slice(&(H as u16).to_le_bytes());
    out.extend_from_slice(&((W * H * 4) as u32).to_le_bytes());
    for p in preview_rgba.chunks(4) {
        out.extend_from_slice(&[p[2], p[1], p[0], p[3]]);
    }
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
    let tail = &blob[blob.len() - (12 + W * H * 4)..];
    ensure!(u16::from_le_bytes([tail[4], tail[5]]) as usize == W && u16::from_le_bytes([tail[6], tail[7]]) as usize == H, "bad preview");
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
        let blob = pack(&files, &vec![7; W * H * 4], "123456789", "TEST").unwrap();
        let u = unpack(&blob).unwrap();
        assert_eq!(u.id, "123456789");
        assert_eq!(u.title, "TEST");
        assert_eq!(u.files.len(), 3);
        assert_eq!(u.files[u.entry_index].1, b"print(1)");
    }

    #[test]
    fn reads_third_party_layout() {
        let files = vec![("lua/main.lua".into(), b"m".to_vec()), ("lua/zz/x.lua".into(), b"x".to_vec())];
        let u = unpack(&pack(&files, &vec![0; W * H * 4], "1", "T").unwrap()).unwrap();
        assert_eq!(u.files[u.entry_index].0, ENTRY);
    }
}
