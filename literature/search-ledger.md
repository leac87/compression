# Search ledger for the JPEG sign predictor review

**Search date in Buenos Aires** was 13 December 2026. The web requests span 23:44:08 UTC on 13 December through 00:21:50 UTC on 14 December, corresponding to 20:44–21:21 on the 13th locally. The code and publication metadata were refreshed at 00:09 UTC on the 14th. The search included older sources without a start-date restriction and separate searches targeting 2026. No publication later than the local cutoff was used. A software repository name mentioning 2027 was checked at an October 2026 commit.

The [main review](related-work.md) covers the measured model and closest technical claims. [Boundary predictors](seams.md), [the three-sign identity](reflection.md) and [patent publications](patents.md) have separate charts. The search was directed at these algorithms, rather than a comprehensive survey of JPEG alternatives.

## Query record

The machine-readable ledgers are UTF-8 JSON Lines. IDs increase in request order within each batch. Requests sharing a timestamp were grouped for concurrent execution.

| Log | Contents |
| --- | --- |
| [L01–L103](queries-001-103.jsonl) | JPEG and video sign models, software, early sign coding, recompression patents, boundaries, cross-image prediction |
| [L104–L195](queries-104-195.jsonl) | Targeted patent passages and language variants, sign retrieval, geometric symmetry, derivative prediction, source-code and mathematical checks |
| [L196–L223](queries-196-223.jsonl) | DC and residual signs, ImageDelta, second differences, logistic curvature and targeted source verification |
| [L224–L226](queries-224-226.jsonl) | Follow-up on Pascal set notation, early sign prediction and the interpretation of ADCTC Context 1 |

There are **226 web-tool request groups**, of which 136 submitted **282 distinct search strings**. The remaining 90 groups specified 45 open targets and 126 find targets, with repeats for different passages. A single request can contain several strings or reader targets. These are counts of requests and targets. They do not count distinct studies or complete full-text reads.

Each row gives the ID, UTC batch timestamp, service and response length setting. For a search row, issue each string in *search* as written, preserving operators and quotes. For an *open* or *find* row, follow the individual URL and, where present, locate its pattern or approximate web-reader line. Reader line numbers are unstable. Use page, equation, figure, section or source-line locators in the review to find the passage. A result-block count describes the web service's grouped response. A reader can merge requested pages, return only an excerpt or say that no pattern matched. Its response list need not correspond one-to-one with targets.

The logs preserve the inputs, with reader references converted to direct public URLs, and the availability of returned blocks. They omit copied result text and search rankings. Re-running a query cannot reconstruct an earlier search index. The review links the substantive positive evidence directly. The scripts below support stronger checks where a public file or source revision could be pinned.

## How sources were selected

A source received greatest weight if it provided an explicit equation, pseudocode, actual codec branch or description tied to the sign event. Search results suggested terminology and older citations. A headline, abstract or family member alone was insufficient to infer an exact match. For each promising item the comparison distinguished the following.

1. Determine whether a neighbor is a spatial pixel, a frequency in the same transform block, a corresponding subband in another block, a different component or a separate file.
2. Identify what the decoder already knows. A Huffman category, an absolute magnitude, a complete transform block and a partial set of signed interiors convey different information.
3. Compare a sufficient statistic up to relabeling. A parity class, an arbitrary tuple context, an energy comparison, a normalized gap and an adaptive logit are different levels of a prediction system.
4. Check the recovery target. Coefficient fidelity, visually comparable reconstructions and byte restoration of the source JPEG including ancillary data require different tests.
5. Separate a coding technique's disclosure from the researcher's priority claim. Background descriptions in patents can refer to even earlier proposals. Multiple publications in one family share evidence.

### Routes to the nearest matches

| Search groups | Lead and follow-up |
| --- | --- |
| L01–L12, L15–L17, L23–L25, L29–L31, L39, L42–L57, L77–L79 | From the JPEG logistic-mixing study to its ADCTC citation. Check both copies of Fig. 4 and compare the first context against the product truth table. Source checks include PJA, PAQ, packJPG, Lepton and Brunsli. |
| L13–L14, L18–L22, L32–L38, L45–L47, L52–L60, L81–L93, L104–L114, L121–L122, L125–L146, L174–L175, L193–L195, L219–L223 | Search sign maps, prior coefficient signs, products, parity, impact functions, cost differences, hypotheses, absolute values and transforms. Follow publication variants to the two-cost operation, sign contexts and gradient disclosures. |
| L26–L28, L40–L44, L94–L103, L115–L120, L123–L124, L147–L148, L167–L169, L178–L190, L199 | Sign recovery by optimization and learning, earlier spatial smoothness work and recent JPEG probability models. Compare reconstruction-based sign estimates with coding of the actual symbol. |
| L61–L66, L69–L70, L83–L88, L106–L108, L114, L158–L160, L170–L171, L192, L196–L198, L203, L206–L210 | Reflected DCT boundaries, subband projections, partial blocks, directional gradients, second differences, DC signs and pre-axis availability. Check the actual PJA kernels and PAQ update schedule. |
| L67–L68, L71–L76, L80, L135–L137, L200–L205, L222 | Cross-image methods and source implementations. Trace the Wu et al. abstract, Microsoft's image-set family, block residuals, imDedup and ImageDelta. |
| L149–L157, L161–L168, L173–L191 | Reflection characters, even and odd parity classes, higher-order sign statistics, Fourier and Walsh expansions, coefficient symmetries, equivariance, sign retrieval and parity. Cross-check the DCT sign law with JPEG transform code and the original rounded basis. |
| L208, L211–L218, L221 | Logistic mixing, adaptive curvature, diagonal precision and earlier second-order online compression algorithms. |

Search strings included English, Chinese, Japanese, Korean, Russian, German and French. Examples of useful distinctions were 符号位 versus coefficient magnitude, 代价差值 for a cost gap, 正負 for algebraic sign, 부호 예측 for sign prediction, знаков коэффициентов for coefficient signs, Vorzeichen for algebraic sign and prédiction de signe for sign prediction. Searches in these languages encountered translated pages as well as original-language text. A language-specific URL does not guarantee original drafting in that language.

## Reproduce the checks

The JavaScript uses Node.js built-ins. The recorded runs used Node.js 26.15.0. The first two commands work entirely within this folder. For the subsequent three, replace the sample paths with the source folders identified by [the manifest](local-manifest.json). The scripts only read designated source files. They never inspect photographs.

    node verify.mjs
    node stencil-audit.mjs
    node seam-audit.mjs ..
    node stencil-audit.mjs ..
    node reflection-audit.mjs ..

In this combined release the last two commands use the upstream PJA source tree installed by scripts/prepare.ps1. The manifest records earlier, separate development folders. The local-manifest.mjs script documents the original fingerprint extraction. Those historical paths are outside the public checkout.

* [verify.mjs](verify.mjs) checks the query records, tag counts, publication identifiers, source hashes and links against local records. It verifies Markdown table widths, internal references and cited GitHub file line ranges. It does not test external availability.
* [stencil-audit.mjs](stencil-audit.mjs) checks 27 sign triples including zeros, the 18 declared pairs, and their maximum eligibility. Passing a source directory also checks the lists and zigzag order against both source variants and PJA. The interpretation of ADCTC's Pascal-style set notation remains an explicit assumption.
* [reflection-audit.mjs](reflection-audit.mjs) checks 32,768 reflection entries and 663,552 sign/field cases at unit amplitudes. The arbitrary-amplitude argument is mathematical.
* [seam-audit.mjs](seam-audit.mjs) checks 24 normal and 64 tangential integer constants, 50,625 small projected sample tuples and 131,200 scalar clipped-cost examples. The identities also follow directly by algebra.

To regenerate the snapshots, run these commands in a copy of this review folder. The first three replace the corresponding JSON files in that copy. The local manifest expects the earlier *prepublication* folder beside *relation-lab*. The network scripts send public resource identifiers only.

    node local-manifest.mjs ../relation-lab ../optimizer
    node check-sources.mjs
    node check-patents.mjs
    python check-papers.py

* [local-manifest.mjs](local-manifest.mjs) hashes 31 explicit source, note and tool inputs. The [manifest](local-manifest.json) has relative labels only. The original study and optimizer are separate and may evolve. A mismatch calls for rechecking the affected passage.
* [check-sources.mjs](check-sources.mjs) reads the public GitHub latest release, recent default branch commits and the first 100 tag records of PJA. It checks both *pas/pjacoef.inc* and *pas/pjav7c_loop.h* for each returned tag, plus selected files for other implementations. [source-audit.json](source-audit.json) records revisions, URLs, SHA-256 digests and matching line numbers. At inspection there were 36 tags and no API or raw-source errors. The eight early tags lacking the V7 C header returned expected 404 responses. A text match only establishes that a branch exists. The named source passages were read separately. Three local PJA files had exactly the upstream hashes at revision f73091dd138ad446ab3b0b1d9b14e93975505d6e. The two most recent non-PJA leads were [PAQ8PX at the 10 December commit](https://github.com/hxim/paq8px/commit/a6e1bf1e1dca7964573fdca1c8d41814b3237521) and [ImageDelta at the 2 October commit](https://github.com/DDDCai/VLDB-2027-ImageDelta/commit/d0d692ef7e23a3b3cc0045ffbfd16c28c56ae55f).
* [check-patents.mjs](check-patents.mjs) downloads metadata from public Google Patents pages. [patent-records.json](patent-records.json) includes publication and reported priority dates, inventor and original-assignee fields where available, and family IDs. These fields are extracted from public HTML and can differ by jurisdiction or update. All 55 records returned a publication date and family ID. The metadata script does not analyze the legal claims.
* [check-papers.py](check-papers.py) verifies SHA-256 digests of five public PDFs in memory. The proceedings and author versions of ADCTC have different file hashes. Both contain the relevant diagram and pseudocode. The optional command **python check-papers.py --diagram** checks the page layout with [pypdf 5.4.0](https://pypi.org/project/pypdf/5.4.0/) installed. The five hashes and layout check matched in this review. The locations of the first square's labels and the membership test should also be confirmed by examining [the original Fig. 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3).

The scripts do not download or execute third-party compressor programs. The cited code was read as text. A later retrieval can fail because of API quotas, provider restrictions or changing HTML. The fixed records and file-level links identify the evidence used here.

## Incomplete access and limits

Fourteen reader groups contained at least one unavailable block. They are L16, L23, L39, L40, L49, L50, L78, L80, L99, L128, L136, L137, L172 and L222. Readers sometimes merged several targets into a single response. Failed reader calls were not interpreted as evidence that a method was absent. The KhAI and IS&T PDFs were recovered by direct public retrieval and checked by hash. The French, Chinese and Korean records informed the technical comparisons where readable. The Japanese JP2024534458A text query failed, so the associated Chinese publication was used. English pages substituted for some unavailable Chinese pages.

The Wu et al. bit-saving comparison uses the [indexed abstract](https://pubmed.ncbi.nlm.nih.gov/27071170/). The 2008 Japanese derivative paper is a bibliographic lead. Several early sign-inference details were available through the [Filippov et al. review](https://doi.org/10.1017/ATSIP.2019.6). The newer frequency-model paper was checked at abstract level. No source-code match was inferred from those abstracts.

There was no systematic full-text subscription search, exhaustive examination of standards meeting contributions, complete patent classification search, reverse engineering of closed compressors or review of unindexed laboratory work. Earlier unpublished internal notes were used to understand the intervention, never to establish an outside priority date. No comparison in these notes validates the archive round trips or ranking of compressors. The search can establish many positive antecedents. Failure to locate the exact combination is weaker evidence.
