# From a counterexample to a JPEG predictor

This is the design note for the earlier mode 5 study. For the released method see [mode 9](SignModel.md). The [claim chart](../literature/related-work.md) identifies the 2008 adjacent-square precedent and the [new analysis](../proofs/SignBridge.md) gives the precise sign product already present in the spatial calculation. Eighteen local patterns are declared, of which fifteen can occur in the interior scan.

## What the earlier experiment could never test

The fixed-budget work bounds the discrepancy between mutual information and a sum of marginal explained variances. In its positive extremizer, each individual sign has the same conditional mean under both labels. A relationship between signs still carries information. Quantizing a fixed reference into a better set of labels cannot reveal whether this phenomenon also occurs **inside a JPEG block**. Even the exact minimum-length selector leaves the probability model and input features fixed.

The transferable idea is to give the probability model a feature that is invisible to the individual-sign estimate. For clarity, take independent fair signs A, B and C and let the target D be their product. Each separate sign is independent of D. Knowing all three predicts D perfectly. Under reversal of all four signs the prediction changes sign correctly. Pairwise products alone would remain unchanged, which is why odd products are useful for predicting a signed value. The toy distribution illustrates possibility. It makes no quantitative prediction about a camera.

## What changed in the code

The [upstream PJA revision](https://github.com/YadeWira/PJA/tree/f73091dd138ad446ab3b0b1d9b14e93975505d6e) uses the direct bit path for the sign of an interior luma AC coefficient. Our earlier collection codec can already alter this probability from an aligned reference. The new C model makes a further correction **after** that calculation. In an independent image the starting probability for these sign events is one half. In a dependent image it is the previous blended probability.

An 8 by 8 JPEG block has 49 interior positions with both frequency indices nonzero. We touch only the sign event after its magnitude is known. Previously decoded coefficients in the block occupy a zero-initialized padded array. The state is updated on decoding exactly as it is on encoding. For a coefficient k and two fixed frequency displacements d and e, a local vote is the product of signs at k-d, k-e and k-d-e. An unavailable operand makes the vote zero. The decoder never looks ahead at an original coefficient.

Another vote pools agreement at a frequency displacement d. Previously known pairs give an estimated direction of agreement. Multiply that direction by the known sign at k-d. The vote copies or reverses a sign depending on what other pairs say about the displacement. Repeated operands in a vote are excluded. These are spectral positions within one block. They should not be confused with three neighboring pixels or the earlier triples of signs from a second photograph.

The single-sign terms use earlier block positions, same-frequency values from the left and upper blocks, and classes of magnitude, frequency and block density. Local and pooled votes have additional weights. Each active vote contributes a signed correction to the base log odds. A prediction error updates the associated weights with a decreasing learning rate. All weights start at zero for each coding unit, with no side model to transmit. The context addresses do not include future signs. Read [the predictor](../src/relation.h), [the integer spatial model](../src/spatial.h) and [the encoder/decoder integration](../scripts/adapt.mjs).

## Why a spatial vote helps

For each partially reconstructed block we maintain four integer arrays representing cosine synthesis, horizontal differences, vertical differences and mixed differences of the interior coefficients. These arrays exclude axis and DC coefficients, which become available only later in this stream. The feature is a scoring device. It never changes the original pixels or quantized coefficients.

Let A be one partial array and z the contribution of the current known magnitude with positive sign. The signed contrast is half the sum over positions of |A+z| minus |A-z|. Positive contrast favors the negative candidate under a sparsity model. A second feature uses a directional derivative of absolute cost. Each score can reverse with image polarity. Online calibration can reduce or reverse an unhelpful vote. The cosine and difference bases are generated once and quantized to integers. The decoder uses the same constants.

The four spatial tests combine many previous signs nonlinearly. Consequently the model without explicit three-sign products can still learn relationships. That is why we report the separate mode 2 versus mode 8 comparison. Their only changed vote is a signed product versus its first single sign. Both abstain on the exact same missing or zero operands. The source has the same weight table shape, indices, magnitude classes, optimizer and active count. The matched comparison was designed after seeing the broad sign result. It is exploratory.

## Interpreting the interventions

| Modes | Question |
|---|---|
| 0 | Does the unmodified behavior reproduce the previous entropy payloads byte for byte? |
| 1 versus 0 | What do individual signs and magnitude-dependent weights buy? |
| 2 versus 8 | Do the three signs together help with matched feature capacity and availability? |
| 3 versus 1 | What is the value of adding the local and pooled relationship features? |
| 5 versus 3 | What does the nonlinear spatial test add? |
| 5 versus 6 | Do explicit relationships still help when the spatial test is active? |
| 5 versus 0 | What is the total change in the archive? |

Mode 4 was a development-only mixed-difference variant. The differences above are alternative paths through the ablation study. Adding all of them together would double count. The exact budget theorem is motivation for feature design. The code does not evaluate that theorem at runtime. The mathematical optimum for an independent flip model does not guarantee the measured improvement.

## Precedents and limits

Predicting and coding signs has precedent in [Miroshnichenko et al.](https://library.imaging.org/ei/articles/30/13/art00019), [sign recovery as optimization](https://www.sciencedirect.com/science/article/pii/S104732032300295X) and [Suzuki et al.](https://www.jstage.jst.go.jp/article/mta/12/1/12_110/_pdf). Related JPEGs were already compressed together in [Wu et al.](https://pubmed.ncbi.nlm.nih.gov/27071170/). The baseline uses Yade Bravo's PJA, and the geometric projection is from the earlier modified [Lepton Rust port](https://github.com/microsoft/lepton_jpeg_rust/tree/ce9584042c4c23abd40e71af21f74992458b29d2). We make no claim that higher-order sign prediction, spatial smoothness, or photo alignment is new. The result is a controlled comparison for this exact implementation.

This supersedes the inference that optimizing the earlier packet family was the only practical way to apply the mathematics. It leaves the earlier one-byte comparison intact. It does not establish a new world record, a HEIC result, or an improvement on every JPEG. The ordinary engineering code has no Lean verification.
