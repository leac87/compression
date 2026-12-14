# A sign imbalance is a competing explanation

The PJA sign model sees the coding event only when the coefficient is nonzero. The two signs need not be equiprobable after this conditioning. Coding a separate probability for a position or magnitude is a familiar idea. [Miroshnichenko and colleagues](https://library.imaging.org/admin/apis/public/api/ist/website/downloadArticle/ei/30/13/art00019#page=2) already use adaptive sign counts. [ADCTC](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3) uses a multiway sign context, which can learn a preference even when the earlier coefficients are missing. The claims here concern the comparison within RPJA.

## Why test an intercept?

A product of three signs and a product of one sign change direction under reversal. For fixed even conditioning quantities, a linear combination of such votes has no constant component. This applies to the raw correction under those conditions. The actual coder can include a reference probability, finite rounding, other sign models and changing weights. The symmetry of one score does not establish symmetry of the empirical distribution.

In the three-sign calibration test, let the residual be the weighted difference between the outcome and forecast. An even residual is invisible to every odd feature on the sign cube. A global intercept tests its sum. Conditioned intercepts test the sums on groups of events sharing magnitude, position or block activity. The frozen log-loss certificate in [SignBridge](../proofs/SignBridge.md) applies to the constant vote and to each fixed cell. Gains for overlapping cells cannot be added.

The first 32 exploratory camera files contributed 32,098,446 interior sign events across the main and embedded JPEGs. Of those, 19,105,757 were negative. The earlier single-sign model assigned mean probability 0.501583 to a negative sign. Counting again through libjpeg recovered the same totals by adding the independent primary count and the embedded parts. The public sign proportions were much closer to one half. See [the audit](../study/signs.json). These two populations differ in many ways.

## Why the camera explanation remains open

[Agarwal and Farid, TR2018-838](https://digitalcommons.dartmouth.edu/cs_tr/375/) document that directed rounding can shift the coefficient distribution and produce a corner artifact. Their [analysis on page 4](https://hfarid.org/downloads/publications/tr18.pdf#page=4) discusses the direction of that shift. This is one possible source of imbalance. Other explanations include processing, quantization, image content and the library's sampling distribution. We did not identify an encoder or compare its unquantized and quantized output. The counts cannot identify a specific rounding algorithm or assign a mechanism to an individual device.

## Search scope

[Additional query batches](additional-searches.json) cover recompression tools, sign imbalance, symmetry, information bounds and the scalar geometry. Searches were run on 13 December 2026 in Buenos Aires. These 25 groups contain 48 strings. They were run separately from the [main ledger](search-ledger.md) and [geometry supplement](room/room.md). Queries across these records may overlap. Their counts do not measure priority confidence.

The follow-up was triggered by the control result and remains secondary. See [the protocol](../study/FOLLOWUP.md). The project claims no invention of adaptive biases or discovery of asymmetric JPEG rounding.
