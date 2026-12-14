# RPJA · Reversible JPEG recompression

Read [**When JPEG sign predictors agree** (PDF on Google Drive)](https://drive.google.com/file/d/1epUKCPnfUpGWA16gOMnI6XqexXQkqSae/view?usp=drivesdk) for the mathematics and compression results behind RPJA.

**Initiated by [Leandro Cota](https://github.com/leac87)** · Research release 0.9.1 · 13 December 2026

[PDF on GitHub](paper/when-jpeg-sign-predictors-agree.pdf) · [LaTeX source](paper/when-jpeg-sign-predictors-agree.tex) · [Reading edition](paper/README.md) · [Download for Windows x64](https://github.com/leac87/compression/raw/refs/tags/v0.9.1/downloads/rpja-0.9.1-client-win64.zip) · [Instructions](USAGE.md) · [Lean proofs](proofs/README.md) · [Replication](REPRODUCING.md)

RPJA compresses existing JPEG files and verifies that they restore **byte for byte**, including their metadata. It builds on [PJA 0.9.16](https://github.com/YadeWira/PJA/tree/f73091dd138ad446ab3b0b1d9b14e93975505d6e). It learns to predict the signs of transform coefficients from the part of the image the decoder already knows. On related photographs it can also use another decoded member, when the savings pay for alignment and the extra data.

## Try it on copies

Extract the [entire client ZIP](downloads/rpja-0.9.1-client-win64.zip). In PowerShell in that folder, supply the paths to your JPEGs. The independent commands work offline without Python or a model download.

```powershell
.\rpja.exe --best pack photos.rpa first.jpg second.jpg
.\rpja.exe list photos.rpa
.\rpja.exe verify photos.rpa
.\rpja.exe unpack photos.rpa restored
```

For two to six related photos, the optional [registration setup](scripts/vision.ps1) downloads portable Python and vision packages. Use PowerShell 7. The search command can take minutes. It tries both reference directions for a pair and can keep both files independent.

```powershell
./scripts/vision.ps1
.\rpja.exe --best search pair.rpa first.jpg second.jpg
.\rpja.exe unpack pair.rpa restored-pair
```

On the two public T01 JPEGs (6.05 MB combined), the median one-thread encoding time was 12.03 seconds for M9 and 2.50 seconds for stock PJA. These [measurements](timings/serial.json) exclude registration and wrapper handling.

The default model is M9. The **--best** option tries M9 and the bias-corrected M40, verifies each complete archive and keeps the smaller one. Both readers are included. Decoding needs no vision packages. See the [format](FORMAT.md) and [checksums](downloads/SHA256SUMS).

**Keep the original files, a separate backup and this reader.** This is unsigned experimental Windows software for trusted inputs. Outputs require new paths. The archive is unencrypted. Some JPEGs may fail or get larger. HEIC, videos and general files are outside this codec. See [safety and limitations](SECURITY.md).

## What we measured

Each percentage uses total bytes in the named baseline. The two pair comparisons include the complete index and every selected field on the reference side. Independent-file results count complete codec files without RPJA framing.

| Question | Sample | Baseline | Reduction |
| --- | ---: | --- | ---: |
| How much did M9 save from the existing JPEGs? | 608 JPEGs | Original JPEG files | **26.659%** |
| How much of that improved on the underlying compressor? | Same 608 | Stock PJA | **1.693%** |
| How did M9 compare with reversible JPEG XL? | 128 of 608 | JPEG XL 0.13.0, effort 9 | **8.525%** |
| How much did M40 add in a secondary test? | 480 outside the 128 | M9 | **0.480%** |
| What did a second image add? | 39 native pairs | M9, independently framed | **0.696%** |
| What did a second image add on rapid captures? | 200 rendered pairs | M9, independently framed | **1.612%** |

These comparisons overlap. Their percentages cannot be added. The native files came from one private library, with 598 of 608 sharing a camera model string. Capture metadata does not establish whether the camera was handheld. The rapid sample comprised 400 **new JPEG renderings** from HEIC stills. Byte fidelity and rates there refer only to the resulting JPEG files. No private images or individual records are distributed.

M9 reduced all 608 native payloads relative to PJA. On the separate 480-file follow-up, M40 saved 2.170% relative to PJA. The bias correction transferred weakly to the public evaluation albums, where it saved 0.0077% against M9 and lost on 6 of 13 groups. On the same 39 native pairs, **--best search** saved 0.480% over the fixed M9 pair policy. With neutral filenames, those 78 JPEGs went from 139,479,245 bytes to 101,735,202 bytes, **27.061% smaller**. This exploratory test combines sign bias and a wider search for reference fields. Both reader versions recovered all 478 members from the 239 selected M9 archives. The separate search also restored every input.

* [Primary plan](study/PLAN.md), [follow-up design](study/FOLLOWUP.md) and [local study protocol](study/README.md)
* [Aggregates with day-resampled intervals](study/aggregate.json), [reader audit](study/audit.json), [client search](study/search.json) and [independent sign counts](study/signs.json)
* [Public results for 46 JPEGs](results/public_summary.json), [source manifest](results/sources.json), [timing trials](timings/serial.json) and [research binaries](downloads/rpja-0.9.1-experiments-win64.zip)

## What the mathematics establishes

Suppose three earlier nonzero terms and the target form a frequency rectangle with odd spans. Under the stated reflection and sign conditions, each spatial score either abstains or agrees with the product of the three stored signs. Magnitudes decide activation through a quadrilateral or triangle test. An experiment that removes explicit products but leaves the spatial features can therefore retain the same evidence.

The [Lean development](proofs/README.md) and [short derivation](proofs/SignBridge.md) specify the hypotheses. The [checked catalogue](proofs/README.md#full-catalogue-of-odd-span-rectangles) covers all 144 rectangles in each of four integer planes. The [C test](tests/rectangle.c) checks the implemented scores separately. An independent public-image probe found 5,516,167 matching active votes on 730,147 qualifying events. The sign product itself predicted the actual sign only 51.46% of the time on that slice. A literal spatial weighting of isolated rectangles lost to a simpler control. These results limit how much of the compression improvement can be attributed to the theorem.

The adjacent sign product has a direct [2008 precedent in ADCTC, Figure 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3). The main contribution proposed here is the activation and noncancellation result for these integer fields, together with its implementation tests and controlled comparisons. The review establishes neither worldwide priority nor a universal compression ranking.

* [Prior art](literature/related-work.md), [geometry](literature/room/room.md), [bias](literature/bias.md), [technical patent comparisons](literature/patents.md) and [search ledger](literature/search-ledger.md)
* [Earlier fixed-feature budget work](theory/notes/Checks.md), including separately checked rational certificates and remaining open questions
* [Build, verify and reproduce](REPRODUCING.md) · [Report a correction or replicate the study](CONTRIBUTING.md)

## Credit, citation and partnerships

Leandro Cota initiated this project. OpenAI Codex assisted with literature review, software development, formalization, experimental work and writing. This is an unrefereed research preprint.

> Cota, Leandro (2026). *When JPEG sign predictors agree*. RPJA research release 0.9.1. [Paper and replication materials](https://github.com/leac87/compression/tree/v0.9.1).

See [CITATION.cff](CITATION.cff). Original code, proofs and documentation are released under the [MIT License](LICENSE). [Third-party licenses and notices](THIRD_PARTY.md) remain in effect. Commercial use of the MIT material is welcome. For a commercial partnership, integration or joint evaluation, please [open a discussion with Leandro via a GitHub issue](https://github.com/leac87/compression/issues/new) without posting private information.
