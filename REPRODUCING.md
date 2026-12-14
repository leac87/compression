# Reproducing RPJA

The [Windows client instructions](USAGE.md) cover ordinary use. This guide is for reproducing the experiments. Use the release with the paper. Public photos and additional Python packages are separate from the code. No private study records are needed for the public benchmarks or proofs.

## Offline checks

Use Windows x64, PowerShell 7, Python 3.12 and Node.js 22 or newer. The tests used Node.js 26.15.0. From a fresh repository checkout, install the local experimental executables and run these offline checks.

```powershell
./scripts/install.ps1 -Experiments
python scripts/verify_download.py downloads
python scripts/verify_results.py
python tests/smoke.py --node
node proofs/basis-check.mjs src/basis.h
node literature/verify.mjs
node literature/stencil-audit.mjs
node literature/seam-audit.mjs .
node scripts/calibration.mjs
python theory/budget-lab/src/check.py
python theory/src/alternate.py
python theory/src/tight.py
```

The synthetic fixture has a baseline and a progressive JPEG with a comment segment. Both readers must restore all bytes, preserve Unicode basenames and reject a changed archive. With [the registration packages](scripts/vision.ps1) installed, add --album to the smoke command. The compiler-level tests cover the reference graph optimizer, container truncation, invalid references, names and a known SHA-256 vector.

The results check recomputes the public tables from individual public ledgers. It also checks accounting across the private aggregate, sign totals, secondary splits, pair and archive counts, timing medians and proof records. It cannot recreate a confidence interval without its private day records. See [the formal replay instructions](proofs/README.md) to recheck the 56 core declarations and [576 additional instances](proofs/README.md#full-catalogue-of-odd-span-rectangles).

## Test the released spatial functions separately

The [standalone C harness](tests/rectangle.c) includes the production spatial header and substitutes a small state and feature sink. It invokes the actual accumulator and voting functions. It compares the emitted directions and abstentions against the geometric inequalities for 144 odd-span rectangles, 64 amplitude tuples including clipping extremes, all eight sign assignments, four planes and both scores. On x86-64 it also exercises the AVX2 path when the processor supports it. Our run gave 589,824 checks per path, including 231,232 active margins and 184,664 active slopes. This finite test checks values before the learned combination. It does not verify entropy coding.

```powershell
gcc -std=c11 -O2 -Wall -Wextra -Werror -fsanitize=undefined -fsanitize-undefined-trap-on-error tests/rectangle.c -o check-rectangle.exe
./check-rectangle.exe
```

## Reproduce a public album

The [manifest](results/sources.json) lists 46 public JPEGs with author, license, page, URL, source SHA-256, order and saved side data. The [credits](notes/Credits.md) describe the derivatives. This example requests two public files and checks their bytes. The optional downloader deliberately spaces requests, stops on service errors and never replaces an existing file. If the current Wikimedia revision has changed, consult the linked file history and use the recorded bytes.

```powershell
python scripts/fetch_public.py public-photos --group T01 --download
node scripts/public.mjs 5,9,29,31,40 T01 public-photos
```

For all groups, fetch with --group all, then run the next commands. Registration is unnecessary for recorded-field replay. The dynamic fields used by the new album search can differ across OpenCV builds. The experiment below fixes the earlier choices. Each replay compares the full archive digest with its recorded value and checks decoded JPEG bytes. The experiment checks hashes of the archived **stream** even when a locally rebuilt executable has a different hash. For strict executable matching on one group, use the last command.

```powershell
node scripts/public.mjs 5,9,29,31,40 all public-photos
node scripts/public.mjs 34,35,36,37 pilot public-photos
node scripts/calibration.mjs public-photos
node scripts/rerun.mjs T01 9 public-photos
```

The historical ledgers in results/ record modes up to 8. Their lock files describe the original studies, including old filenames, rather than the final source tree. The current publication records are in results/public/. Historical split names predate model development. Always count T01, T04, T07 and T09 as pilots. The 28 other related files were used in earlier experiments. C01 and C02 are unrelated pairs. The six F groups are independent public phone files. Public-source geometry and per-image digests are published only for these prior public inputs.

To repeat the one-thread timing experiment, run `python scripts/speed.py public-photos` on a quiet machine with the two T01 files. The four orders place each model once in each position. Compare your medians with [the recorded trials](timings/serial.json). Exact elapsed times will differ.

## Build the manuscript

The [two-column preprint](paper/when-jpeg-sign-predictors-agree.tex) uses pdfLaTeX with TeX Live 2025. The checked-in tables, bibliography and two vector figures let you compile the source directly in the paper directory. Run pdfLaTeX three times for the cross-references. The full build below also regenerates the numerical tables, figures and expanded Markdown edition from the study records.

From the repository root, use Python 3.12 with the [typesetting dependencies](paper/requirements.txt) and put pdflatex on PATH. The TeX packages include newtx, geometry, amsmath, amsthm, booktabs, graphicx, caption, microtype, balance, titlesec, needspace and hyperref. No shell escape is required. The build fixes the document timestamp. Font packages and TeX distributions can affect pagination.

```powershell
python -m pip install -r paper/requirements.txt
python scripts/verify_results.py
python -B paper/write.py
python scripts/verify_paper.py
```

## Model map

| ID | Intervention |
|---:|---|
| 0 | Earlier conditional PJA engine, using the direct-bit behavior of the pinned upstream on an independent input |
| 1 | Single-sign predictors |
| 2 | Adds the local signed products |
| 3 | Adds pooled displacement votes |
| 4 | Partial mixed-difference experiment |
| 5 | Adds four integer spatial fields to mode 3 |
| 6 | Spatial features without the explicit local and pooled relationships |
| 8 | Replaces each mode 2 product by its first sign, retaining the same nonzero gates and contexts |
| 9 | Released model with boundary, axis and DC evidence plus updated calibration |
| 25–29 | Boundary ablations in [the implementation note](notes/SignModel.md). Binaries included for 25, 28 and 29 |
| 30 | Mode 1 plus the single adjacent-square product |
| 31 | Mode 1 plus an intercept per ADCTC Figure 4 context. Missing neighbors have the specified third state |
| 32 | Mode 2 with all products except the adjacent square changed to first signs at fixed gates |
| 33 | Diagnostic build of mode 1, generating aggregate calibration counters during single-thread encoding |
| 34 | Mode 2 plus up to nine restricted odd-span rectangle scores using the integer cosine plane |
| 35 | Mode 34 with the four basis factors replaced by one. Magnitudes, active corner masks and feature counts remain |
| 36 | Mode 9 with the same 27-context contribution as mode 31 |
| 37 | Mode 9 with matched middle-sign and product votes on collinear triples |

Modes 36 and 37 are follow-ups prompted by a result on the native subset. Mode 31 is an adaptation of an older model to PJA. No claim is made of replicating the entire ADCTC codec. Modes 34 and 35 use [the quadrilateral expression](src/rectangle.h) for evaluating an isolated rectangle within a longer prefix. Additional terms can make the full spatial field behave differently. Zero-valued scores select the zero bin and the sign product still supplies the direction. The flat-basis control evaluates the same length expression. These interventions distinguish the rectangular restriction, spatial weighting and changing the rest of the learner.

The [secondary protocol](study/FOLLOWUP.md) adds the following comparisons. M38 adds one global intercept to the earlier M9 learner. M39 adds both that global term and six conditional biases by position, magnitude, frequency or density. M40 adds the full 27-way table as well. These sign-independent updates can represent a preference for one sign even when all active odd votes average to zero. The choice was made on the first 32 of the 128 exploratory native files. Do not combine those results with the 480-file confirmation. The end-user --best command runs both M9 and M40 and chooses by measured size for that archive. The paper reports these models separately.

## Build from source

Use a separate checkout for builds. Source preparation places large, hash-pinned downloads and compilers in the local tools folder, and replaces locally built engines. The full reference build used **64-bit Windows GNU Rust 1.100.1** with its self-contained linker and MinGW binutils, Free Pascal 3.2.2 and w64devkit 2.12.0. Use the Cargo.lock in projector. The C code is compiled with wraparound and no floating contraction. The scripts assume the Windows toolchain. The client itself has no external Rust crates. Cargo only builds the projector.

```powershell
./scripts/prepare.ps1
./scripts/build.ps1 -Modes 9
./scripts/check-sign.ps1
./scripts/client.ps1 -GNU
./scripts/projector.ps1 -GNU
python tests/smoke.py --node
node literature/stencil-audit.mjs .
node literature/reflection-audit.mjs .
python scripts/distribute.py --out out
```

Running build.ps1 with only mode 9 after the full build leaves the patched test source configured for the arithmetic test. That test compiles a harness with undefined-behavior traps. Passing the harness is evidence about the covered ranges. It is not a proof of memory safety. The release mode 9 executable matched the digest of the original locked one when rebuilt in a second directory. A historical mode 2 executable differed at the binary level on rebuild. The historical and rebuilt mode 2 produced the same complete T01 archive digest. Compare stream digests before interpreting a difference as a codec change. Pinned executables are included in the experimental ZIP. The projector release removes build symbols. A stock PJA installation is incompatible with the modified payloads.

## Evidence outside the public replay

See [the library protocol](study/README.md), [the new Lean project](proofs/README.md), [the original theory and rational certificates](theory/notes/Checks.md) and [the prior-art search](literature/search-ledger.md). The public probe statistics are under [results/calibration.json](results/calibration.json). Each row stores the number of active observations, the number of aligned successes and the sum of aligned probabilities at scale 65,536. [The counter header](src/probe.h) lists every index. The calibration test scores the same observations used to compute the correction. Its bounds do not account for learning that correction at the decoder. The measured compressed lengths below each model ID use the actual causal coder.
