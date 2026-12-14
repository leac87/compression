# SignBridge proof release

Read [the mathematical note](SignBridge.md) for the statement, short derivation, implementation correspondence and limits. The entry point [VoteRectangle.lean](VoteRectangle.lean) imports the proof graph. [VoteAudit.lean](VoteAudit.lean) checks dependencies of 56 named results.

## Reproduction

The Lean toolchain is 4.36.0, with mathlib fixed at commit fc4f59e577feb1a4956671bc04ac18aaaf8cd842. This directory is independent of the earlier PhotoInfo project. The only external Lean dependency declared in [lakefile.toml](lakefile.toml) is mathlib. For a new Lake environment with the standard Lean toolchain manager installed, run in this directory.

    lake exe cache get
    lake build VoteAudit
    lake env lean VoteAudit.lean

For an offline replay with an existing compiled mathlib at the pinned revision, [check.ps1](check.ps1) takes the directory containing the compiled Lake packages and the Lean binary directory. With PowerShell 7 use the installed package and binary directories.

    pwsh -NoProfile -File ./check.ps1 -Packages /path/to/project/.lake/packages -Bin /path/to/lean/bin

This route builds each proof in dependency order into a separate build directory. Each module is checked with warnings promoted to errors. The script checks the count and contents of the axiom reports and writes build/axioms.txt. The permitted dependencies are propext, Classical.choice and Quot.sound. The finite table obligations use decide +kernel. No native_decide, proof holes or additional axioms are required.

The Lean files contain all integers needed for the four concrete slices. To compare those integers to the separate C input table and check every odd-span interior rectangle, use Node.js without packages.

    node basis-check.mjs ../src/basis.h

The script reads the integer initializer and compares the entire regenerated VoteTable.lean source against the release. By default it writes nothing. The optional flag --emit replaces VoteTable.lean with a regenerated copy. The source basis file in this run had SHA-256 aa0307a365c2595b4f45f9abb8db7454de2232c12d064b081fc49b3cfb40dc5c. A different newline encoding changes this hash without changing the integers. The verifier checks 32,768 one-axis reflection identities and 36,864 rectangle cells across four planes. All arithmetic in these checks uses exact representable integers. Absolute basis entries are at most 512, so even the four-entry products are at most $2^{36}$.

## Map of the results

| Source | What the file establishes |
|---|---|
| [VoteLoss](VoteLoss.lean) | Scalar log loss, odds shifts, strict divergence, finite improving shift even for all-win or all-loss cells |
| [VotePool](VotePool.lean) | Exact slack in the pooled Jensen bound, equality conditions, sharp lower guarantee, and a necessary and sufficient improvement test |
| [VoteSigns](VoteSigns.lean) | Alignment and abstention, arbitrary finite families of ternary directions, and a perturbation penalty in log-odds units |
| [VoteCube](VoteCube.lean) | Three-sign expansion, residual characterization, singleton control, exact odd four-weight model and alignment of the ideal cubic coefficient |
| [VoteSpatial](VoteSpatial.lean) | Exact integer half difference, sign of the cheaper candidate, the reflection theorem, sign-independent strengths, product/control support, pooled-vote reversal and rounding defect |
| [VoteTable](VoteTable.lean) | Four literal 64-cell slices, their reflection permutations and the three unit-amplitude totals per slice |
| [VoteBridge](VoteBridge.lean) | Physical and stored signs, exact unit matches, collapse of the feature family at fixed magnitudes, and the detector improvement test |
| [VoteOrbit](VoteOrbit.lean) | Four-term absolute-cost identity and integer derivative reduction |
| [VoteGeometry](VoteGeometry.lean) | Orbit sum with multiplicity, nonnegative-product reduction, exact quadrilateral and triangle activation criteria |
| [VoteRectangle](VoteRectangle.lean) | Gated products, four-slice coherence, both frozen log-loss tests, and examples separating their activation sets |

## Source correspondence

* The product in ../src/relation.h reads the signs at padded offsets $-j,-k,-j-k$. For modes 2 and 8, ../scripts/match.mjs uses ../src/signed-v1.h. Mode 8 changes just the product to the first sign when all three operands are nonzero. The matched support equality is in VoteSpatial.matched_support under the SignBridge.Spatial namespace.
* The position numbers 9, 10, 17 and 18 are natural row-major positions. In the predictor's padded 16-wide history their differences from 18 are 17, 16 and 1. The observation order is the codec's interior zigzag. Other prior nonzero positions must be absent from the field for this slice theorem. A later coefficient does not contribute.
* The spatial arrays in ../src/spatial.h use physical signs. Their stored signs in phase_set have the opposite convention. For negative flags b, the functions stored and physical in VoteBridge.lean make this conversion explicit. The integer multiplier passed to the margin is the known, clipped magnitude of the target. For the derivative score it is one. The norm used for binning still includes the actual target amplitude.
* For fixed amplitudes, the bin addresses computed from absolute strengths are invariant to the three input signs. The theorem compares features at fixed keys and fixed weights. The header's online updates, arithmetic coder, other predictors and prior selection are outside this formalization. In particular, the transformed spatial vote can equal a product even in a mode with the explicit product disabled. Its adaptive weight need not match that of the explicit product.
* The generator ../scripts/basis.mjs uses cosine samples or first differences along each axis. For a cosine axis the reflection is $i\mapsto7-i$. For a difference axis it is $i\mapsto(6-i)\bmod8$, with the zero endpoint at 7 fixed. The executable table check uses only the resulting integers and tests these identities directly. It makes no assumption about bit-exact evaluation of transcendental functions on other hosts.

## Full catalogue of odd-span rectangles

The [generator and checker](catalogue.py) reads the [shipped integer table](../src/basis.h) and enumerates the 12 ordered endpoint choices with increasing coordinates and odd span on each axis. The target is the upper endpoint on both axes in frequency coordinates. Each of the 144 rectangles has four instantiations. After building VoteAudit, run this from the proofs directory with Python 3.12.

```sh
lake env python catalogue.py
```

The command regenerates the sources in a temporary directory, checks byte identity with the distributed Lean modules, invokes Lean 4.36.0 on each and checks every declaration's axioms against the [record](catalogue/record.json). For developers changing the table, the --write flag replaces these generated files. Each module is independently readable in a Lake environment.

* [Mixed differences](catalogue/Plane0.lean)
* [Horizontal differences](catalogue/Plane1.lean)
* [Vertical differences](catalogue/Plane2.lean)
* [Cosine synthesis](catalogue/Plane3.lean)

Each column is a natural number with 64 eleven-bit digits, least significant first. Subtracting 512 from a digit gives its signed integer value. The generator checks that decoding returns the input column exactly. For each set of four columns, Lean checks both reflection identities and sign coherence at all 64 cells by kernel reduction. The generic rectangle theorem then proves both activation rules for every choice of nonnegative integer amplitudes and every assignment of the three signs. The 576 instance names give the plane and four frequency endpoints. These declarations have a separate Lean kernel check. The six replay records for the core proof do not include this later catalogue.

The full catalogue and the direct [C differential test](../tests/rectangle.c) have complementary scopes. Lean proves statements about integer literals, while the C harness runs the released accumulator and vote functions on finitely many inputs. Neither verifies the parser that connects the C source with the literals.

## Verification boundary

The core development checks the four concrete slices used in the sign-event study. The catalogue additionally checks all 144 odd-span rectangles in each plane. Reading the table and establishing enumeration coverage use Python and an independent Node.js pass. Neither full C equivalence nor C undefined behavior is formalized.

On a three-term prefix with absolute magnitudes at most 16,383, a single contribution is at most $16{,}383\cdot512=8{,}388{,}096$. A candidate field entry has magnitude at most four times that quantity. The running unhalved margin is bounded by $2\cdot64\cdot8{,}388{,}096=1{,}073{,}676{,}288$, using the scalar half-difference bound. The derivative accumulator has magnitude at most $64\cdot512=32{,}768$. These estimates fit signed 32-bit integers for those operations. The source's scaled numerator uses 64-bit arithmetic. This is a manual range check for the stated slice. It does not certify memory layout, casts, input validation, normalization tables or all codec executions.

The results are finite statements about features and ideal log loss. Any numerical extraction from actual images, generalization to new files, adaptive training gain and byte-exact size comparisons require their own evidence.
