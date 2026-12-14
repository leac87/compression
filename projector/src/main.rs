use lepton_jpeg::{EnabledFeatures, Mode, SingleThreadPool, decode_lepton, encode_lepton_verify};
use std::io::{Cursor, Write};
use std::{env, fs};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let args: Vec<_> = env::args().collect();
    if !(4..=7).contains(&args.len()) {
        return Err(
            "album-test encode|decode|mask INPUT OUTPUT [MODE [REFERENCE.jpg [EARLIER.jpg]]]"
                .into(),
        );
    }
    let mut f = EnabledFeatures::compat_lepton_vector_write();
    f.max_partitions = 1;
    f.max_processor_threads = 1;
    let mode = match args.get(4).map(String::as_str).unwrap_or("stock") {
        "stock" => Mode::Stock,
        "sign" => Mode::Sign,
        "cross" => Mode::Cross,
        "blind" => Mode::Blind,
        "reverse" => Mode::Reverse,
        "coordinate" => Mode::Coordinate,
        "majority" => Mode::Majority,
        "adaptive" => Mode::Adaptive,
        "reverseAdaptive" => Mode::ReverseAdaptive,
        "permute" => Mode::Permute,
        "consensus" => Mode::Cross,
        "motion" => Mode::Cross,
        "mesh" => Mode::Cross,
        "meshAdaptive" => Mode::Adaptive,
        "meshPermute" => Mode::Permute,
        "strong" => Mode::Strong,
        "direct" | "meshStrong" => Mode::Aligned,
        "meshShuffle" => Mode::Shuffle,
        _ => return Err("unknown model".into()),
    };
    let prev = args.get(5).map(fs::read).transpose()?;
    let data = fs::read(&args[2])?;
    let mut input = data.as_slice();
    let mut out = Vec::new();
    if matches!(args[1].as_str(), "field" | "project" | "profile") {
        let base = prev.as_deref().ok_or("missing base")?;
        let buf = if args[1] == "profile" {
            f.sign_profile(input, base, &fs::read(args.get(6).ok_or("missing map")?)?)?
        } else if args[1] == "field" {
            f.mesh_field(
                input,
                base,
                &fs::read(args.get(6).ok_or("missing geometry")?)?,
            )?
        } else {
            f.forecast(base, input, mode == Mode::Shuffle)?
        };
        let mut file = fs::OpenOptions::new()
            .create_new(true)
            .write(true)
            .open(&args[3])?;
        file.write_all(&buf)?;
        return Ok(());
    }
    let mesh = args.get(4).is_some_and(|s| s.starts_with("mesh"));
    if mesh || args.get(4).is_some_and(|s| s == "motion") {
        let base = prev.as_deref().ok_or("missing previous")?;
        if args[1] == "encode" {
            let side = if mesh {
                let map = fs::read(args.get(6).ok_or("missing grid")?)?;
                let side = f.mesh_field(input, base, &map)?;
                f.condition_mesh(base, &side, mode)?;
                side
            } else {
                let side = f.motion_field(input, base)?;
                f.condition_motion(base, &side)?;
                side
            };
            out.extend_from_slice(&u32::try_from(side.len())?.to_le_bytes());
            out.extend_from_slice(&side);
        } else if args[1] == "decode" {
            let n = u32::from_le_bytes(input.get(..4).ok_or("missing field length")?.try_into()?)
                as usize;
            if n > 1_000_000 || n + 4 >= input.len() {
                return Err("invalid motion field length".into());
            }
            if mesh {
                f.condition_mesh(base, &input[4..4 + n], mode)?;
            } else {
                f.condition_motion(base, &input[4..4 + n])?;
            }
            input = &input[4 + n..];
        } else {
            return Err("expected encode or decode".into());
        }
    } else if args.get(4).is_some_and(|s| s == "consensus") {
        f.condition_pair(
            prev.as_deref().ok_or("missing previous")?,
            &fs::read(args.get(6).ok_or("missing earlier")?)?,
        )?;
    } else {
        f.condition(mode, prev.as_deref())?;
    }
    let pool = SingleThreadPool {};
    match args[1].as_str() {
        "encode" => out.extend(encode_lepton_verify(input, &f, &pool)?.0),
        "decode" => {
            decode_lepton(&mut Cursor::new(input), &mut out, &f, &pool)?;
        }
        "mask" => out = lepton_jpeg::significance_mask(input, &f)?,
        _ => return Err("unknown operation".into()),
    }
    let mut file = fs::OpenOptions::new()
        .create_new(true)
        .write(true)
        .open(&args[3])?;
    file.write_all(&out)?;
    Ok(())
}
