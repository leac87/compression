//! Native Windows client for trusted JPEG archives. No Cargo dependencies.
//! All temporary inputs use ASCII filenames. Public names live only in the index.
mod container;
mod platform;
use container::{BIASED, Encoded, Input, LIMIT, MAGIC, MAX_FILE, append, name_ok, parse, plan};
use platform::sha;
use std::collections::HashSet;
use std::os::windows::process::CommandExt;
use std::{
    env, fs,
    io::{Error, Result, Write},
    path::{Path, PathBuf},
    process::{Command, Stdio},
};
const HELP: &str = "RPJA 0.9.1 | Leandro Cota | JPEG research codec
  rpja pack NEW.rpa IMAGE.jpg [MORE.jpg ...]
  rpja album NEW.rpa IMAGE.jpg OTHER.jpg [MORE.jpg ...]
  rpja search NEW.rpa IMAGE.jpg OTHER.jpg [MORE.jpg ...]
  rpja list FILE.rpa
  rpja verify FILE.rpa
  rpja unpack FILE.rpa NEW_DIRECTORY
Optional before pack, album or search: --bias uses model 40. --best tries both.\nPack 1-100 JPEGs independently, or fit reference fields for 2-6 with album.
Search tries three grids. Album and search require scripts/vision.ps1.
Keep originals and this reader. Use only trusted inputs and archives.";
fn ensure(b: bool, s: &str) -> Result<()> {
    if b {
        Ok(())
    } else {
        Err(Error::other(s.to_owned()))
    }
}
fn save(p: &Path, data: &[u8]) -> Result<()> {
    let mut f = fs::File::create_new(p)?;
    f.write_all(data)?;
    f.sync_all()
}
fn read(p: &Path, max: usize) -> Result<Vec<u8>> {
    let meta = fs::metadata(p)?;
    ensure(
        meta.is_file() && meta.len() <= max as u64,
        "size limit or invalid file",
    )?;
    let data = fs::read(p)?;
    ensure(data.len() <= max, "size limit")?;
    Ok(data)
}
struct Work {
    dir: PathBuf,
    home: PathBuf,
    biased: bool,
}
impl Drop for Work {
    fn drop(&mut self) {
        if let Err(e) = fs::remove_dir_all(&self.dir) {
            eprintln!("Temporary cleanup failed for {} ({e})", self.dir.display())
        }
    }
}
impl Work {
    fn new(biased: bool) -> Result<Work> {
        let home = env::current_exe()?
            .parent()
            .ok_or_else(|| Error::other("program directory"))?
            .to_owned();
        let dir = env::temp_dir().join(platform::unique()?);
        fs::create_dir(&dir)?;
        Ok(Work { dir, home, biased })
    }
    fn read(&self, file: &str) -> Result<Vec<u8>> {
        read(&self.dir.join(file), LIMIT)
    }
    fn write(&self, file: &str, data: &[u8]) -> Result<()> {
        save(&self.dir.join(file), data)
    }
    fn exec(&self, exe: &Path, args: &[&str], projected: bool) -> Result<()> {
        let mut c = Command::new(exe);
        c.current_dir(&self.dir)
            .args(args)
            .creation_flags(0x08000000)
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::piped())
            .env_remove("ALBJ_REPLAY")
            .env_remove("RPA_AUDIT");
        if projected {
            c.env("ALBJ_REPLAY", "reference.bin");
        }
        let p = c
            .output()
            .map_err(|e| Error::other(format!("Cannot start {} ({e})", exe.display())))?;
        if !p.status.success() {
            return Err(Error::other(format!(
                "{} exited {}. {}",
                exe.display(),
                p.status,
                String::from_utf8_lossy(&p.stderr)
                    .chars()
                    .take(300)
                    .collect::<String>()
            )));
        }
        Ok(())
    }
    fn codec(&self, args: &[&str], projected: bool) -> Result<()> {
        self.exec(
            &self.home.join(if self.biased {
                "tools/model40.exe"
            } else {
                "tools/model9.exe"
            }),
            args,
            projected,
        )
    }
    fn project(&self, field: &[u8], base: &str) -> Result<()> {
        fs::write(self.dir.join("side.bin"), field)?;
        let path = self.dir.join("reference.bin");
        if path.exists() {
            fs::remove_file(path)?;
        }
        self.exec(
            &self.home.join("tools/projector.exe"),
            &["project", "side.bin", "reference.bin", "mesh", base],
            false,
        )
    }
    fn fit(&self, i: usize, j: usize, step: &str, python: &Path) -> Result<Encoded> {
        let tgt = format!("s{i}.jpg");
        let src = format!("s{j}.jpg");
        let k = format!("{i}_{j}_{step}");
        let (flow, mesh, file) = (format!("{k}.grid"), format!("{k}.mesh"), format!("{k}.pja"));
        let script = self.home.join("scripts/align.py");
        self.exec(
            python,
            &[
                script.to_str().ok_or_else(|| Error::other("script path"))?,
                &tgt,
                &src,
                &flow,
                step,
            ],
            false,
        )?;
        self.exec(
            &self.home.join("tools/projector.exe"),
            &["field", &tgt, &mesh, "mesh", &src, &flow],
            false,
        )?;
        let field = self.read(&mesh)?;
        self.project(&field, &src)?;
        let mut side = (field.len() as u32).to_le_bytes().to_vec();
        side.extend(&field);
        self.codec(&["a", "--threads=1", &tgt, "-o", &file], true)?;
        let n = fs::metadata(self.dir.join(&file))?.len() as usize;
        Ok(Encoded { n, file, side })
    }
    fn restore(&self, b: &[u8], sources: Option<&[Input]>, dest: Option<&Path>) -> Result<()> {
        let entries = parse(b)?;
        for (i, r) in entries.iter().enumerate() {
            if let Some(j) = r.parent {
                self.project(r.field, &format!("d{j}.jpg"))?;
            }
            let blob = format!("in{i}.pja");
            self.write(&blob, r.payload)?;
            let out = format!("d{i}.jpg");
            self.codec(&["x", "--threads=1", &blob, "-o", &out], r.parent.is_some())?;
            let data = self.read(&out)?;
            ensure(
                data.len() == r.size && sha(&data)? == r.digest,
                "restored digest mismatch",
            )?;
            if let Some(items) = sources {
                let j = items
                    .iter()
                    .position(|v| v.name == r.name)
                    .ok_or_else(|| Error::other("member mismatch"))?;
                ensure(
                    data == self.read(&format!("s{j}.jpg"))?,
                    "restored bytes differ",
                )?;
            }
        }
        if let Some(dest) = dest {
            fs::create_dir(dest)?;
            for (i, r) in entries.iter().enumerate() {
                save(&dest.join(r.name), &self.read(&format!("d{i}.jpg"))?)?;
            }
        }
        Ok(())
    }
    fn candidate(&self, paths: &[PathBuf], op: &str) -> Result<Vec<u8>> {
        let n = paths.len();
        let independent = op == "pack";
        ensure(
            if independent {
                (1..=100).contains(&n)
            } else {
                (2..=6).contains(&n)
            },
            HELP,
        )?;

        let python = env::var_os("RPJA_PYTHON")
            .map(PathBuf::from)
            .unwrap_or_else(|| self.home.join("tools/py/python.exe"));
        if !independent {
            ensure(
                python.is_absolute() && python.is_file(),
                "Run scripts/vision.ps1 or set RPJA_PYTHON to a compatible Python executable's full path",
            )?;
            self.exec(&python, &["-c", "import cv2, numpy"], false)?;
            ensure(
                self.home.join("tools/projector.exe").is_file()
                    && self.home.join("scripts/align.py").is_file(),
                "missing album tools",
            )?;
        }
        let mut inputs = vec![];
        let mut total = 0usize;
        let mut seen = HashSet::new();
        for (i, path) in paths.iter().enumerate() {
            let name = path
                .file_name()
                .and_then(|n| n.to_str())
                .unwrap_or("")
                .to_owned();
            ensure(
                name_ok(&name) && seen.insert(name.to_uppercase()),
                "use unique, safe JPEG basenames",
            )?;
            let bytes = read(path, MAX_FILE)?;
            total += bytes.len();
            ensure(
                total <= LIMIT && bytes.starts_with(&[255, 216]),
                "expected JPEGs totalling at most 512 MiB",
            )?;
            let src = format!("s{i}.jpg");
            self.write(&src, &bytes)?;
            let file = format!("s{i}.pja");
            eprintln!("Encoding {} of {n}", i + 1);
            self.codec(&["a", "--threads=1", &src, "-o", &file], false)?;
            let len = fs::metadata(self.dir.join(&file))?.len() as usize;
            inputs.push(Input {
                name,
                size: bytes.len(),
                digest: sha(&bytes)?,
                solo: Encoded {
                    file,
                    n: len,
                    side: vec![],
                },
            });
        }
        let mut edges = vec![vec![None; n]; n];
        let order = if independent {
            (0..n).map(|i| (i, None)).collect()
        } else {
            let steps: &[&str] = if op == "search" {
                &["296", "320", "-96"]
            } else {
                &["320"]
            };
            let mut valid = 0;
            for i in 0..n {
                for j in 0..n {
                    if i == j {
                        continue;
                    }
                    for step in steps {
                        eprintln!("Testing reference {} for {} (grid {step})", j + 1, i + 1);
                        match self.fit(i, j, step, &python) {
                            Ok(e) => {
                                valid += 1;
                                if e.cost() < edges[i][j].as_ref().unwrap_or(&inputs[i].solo).cost()
                                {
                                    edges[i][j] = Some(e)
                                }
                            }
                            Err(e) => eprintln!("Skipping unavailable candidate ({e})"),
                        }
                    }
                }
            }
            if valid == 0 {
                eprintln!("No compatible field. Using independent members.")
            }
            plan(&inputs, &edges)
        };
        let mut data = if self.biased { BIASED } else { MAGIC }.to_vec();
        data.extend((n as u32).to_le_bytes());
        let mut count = 0;
        for (i, par) in &order {
            let m = &inputs[*i];
            let enc = par.and_then(|j| edges[*i][j].as_ref()).unwrap_or(&m.solo);
            let idx = par.and_then(|j| order.iter().position(|(k, _)| *k == j));
            if idx.is_some() {
                count += 1;
            }
            append(&mut data, m, idx, enc, &self.read(&enc.file)?)?;
        }
        data.extend(sha(&data)?);
        eprintln!("Restoring and checking every byte before saving");
        self.restore(&data, Some(&inputs), None)?;

        println!(
            "Verified {n} JPEGs with {count} references. {total} -> {} bytes ({:.3}% saved)",
            data.len(),
            100. * (1. - data.len() as f64 / total as f64)
        );
        Ok(data)
    }
}
fn pack(out: &Path, paths: &[PathBuf], op: &str, option: &str) -> Result<()> {
    ensure(!out.try_exists()?, "output exists")?;
    let mut winner = Work::new(option == "--bias")?.candidate(paths, op)?;
    if option == "--best" {
        let alternate = Work::new(true)?.candidate(paths, op)?;
        let one = parse(&winner)?;
        let two = parse(&alternate)?;
        ensure(
            one.len() == two.len()
                && one.iter().all(|x| {
                    two.iter()
                        .any(|y| x.name == y.name && x.digest == y.digest && x.size == y.size)
                }),
            "source files changed while comparing models",
        )?;
        if alternate.len() < winner.len() {
            winner = alternate;
        }
    }
    save(out, &winner)?;
    ensure(
        read(out, LIMIT)? == winner,
        "archive write verification failed",
    )?;
    println!(
        "Saved {} bytes with model {}",
        winner.len(),
        if &winner[..8] == BIASED { 40 } else { 9 }
    );
    Ok(())
}
fn run() -> Result<()> {
    let args: Vec<_> = env::args_os().skip(1).collect();
    let option = match args.first().and_then(|v| v.to_str()) {
        Some("--bias") => "--bias",
        Some("--best") => "--best",
        _ => "",
    };
    let args = &args[usize::from(!option.is_empty())..];
    let op = args.first().and_then(|v| v.to_str()).unwrap_or("--help");
    if ["--help", "-h", "help", "--version"].contains(&op) {
        println!("{HELP}");
        return Ok(());
    }
    ensure(
        args.len() >= 2 && (option.is_empty() || ["pack", "album", "search"].contains(&op)),
        HELP,
    )?;
    let path = Path::new(&args[1]);
    match op {
        "pack" | "album" | "search" => pack(
            path,
            &args[2..].iter().map(PathBuf::from).collect::<Vec<_>>(),
            op,
            option,
        ),
        "list" if args.len() == 2 => {
            let data = read(path, LIMIT)?;
            let entries = parse(&data)?;
            println!("Model {}", if data.starts_with(BIASED) { 40 } else { 9 });
            for (i, m) in entries.iter().enumerate() {
                println!(
                    "{}  {}  {} bytes  {} stored  parent {}",
                    i + 1,
                    m.name,
                    m.size,
                    m.payload.len() + m.field.len() + if m.parent.is_some() { 4 } else { 0 },
                    m.parent.map_or("-".to_owned(), |j| (j + 1).to_string())
                );
            }
            Ok(())
        }
        "verify" | "unpack" if args.len() == (if op == "verify" { 2 } else { 3 }) => {
            let data = read(path, LIMIT)?;
            let dest = args.get(2).map(Path::new);
            if let Some(d) = dest {
                ensure(!d.try_exists()?, "choose a new output directory")?;
            }
            Work::new(data.starts_with(BIASED))?.restore(&data, None, dest)?;
            println!("All decoded JPEG sizes and SHA-256 digests match.");
            Ok(())
        }
        _ => Err(Error::other(HELP)),
    }
}
fn main() {
    if let Err(e) = run() {
        eprintln!("RPJA error: {e}");
        std::process::exit(1)
    }
}
#[cfg(test)]
mod tests;
