use super::*;
fn input(name: &str, n: usize) -> Input {
    Input {
        name: name.to_owned(),
        size: 1,
        digest: sha(&[0]).unwrap(),
        solo: Encoded {
            file: "".into(),
            n,
            side: vec![],
        },
    }
}
fn archive() -> Vec<u8> {
    let mut b = MAGIC.to_vec();
    b.extend(2u32.to_le_bytes());
    let a = input("á photo.jpg", 1);
    let x = input("2.jpeg", 1);
    append(&mut b, &a, None, &a.solo, &[0]).unwrap();
    let side = Encoded {
        file: "".into(),
        n: 1,
        side: vec![1, 0, 0, 0, 255],
    };
    append(&mut b, &x, Some(0), &side, &[9]).unwrap();
    b.extend(sha(&b).unwrap());
    b
}
#[test]
fn hash_known_vector() {
    let got = sha(b"abc").unwrap().map(|c| format!("{c:02x}")).join("");
    assert_eq!(
        got,
        "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
    );
}
#[test]
fn names() {
    for bad in [
        "LPT7.JPEG",
        "con.jpg",
        "aux .jpg",
        "..\\test.jpg",
        "./a.jpg",
        "file:s.jpg",
        "x.bin",
        "com¹.JPG",
        "ABC.jpg ",
        ".jpg",
        "a\nb.jpg",
        "*x.JPG",
    ] {
        assert!(!name_ok(bad), "{bad}")
    }
    for good in ["abc.JPG", "café 1.jpg", "秋 2.jpeg", "phone(1).JPEG"] {
        assert!(name_ok(good))
    }
}
#[test]
fn parse_round_trip() {
    let b = archive();
    let t = parse(&b).unwrap();
    assert_eq!(t.len(), 2);
    assert_eq!(t[0].name, "á photo.jpg");
    assert_eq!(t[0].parent, None);
    assert_eq!(t[1].parent, Some(0));
    assert_eq!(t[1].field, [255]);
    assert_eq!(t[1].payload, [9]);
}
#[test]
fn integrity() {
    let b = archive();
    for i in 0..b.len() {
        let mut copy = b.clone();
        copy[i] ^= 1;
        assert!(parse(&copy).is_err());
        assert!(parse(&b[..i]).is_err());
    }
}
#[test]
fn invalid_indices() {
    let mut b = archive();
    b.truncate(b.len() - 32);
    b[13] = 22;
    b[14] = 0;
    b[15] = 0;
    b.extend(sha(&b).unwrap());
    assert!(parse(&b).is_err());
}
#[test]
fn global_selection() {
    // Enumerate 4! orders for 100 matrices with cycles, ties and missing edges.
    let roots: Vec<_> = (0..4).map(|i| input(&format!("{i}.jpg"), 30 + i)).collect();
    let mut x = 99u32;
    for _ in 0..100 {
        let mut next = || {
            x = x.wrapping_mul(1664525).wrapping_add(1013904223);
            (x >> 16) as usize
        };
        let e: Vec<Vec<_>> = (0..4)
            .map(|_| {
                (0..4)
                    .map(|_| {
                        (next() % 6 != 0).then(|| Encoded {
                            file: String::new(),
                            n: 1 + next() % 32,
                            side: vec![0; next() % 8],
                        })
                    })
                    .collect()
            })
            .collect();
        let sol = plan(&roots, &e);
        let cost = sol
            .iter()
            .map(|(i, j)| j.map_or(roots[*i].solo.cost(), |j| e[*i][j].as_ref().unwrap().cost()))
            .sum::<usize>();
        let mut best = usize::MAX;
        for a in 0..4 {
            for b in 0..4 {
                for c in 0..4 {
                    for d in 0..4 {
                        let perm = [a, b, c, d];
                        if perm.iter().collect::<HashSet<_>>().len() != 4 {
                            continue;
                        }
                        let mut total = 0;
                        for (k, &i) in perm.iter().enumerate() {
                            let mut price = roots[i].solo.cost();
                            for &j in &perm[..k] {
                                if let Some(m) = &e[i][j] {
                                    price = price.min(m.cost())
                                }
                            }
                            total += price;
                        }
                        best = best.min(total);
                    }
                }
            }
        }
        assert_eq!(cost, best);
    }
}
#[test]
fn model_identifiers() {
    let mut b = archive();
    b.truncate(b.len() - 32);
    b[..8].copy_from_slice(BIASED);
    b.extend(sha(&b).unwrap());
    assert_eq!(parse(&b).unwrap().len(), 2);
    b.truncate(b.len() - 32);
    b[..8].copy_from_slice(b"RPJA0042");
    b.extend(sha(&b).unwrap());
    assert!(parse(&b).is_err());
}
