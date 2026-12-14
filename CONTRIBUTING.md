# Reproducing and contributing

Leandro Cota initiated the project with OpenAI Codex. Independent replication and substantive corrections are welcome. To discuss a technical result, open an issue with the repository version, the exact command, platform and expected versus actual behavior. Share public or synthetic test vectors only. Avoid personal photos, filenames, EXIF, hashes tied to private inputs and detailed local paths.

## Useful independent checks

1. Run the [public archive checks](REPRODUCING.md) on another Windows x64 system. Report whether encoder and decoder agree on the archive and restored JPEG digests. Include any differences in compiler versions.
2. Use the [camera protocol](study/README.md) on a different source population. Report the sample definition, exclusions, independent bytes, both directions including side costs, losses and the full denominator. Aggregate counts by device or date only when those details can be released safely.
3. Test an alternative mechanism with the same input gates, capacity and byte accounting. Separate development decisions from withheld results. An unexpected loss is valuable evidence.
4. Look for a prior reduction of absolute DCT spatial cost to the sign product on an odd-span rectangle, with the same activation or noncancellation rule. Please include a page or source locator. Earlier scalar and adjacent-parity identities are credited in the literature notes.

A proposed change to any coding probability, rounding convention, map reader or state reset can change the bitstream. Give incompatible streams a distinct identifier and preserve a decoder for old files. Check independent and dependent members, exact metadata recovery, the synthetic vectors and at least one public group. The proof project has its own [check instructions](proofs/README.md).

The original code and formal proofs are available under MIT. Contributions should retain upstream notices and identify the origin and terms of any new third-party material. For a commercial collaboration or an independent research partnership, open a discussion through [the project issues](https://github.com/leac87/compression/issues). Please keep proprietary implementation details and confidential data out of public discussions.
