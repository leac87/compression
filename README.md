# Reversible JPEG recompression

**A project initiated by Leandro Cota ([@leac87](https://github.com/leac87)).** OpenAI Codex assisted with research, programming, formalization, experiments and writing. Original contributions are available under [MIT](LICENSE). Existing works keep their own licenses.

## When does a spatial vote reduce to a sign product?

An absolute-cost test for one JPEG coefficient looks like a very different predictor from a product of three coefficient signs. On a precisely defined three-term prefix the two agree whenever the spatial test is active. The activation rule is a strict quadrilateral inequality. An associated slope test uses a nonstrict triangle inequality.

* [Read the derivation and the limits of this result](proofs/SignBridge.md)
* [Review the Lean 4 proofs and run the checks](proofs/README.md)
* [Inspect the signed table check](proofs/basis-check.mjs) and [the integer basis](src/basis.h)
* [Read the evaluation plan](study/PLAN.md)

Prior work includes [ADCTC, Figure 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3), which used the adjacent sign product in 2008. This project makes no claim to first use of parity in transform coding. The formal results describe fixed features and forecasts. The practical effects require measuring real byte streams separately.

This repository is being populated with the research code, manuscript, measurements and Windows client. Please [open an issue](https://github.com/leac87/compression/issues) to discuss replication, priority, attribution or a commercial collaboration. Avoid posting private photographs or metadata.
