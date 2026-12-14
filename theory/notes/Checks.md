# Scope and reproduction of the earlier mathematical work

The main paper studies a JPEG predictor. This supplement records the separate fixed-label problem that motivated the search for sign interactions. See [the inequalities](Budget.md), [three signs and one label bit](OneBit.md), [the privacy corollary](Privacy.md), [the packet study](Packets.md) and [related work](Priority.md). The remaining open budgets are explicit. No single theorem in this directory promises a smaller photographic archive.

## Two numerical checks

Work from the theory directory with Python 3.10 or newer and assertions enabled.

```sh
python budget-lab/src/check.py
python src/alternate.py
python src/tight.py
```

The [first verifier](../budget-lab/src/check.py) uses a rational series enclosure of the logarithm. The [second](../src/alternate.py) constructs the 48 symmetries from the sign cube, projects the input laws again and checks relaxations, supports and the local thresholds using [independent logarithm code](../src/precision.py). It extracts 72 binary logarithm digits by repeated squaring. The fixed-point mantissa rounds down at each step. The log base two derivative on the normalized interval is below 1.5. Initial error costs under 1.5 units in the final fixed-point scale, later errors under 1.5 units after geometric weighting and the tail at most one unit. The enclosure allows five units. Both checks use the same mathematical reductions and input certificates.

The [second replay](../results/alternate.json) includes 6,767 positive leaves, 938 unrestricted negative leaves and 182 deterministic negative leaves. The [tight calculation](../results/tight.json) evaluates specific endpoint expressions at higher precision, conditional on the ordinary local arguments. Six deliberately damaged variants must fail. The subdivision bounds alone resolve about eight decimal places. The full proof of sharpness combines these certificates with the analytic arguments. It has not been completely formalized.

## Lean boundary

Use Lean 4.36.0 and the exact mathlib revision in the Lake manifest. The commands below are for PowerShell 7 from the theory directory.

```powershell
lean -s65536 -o formal/Reversal.olean --root=formal formal/Reversal.lean
Set-Location budget-lab/formal
lake exe cache get
lake build Endpoint
lake env lean Audit.lean
lake env lean --root=../../formal -o ../../formal/Hidden.olean ../../formal/Hidden.lean
```

The verified graph includes [the unrestricted comparison](../budget-lab/formal/PhotoInfo/Exact.lean), [budget lemmas](../budget-lab/formal/Budget.lean), [endpoint ingredients](../budget-lab/formal/Endpoint.lean), [a noisy privacy bound and attainment](../formal/Hidden.lean) and [a finite packet reversal](../formal/Reversal.lean). The support classification and its equality cases, the entire one-bit optimization and the interpretation of the finite certificate trees still require ordinary reasoning. The saved local replays for [the main comparison](../budget-lab/results/kernels.json), [privacy](../results/hidden-kernels.json) and [packet reversal](../results/kernels.json) used the toolchains in the ledgers. The [replay script](../budget-lab/formal/replay.ps1) checks a trusted Lean export under six executables. Multiple checkers of one proof provide implementation diversity.

## Historical experiment

The [40 public images](../budget-lab/notes/Credits.md) supplied selected sign streams. Individual XY files are public-source derivatives with the attribution and license listed there. No personal-library inputs were used for these records. The packet benchmark is a different problem with an already available reference. The matched ideal-length search came within a byte of the exact optimum. From this directory the following reruns replace their own output tables, so use a working copy. They require Node 22 or newer and PowerShell 7 in addition to Python.

```sh
python src/ideal.py
node src/witness.mjs
pwsh -File src/Packets.ps1
node src/head-to-head.mjs
```

The earlier search examined technical papers, public patent publications, related software and metadata. [Query variants](../results/searches.json) and [screening totals](../results/screening.json) document its extent. A metadata match is a lead. The numerical checks and searches were produced with AI assistance and are not independent external review. For the subsequent engineering search see the [claim chart](../../literature/related-work.md).
