//! The native reader accepts only the two documented model IDs.
use crate::{Error, Result, ensure, sha};
use std::collections::HashSet;
pub const LIMIT: usize = 512 * 1024 * 1024;
pub const MAX_FILE: usize = 128 * 1024 * 1024;
pub const MAGIC: &[u8; 8] = b"RPJA0009";
pub const BIASED: &[u8; 8] = b"RPJA0040";
pub fn name_ok(s: &str) -> bool {
    if s.len() > 230
        || s.starts_with(['.', ' '])
        || s.chars().any(|c| {
            c.is_control()
                || r#"/\:*?"<>|"#.contains(c)
                || matches!(c,'\u{202a}'..='\u{202e}'|'\u{2066}'..='\u{2069}')
        })
    {
        return false;
    }
    let stem = s.split('.').next().unwrap_or("").trim_end().to_uppercase();
    if matches!(
        stem.as_str(),
        "CON" | "PRN" | "AUX" | "NUL" | "CONIN$" | "CONOUT$"
    ) || ((stem.starts_with("COM") || stem.starts_with("LPT"))
        && stem.chars().count() == 4
        && stem
            .chars()
            .last()
            .is_some_and(|c| "0123456789¹²³".contains(c)))
    {
        return false;
    }
    let s = s.to_ascii_lowercase();
    s.ends_with(".jpg") || s.ends_with(".jpeg")
}
#[derive(Clone, Debug)]
pub struct Encoded {
    pub n: usize,
    pub file: String,
    pub side: Vec<u8>,
}
impl Encoded {
    pub fn cost(&self) -> usize {
        self.n + self.side.len()
    }
}
pub struct Input {
    pub name: String,
    pub size: usize,
    pub digest: [u8; 32],
    pub solo: Encoded,
}
pub struct Member<'a> {
    pub name: &'a str,
    pub parent: Option<usize>,
    pub size: usize,
    pub digest: [u8; 32],
    pub field: &'a [u8],
    pub payload: &'a [u8],
}
fn take<'a>(p: &mut &'a [u8], n: usize) -> Result<&'a [u8]> {
    let (a, b) = p
        .split_at_checked(n)
        .ok_or_else(|| Error::other("truncated archive"))?;
    *p = b;
    Ok(a)
}
fn u32le(d: &[u8]) -> usize {
    u32::from_le_bytes(d.try_into().unwrap()) as usize
}
pub fn parse(b: &[u8]) -> Result<Vec<Member<'_>>> {
    ensure(
        b.len() >= 44 && b.len() <= LIMIT && (&b[..8] == MAGIC || &b[..8] == BIASED),
        "expected an RPJA0009 or RPJA0040 archive",
    )?;
    let (body, footer) = b.split_at(b.len() - 32);
    ensure(sha(body)? == footer, "archive checksum mismatch")?;
    let n = u32le(&body[8..12]);
    ensure((1..=100).contains(&n), "bad count")?;
    let mut data = &body[12..];
    let mut out = vec![];
    let mut names = HashSet::new();
    let mut total = 0;
    for i in 0..n {
        let h = take(&mut data, 44)?;
        let r = u16::from_le_bytes([h[2], h[3]]) as usize;
        let size = u32le(&h[4..8]);
        total += size;
        ensure(
            (1..=MAX_FILE).contains(&size) && total <= LIMIT,
            "excessive member size",
        )?;
        let name = std::str::from_utf8(take(&mut data, h[0] as usize)?).map_err(Error::other)?;
        ensure(
            name_ok(name) && names.insert(name.to_uppercase()),
            "unsafe or duplicate name",
        )?;
        let mut p = take(&mut data, u32le(&h[8..12]))?;
        let (parent, field) = match h[1] {
            21 if r == 65535 => (None, &[][..]),
            22 if r < i => {
                let k = u32le(take(&mut p, 4)?);
                ensure((1..=1000000).contains(&k), "bad field length")?;
                (Some(r), take(&mut p, k)?)
            }
            _ => return Err(Error::other("invalid reference")),
        };
        ensure(!p.is_empty(), "empty payload")?;
        out.push(Member {
            name,
            parent,
            size,
            digest: h[12..44].try_into().unwrap(),
            field,
            payload: p,
        });
    }
    ensure(data.is_empty(), "extra bytes")?;
    Ok(out)
}
pub fn append(
    b: &mut Vec<u8>,
    m: &Input,
    par: Option<usize>,
    e: &Encoded,
    blob: &[u8],
) -> Result<()> {
    ensure(
        blob.len() == e.n && b.len() + 44 + m.name.len() + e.cost() + 32 <= LIMIT,
        "archive size limit",
    )?;
    b.extend([m.name.len() as u8, if par.is_some() { 22 } else { 21 }]);
    b.extend((par.unwrap_or(65535) as u16).to_le_bytes());
    b.extend((m.size as u32).to_le_bytes());
    b.extend((e.cost() as u32).to_le_bytes());
    b.extend(m.digest);
    b.extend(m.name.as_bytes());
    b.extend(&e.side);
    b.extend(blob);
    Ok(())
}

pub type Plan = Vec<(usize, Option<usize>)>;
/// Dynamic program over decoded subsets. Future costs depend on the set
/// of originals available, never on how those originals were compressed.
pub fn plan(roots: &[Input], edges: &[Vec<Option<Encoded>>]) -> Plan {
    let n = roots.len();
    assert!((1..=6).contains(&n));
    let mut tab = vec![(usize::MAX, Vec::new()); 1 << n];
    tab[0].0 = 0;
    for mask in 0..(1 << n) - 1 {
        for i in 0..n {
            if mask & (1 << i) != 0 {
                continue;
            }
            let mut cost = roots[i].solo.cost();
            let mut parent = None;
            for &(j, _) in &tab[mask].1 {
                let e: &Option<Encoded> = &edges[i][j];
                if let Some(e) = e
                    && e.cost() < cost
                {
                    cost = e.cost();
                    parent = Some(j);
                }
            }
            let next = mask | (1 << i);
            if tab[mask].0 + cost < tab[next].0 {
                let mut v = tab[mask].1.clone();
                v.push((i, parent));
                tab[next] = (tab[mask].0 + cost, v)
            }
        }
    }
    tab.pop().unwrap().1
}
