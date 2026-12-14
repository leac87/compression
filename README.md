# Reversible JPEG recompression

**A project initiated by Leandro Cota ([@leac87](https://github.com/leac87)).** OpenAI Codex assisted with research, programming, formalization, experiments and writing. Original contributions are available under [MIT](LICENSE). Existing works keep their own licenses.

[Download the Windows x64 client](downloads/rpja-0.9.0-client-win64.zip) · [Quick start](USAGE.md) · [Research package](downloads/rpja-0.9.0-experiments-win64.zip) · [Reproduction](REPRODUCING.md)

Pack and restore JPEGs in fresh processes. The independent client has no runtime installation requirement. Reference selection is optional. Use copies, trusted inputs and a new destination. Keep originals and the matching reader.

## When does a spatial vote reduce to a sign product?

An absolute-cost test for one JPEG coefficient looks like a very different predictor from a product of three coefficient signs. On a precisely defined three-term prefix the two agree whenever the spatial test is active. The activation rule is a strict quadrilateral inequality. An associated slope test uses a nonstrict triangle inequality.

* [Read the derivation and the limits of this result](proofs/SignBridge.md)
* [Review the Lean 4 proofs and run the checks](proofs/README.md)
* [Inspect the signed table check](proofs/basis-check.mjs) and [the integer basis](src/basis.h)
* [Read the evaluation plan](study/PLAN.md)

Prior work includes [ADCTC, Figure 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3), which used the adjacent sign product in 2008. This project makes no claim to first use of parity in transform coding. The formal results describe fixed features and forecasts. The practical effects require measuring real byte streams separately.

The full manuscript and aggregate library measurements are in preparation. For the earlier fixed-feature problem, see [the mathematical supplement](theory/notes/Checks.md). For prior work, see [the review](literature/related-work.md). Please [open an issue](https://github.com/leac87/compression/issues) to discuss replication, priority, attribution or a commercial collaboration. Avoid posting private photographs or metadata.
