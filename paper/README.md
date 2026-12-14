# When JPEG sign predictors agree

A geometric criterion and a test in lossless recompression

**Leandro Cota** · [@leac87](https://github.com/leac87) · Research preprint · 13 December 2026

[Typeset paper](when-jpeg-sign-predictors-agree.pdf) · [LaTeX source](when-jpeg-sign-predictors-agree.tex) · [Software and evidence](../README.md)

This expanded reading edition uses its own section numbering. Equation, table and reference numbers match the preprint.

**Abstract.** Two familiar ways of predicting a JPEG coefficient sign use different evidence. One multiplies nearby signs. The other tries both signs in a partially synthesized block and compares absolute costs. We show that for exactly three nonzero prior terms forming an odd-span frequency rectangle with the target, the spatial vote must abstain or equal the product in the stored-sign convention. We give distinct activation tests for the cost and its symmetric slope. A Lean development proves the identities and checks 576 instances from the rounded basis table. Across 46 public JPEGs, 5,516,167 active spatial votes at the tested slice agreed with the product. We also implement a reversible JPEG recompressor that combines these cues with partial block-boundary differences. On 608 camera-tagged JPEGs held out from model design, the locked predictor M9 saved 1.693% over PJA 0.9.16. On 200 rapid-capture pairs rendered to JPEG, reference selection saved a further 1.612% against the same model used independently. The geometry explains an overlap between predictors. The byte gains measure the complete systems.

Keywords    JPEG recompression  ·  transform sign prediction  ·  integer geometry  ·  verified mathematics

## 1   Introduction

A JPEG file has already paid for entropy coding. A general-purpose archiver sees bytes in which many short repetitions have disappeared. A reversible JPEG compressor can instead recover the exact quantized coefficients and model the remaining statistical structure. It must also preserve enough information to reconstruct the original bitstream, including metadata and coding choices [1, 2].

Consider the sign of a nonzero interior luminance coefficient. In the pinned PJA path, a direct bit is available once its magnitude is known. One might expect a sign product and a smoothness test to supply independent evidence about this bit. If both respond to the same interaction, removing only the product from a model gives an incomplete test of that interaction.

We identify conditions for this redundancy, characterize the associated fixed-forecast gain, and measure the gap between idealized evidence and complete files. Our implementation, RPJA, adds online sign corrections to PJA and optionally predicts one photo from another. We separate the contribution of within-image modeling from the incremental value of a second image.

The main engineering question is how much can be gained beyond a strong reversible compressor. The main mathematical question is when two apparently distinct votes can disagree. Those questions require different evidence.

Leandro Cota initiated this project. OpenAI Codex assisted in the research, implementation, formal proofs, experiments and manuscript preparation. This is an unrefereed research preprint.

## 2   Prior work and the scope of the result

### 2.1   Three signs already encode a useful context

Ponomarenko et al. [3, Fig. 4] use the three earlier corners of a frequency square to classify the fourth sign. Reading IN [1,3] as membership in the set {1,3}, the first context tests the parity of the positive signs when all three coefficients are nonzero. It assigns a separate state when any is zero. Up to relabeling, these are exactly the three outputs of the adjacent sign product used here. ADCTC is a lossy image coder. That difference does not remove its precedence for this feature.

The other two ADCTC contexts use horizontal and vertical triples. For three nonzero signs A, B, C, their signed output can be represented by B when A = C and zero otherwise, or (B + ABC)/2. A conditional table can therefore carry a relationship absent from a set of square stencils. We adapt the full 27-context index as a control. PJA and PAQ8PX provide other implementation precedents [1, 4].

Miroshnichenko et al. [5] combine reference-specific sign probabilities by logistic mixing for JPEG recompression. Their within-block locations can be selected per image. Our implementation uses fixed stencils, pooled displacements and magnitude-conditioned corrections. Learned recompressors model dependencies among frequencies and channels [6]. Their data, operating points and reconstruction contracts vary. We do not infer a ranking from separate benchmark tables.

### 2.2   Spatial costs and neighboring blocks

Earlier sign recovery and coding work compares spatial hypotheses and exploits block boundaries [7]. A Nokia publication [8] evaluates the effect of a positive or negative coefficient on a previously reconstructed quantity. A Dolby disclosure [9] describes a sum of absolute residual samples. Partial row and column projections also appear in PAQ8PX. Lepton [2] is a direct predecessor for boundary inference in lossless JPEG recompression.

The technical question here is which prior signs an integer spatial score necessarily represents. The scalar length in our formula is already a diagonal interval in polygon geometry [10, 11]. An equivalent alternating sum occurs in a formula for Euclidean polygon volumes [12]. The particular application combines that identity with the reflection characters of four discrete fields and a pointwise sign condition that rules out cancellation.

### 2.3   Reference images and information bounds

Wu et al. [13] compress related JPEGs jointly. Our paired comparison measures a conditional entropy model with explicitly charged registration fields. It gives no priority claim for joint image coding. General information bounds also motivated the experiments. Recent work on noisy Boolean observations [14, 15] constrains information retention under a specified source law. Section 5 explains why a marginal estimate can miss a sign interaction.

The accompanying review includes source revisions, search strings, a mechanism-by-mechanism claim chart and technical patent comparisons. Search failure cannot establish priority. The paper makes no claim of patent clearance. The accompanying search logs contain both keyword queries and direct source checks. They distinguish source inspection from metadata screening.

## 3   A sign product inside a spatial predictor

Index an 8 by 8 block by k = u + 8v. An interior frequency has u and v both nonzero. The first model sees earlier nonzero interior coefficients in zigzag order. The known candidate magnitude is the absolute quantized value times its quantizer, clipped to 16,383 for the feature calculation. Only predictor inputs are clipped.

The four frequencies form the square 9, 10, 17, 18 in an 8 by 8 row-major array. For illustrative lengths 2, 4, 3, 4, the two allowed diagonal intervals are [2,6] and [1,7]. Their overlap has length four.

Figure 1. Left, the checked square with earlier frequencies 9, 10 and 17 and target 18. The actual scan can also visit other sites before the target. They must contribute zero for the three-term identity. Right, four illustrative lengths give a diagonal interval of width four.

### 3.1   The spatial scores

Let g be one of four integer synthesis arrays for the target. At cell i let A be the sum of the earlier signed contributions, and d the positive candidate magnitude. A physical positive coefficient has stored sign −1 because the coded bit is a negative flag. Write sgn(0) = 0. The two scores are

$$
f_D(u)=\frac{|u+D|-|u-D|}{2},\qquad M=\sum_i f_{d g_i}(A_i),\qquad S=\sum_i g_i\,\mathrm{sgn}(A_i).\tag{1}
$$

A positive M favors a negative coefficient under an absolute-cost model. S is a symmetric slope with zero contribution at a zero field entry. A zero score abstains. Online calibration can reverse either vote. The planes are the cosine synthesis, its two scaled axial first differences, and a scaled mixed first difference. For each axis the generator uses one of the following factors before multiplying the axes, scaling by 512 and rounding.

$$
C_j(r)=\cos\!\left(\frac{\pi (2r+1)j}{16}\right),\qquad D_j(r)=\sin\!\left(\frac{\pi(r+1)j}{8}\right)\sin\!\left(\frac{\pi j}{16}\right).\tag{2}
$$

### 3.2   Rectangle criterion

**Theorem 1.** Suppose exactly three nonzero terms contribute to the partial field. Together with the target they form an axis-aligned frequency rectangle with odd horizontal and vertical spans. For fixed positive integer magnitudes and physical prior signs x, y, z, each of sgn(M) and sgn(S) is either identically zero or identically −xyz over the eight assignments.

At a cell let a, b, c be its three absolute scaled prior contributions. M is active if and only if some cell has four positive lengths a, b, c, d|g|, each strictly smaller than the sum of the others. S is active if and only if at some cell g is nonzero and the three positive lengths a, b, c satisfy the nonstrict triangle inequalities.

## 4   Proof of the rectangle criterion

For the cosine factor mirror r to 7 − r. For a difference factor mirror r to 6 − r modulo 8, including a fixed zero endpoint. Each factor gains a sign determined by frequency parity, with one extra common minus sign for a difference. The actual rounded arrays satisfy these identities exactly, as checked directly against the integer table.

Order the earlier corners by parity relative to the target. The first differs on both axes, the second only vertically, the third only horizontally. Up to a common sign the two reflections act on the four columns by (−,+,−,+) and (−,−,+,+). Reversing all columns changes neither score. Reversing the three prior signs negates each score. Combinations generate each prior-sign reversal separately. Thus each plane score equals xyz times its value at three positive inputs.

### 4.1   The direction cannot cancel

At one cell let a, b, c, D temporarily denote signed contributions for the positive inputs. Sum its margin over the two reflections, their composition and the original, with multiplicity even at a fixed point. The result is

$$
f_D(a+b+c)+f_D(a-b-c)-f_D(a+b-c)-f_D(a-b+c).\tag{3}
$$

This expression is odd in every argument separately. The four entries have nonnegative product because each unrounded one-dimensional factor occurs twice in a rectangle. Rounding can preserve its sign or produce a zero. Hence the expression is unchanged if we replace the four arguments by their absolute values. Use a, b, c, D for these lengths from now on.

$$
f_D(t+c)-f_D(t-c)=\max\{0,\min(2\min(c,D),c+D-|t|)\}.\tag{4}
$$

Equation (4) follows by clipping t + c and t − c to the interval [−D,D] and subtracting. Evaluating at a + b and subtracting the value at a − b gives minus the following interval length [10–12].

$$
R(a,b,c,D)=\max\{0,\min(2\min(a,b,c,D),a+b+c+D-2\max(a,b,c,D))\}.\tag{5}
$$

Equivalently, R is the length of the intersection of [|a − b|, a + b] and [|c − D|, c + D]. This also follows by expanding the smaller upper endpoint minus the larger lower endpoint and clipping at zero. For integer u the clipped function in (1) with D = 1 equals sgn(u). Summing the four copies gives

$$
4M_{+++}=-\sum_i R(a_i,b_i,c_i,d|g_i|),\quad 4S_{+++}=-\sum_i |g_i|R(a_i,b_i,c_i,1).\tag{6}
$$

Every term on each right-hand side is nonpositive. Positivity of R gives the strict four-length test. With integral lengths and fourth side one, each of the other three must be no greater than the sum of the remaining two. These are exactly the two claimed activation rules. The sign of each nonzero vote is −xyz, which is the product of the stored signs. This proves the theorem.

The spatial score can behave differently with additional nonzero terms. The code also has neighboring-block and other predictors whose outputs are outside this identity.

## 5   What a sign relationship can predict

### 5.1   A marginal statistic can miss the entire bit

Let X be a vector of signs, F a feature with at most K values, and Y the result of independent sign flips with each reliability equal to one minus twice the corresponding flip probability. The Markov assumption is F–X–Y. For an arbitrary input law, compare twice the mutual information in nats with a sum of explained coordinate variances.

$$
B=\sum_i r_i^2\,\mathrm{Var}\left(\mathbb{E}[X_i\mid F]\right),\qquad E=2I(F;Y)-B.\tag{7}
$$

For three independent fair signs without noise, take F to be their product. Every conditional coordinate mean vanishes, so B is zero. The product still gives one bit. This elementary example motivates testing an odd interaction directly in a sign predictor. It gives no rate estimate for camera images.

The supplement studies the more difficult supremum over both input laws and limited-alphabet features. With three independent flip probabilities of one quarter, the one-bit absolute errors in information units are about 0.094604 bits for deterministic features and 0.096818 for randomized ones. These numbers describe an approximation error per triple. The conversion is |E| divided by twice the natural logarithm of two. The supporting ordinary arguments and rational trees are separate from the spatial theorem. General intermediate budgets remain open.

### 5.2   A finite certificate for a frozen prediction stream

**Proposition 2.** On events i with nonnegative weights w, let p be a fixed forecast in (0,1), q an observed bit or probability, and s a vote in {−1,0,1}. A correction t times s to the log odds gains the following number of nats in expected binary log loss.

$$
G(t)=\sum_i w_i\left(q_i t s_i-\log(1-p_i+p_i e^{t s_i})\right).\tag{8}
$$

Discard abstentions and complement p and q together on negative votes. Let D be the remaining weight and P,Q the corresponding weighted means. For D positive and Q strictly between zero and one,

$$
t=\log\frac{Q(1-P)}{P(1-Q)}\quad\Longrightarrow\quad G(t)\ \geq\ D\left[Q\log\frac{Q}{P}+(1-Q)\log\frac{1-Q}{1-P}\right].\tag{9}
$$

**Proof.** Write z = 1 − p + p exp(t) after alignment. Concavity of the logarithm bounds the average of log z by the logarithm of its average. Substitution gives (9). Equality requires a zero step or constant aligned forecasts on positive-weight events. The right side recovers the common-normalizer binary-feature gain [16]. Here normalizers can differ.

The exact slack is the weighted sum of r − 1 − log r over the active events, with r equal to each normalizer divided by its weighted mean. For a rounded implementation a further penalty of at most the weighted sum of absolute log-odds errors follows from the unit Lipschitz constant of binary log loss.

By concavity, some finite step improves the forecasts exactly when the derivative at zero, the sum of w(q − p)s, is nonzero. This last statement includes Q at either endpoint. With no active weight the gain is zero. Choosing the step on the scored data uses hindsight. Any operational decoder would have to learn it causally or receive it.

## 6   Checking the mechanism against the codec

### 6.1   A test of the odd residual

For each three-sign pattern u, let e(u) be the sum of w(q − p) over events in that cell. Let c(u) be its sign product. Suppose the three single-coordinate residual moments vanish. Expanding the odd part of e in the four odd Walsh characters on the three-cube leaves just one term.

$$
4\left(e(u)-e(-u)\right)=\gamma c(u),\qquad \gamma=\sum_{u\in\{-1,1\}^3}e(u)c(u).\tag{10}
$$

Fix the rectangle and magnitudes. By Theorem 1 an active vote admits a strictly improving real log-odds step on these frozen forecasts exactly when some cell residual differs from its reversed partner. There is no assumption that measured JPEG residuals satisfy the three zero-moment equations. In particular, a nonzero even residual can remain invisible to every odd vote.

### 6.2   Actual sign events

An M1 probe accumulated counts, hits and Q16 probability sums for interior luma signs, including embedded JPEGs. We encoded each public file independently and verified it with the ordinary M1 decoder. Of 121,739,538 signs, 6,303,090 were at position 18. The three-term slice in Figure 1 occurred 730,147 times (0.600% of all eligible signs). The probe recomputed the eight votes from the prefix and integer table independently of the M9 feature code.

| Plane | Margin active | Slope active | Disagreements |
| --- | ---: | ---: | ---: |
| Mixed difference | 681,811 | 652,315 | 0 |
| Horizontal difference | 718,297 | 650,772 | 0 |
| Vertical difference | 721,193 | 660,202 | 0 |
| Cosine synthesis | 728,280 | 703,297 | 0 |

Table 1. Activity on the 730,147 eligible squares. The eight tests share events. The 5,516,167 nonzero votes are deterministic comparisons with the product. Many come from the same event.

The product agreed with the observed sign on 51.460% of this slice, compared with an aligned forecast mean of 49.978%. Equation (9) gives 462.96 bits after conversion from nats. This illustrates why a perfect match between features can coexist with a small prediction gain.

Across all 31,457,448 active adjacent squares, allowing other earlier terms, the product hit 55.437% against a forecast mean of 49.892%. The pooled bound was 279,618 bits. Substituting the first sign on the identical events gave 54 bits. These are in-sample lower bounds on ideal improvements after separate constant refits. The geometric equality need not hold in this larger population.

### 6.3   Formal boundary

Six kernel replays accepted the core Lean 4.36 proofs of the conditional identities and frozen log-loss results. Separate Lean checks cover 144 rectangles in four planes for all nonnegative integer amplitudes. The C helpers matched both criteria in 589,824 tests per path (scalar and AVX2). Reading the table, enumerating cases, compiling the code and selecting images remain outside Lean.

## 7   A causal JPEG probability model

We modify the version 7 coefficient loop in PJA 0.9.16 [1]. It visits interior coefficients before either axis and DC. We retain the stream order, the actual quantized values and the side information for byte reconstruction. The change from the earlier M5 to M9 concerns sign probabilities. Enabling a reference also affects counts, presence, exponents and mantissa bits.

### 7.1   Within a partially decoded block

The baseline for an independent interior luma sign is one half. When a reference is present, it is the earlier mixture with the conditional model. At a spectral displacement d, let s(k − d) be zero when unavailable. The local features include individual signs, signs at corresponding positions in the previous blocks and products

$$
V_{d,e}(k)=s(k-d)s(k-e)s(k-d-e).\tag{11}
$$

Of 18 declared offset pairs, 15 can activate under the actual interior zigzag. The other three always include padding or an unavailable site. A pooled feature estimates whether earlier pairs at a common displacement agree. For each of seven lags, the predictor multiplies the sign of that sum by the known sign at k − d. It excludes the target and repeated indices. The four spatial fields in (1) accumulate only coefficients already coded.

### 7.2   Evidence across a block boundary

Consider the left boundary. Hold the vertical frequency fixed. A missing term with zero horizontal frequency is constant across the normal direction. Subtracting two normal samples removes it. For frequencies 1 to 7 we use the following responses, rounded after scaling by 256, and their reflections on the left. The upper boundary uses transposed roles.

$$
C_j(0),\qquad C_j(0)-C_j(1),\qquad C_j(0)-C_j(3).\tag{12}
$$

At zero normal frequency the known neighbor uses the value weight 181, the nearest integer to 256/√2. Both differences have zero weight there. The value approximation can miss a current axis term. A tangential difference across seven spatial gaps, synthesized from seven nonzero frequencies, removes the other axis and DC in the normal-difference channels. Unknown future interior terms still matter. We score candidate signs on these partial boundary signals and bin normalized responses by frequency, magnitude and local activity.

M9 also corrects axis signs and DC residual signs in all components. It uses fractional boundary estimates, earlier signs and clipped predictions from the original model. The interior chroma path stays unchanged. The nearest difference has a close relationship to conventional second-difference boundary predictors. We report the incremental effect of the more distant response and the tangential synthesis separately.

### 7.3   Online weights

Active features correct the base log odds through integer weights. Probability error drives the update. An accumulated, rounded estimate of Bernoulli curvature decreases the learning rate, following established second-order adaptation ideas [17, 18]. Weights reset at the same component boundaries on both sides. No fitted table is transmitted. Exact polarity symmetry is a property of the stated votes. The rounded probabilities and trained weights have no such general guarantee.

## 8   Reference images and evaluation protocol

### 8.1   Archive policy

A reference must already be decoded. Only the encoder matches SIFT features, fits a robust homography and refines a grid using optical flow and robust local equations. The benchmark fixes the grid spacing at 64 luma pixels. A failure of the global fit can fall back to an identity initialization. The encoder sends a component mask, each changed target quantization table in full, and a compressed field with offsets in eighths of a luma pixel.

The decoder uses the integer projection from a modified Lepton Rust port [19]. It interpolates the field, resamples the reference, and transforms the projected blocks at the target quantization steps. A conditional probability model estimates reliability from already decoded data. It can temper the reference prediction when there is movement or occlusion.

Let A and B be independent payload sizes. Write B|A for the conditional payload of B and L for its side packet, including the length field. For neutral five-byte names, the complete pair size is

$$
142+\min\{A+B,\ A+(B\mid A)+L_{BA},\ B+(A\mid B)+L_{AB}\}.\tag{13}
$$

Each alternative yields exactly the same original files. The optional comparison against independent storage with equal framing therefore cannot lose bytes. The amount gained and how frequently a prediction is used are informative. We also compare with a forced forward policy that can lose. The client extends this selection to six members by enumerating subsets of already restored originals. For a fixed subset the cost of attaching a new member depends only on the decoded bytes available. Those bytes do not depend on the path taken to reach the subset. A dynamic program over subsets therefore optimizes the total exactly for the supplied alternatives. Untried alignments are outside that statement.

### 8.2   Samples and exclusions

**Public replication.** Four pre-existing development albums supplied eight JPEGs. We selected M9 using those files. Thirteen previously studied related albums supplied 28 further JPEGs. Two unrelated groups added four images, and six other public phone JPEGs were coded singly. The order and registration fields are fixed. The public groups are retrospective and do not enter the private-library uncertainty intervals.

**Native camera JPEGs.** We screened 1,619 JPEG entries in a separate personal library. Files had to be RGB, 3 to 30 megapixels, 150,000 bytes to 128 MiB, with EXIF capture time and camera model. The screen included the final JPEG end marker and embedded-motion indicators. Of 609 initial candidates, one was a duplicate. Three model strings occurred, one on 598 of 608 files. Camera tags cannot certify that a JPEG was never edited.

**Capture events.** Group by model, dimensions and orientation. Split the time order on gaps above 120 seconds. Within each event take the closest strictly positive adjacent gap up to that limit. This gives 39 disjoint native pairs, of which 12 are at most ten seconds apart. We use no screen based on visual similarity, registration quality or compression outcome.

## 9   How the comparisons were made

**Rapid-pair supplement.** Most of the library uses HEIC. To test faster sequences, we separately indexed eligible single-image HEIC stills at 3 to 20 megapixels with model and capture time. Within each model, dimension and orientation group we split at 60 seconds and required a closest positive interval no greater than three seconds. Of 2,631 candidate events we took 200 in a deterministic SHA-256 order of capture metadata. We retained only distinct JPEG outputs. The first 200 usable events yielded 400 files.

We decoded the primary still to 8-bit RGB and encoded a new baseline JPEG at quality 92, with 4:2:0 subsampling and no optimization or progressive scans. The study tests lossless restoration of these derived JPEGs. The initial rendering can lose information. It is neither a reversible HEIC codec nor a way to measure the size savings of one. Separate video files were excluded.

Camera tags alone cannot establish whether a person held the camera. Both samples come from one library. In the rapid study 398 of 400 inputs share a camera model string. They need not come from the same device.

| Sample | Files | Raw JPEG bytes | Days | Pairs | Pair limit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native camera | 608 | 1,000,909,727 | 408 | 39 | 120 s |
| Derived rapid | 400 | 1,163,180,916 | 125 | 200 | 3 s |

Table 2. The pair study reuses files in the independent study. Native and derived totals have different interpretations. We do not pool them into one headline percentage.

### 9.1   Estimands and checks

For byte totals B and C we report 100(B − C)/B. Positive values favor C. Independent comparisons count entire PJA or JPEG XL files without RPJA framing. A separate single-member result charges the 93-byte frame for a five-byte name. Paired comparisons charge both anchors or one anchor plus the predicted member, every transmitted map and the outer index. The comparison assumes installed readers.

We record the paired signs of file-size differences and percentile intervals from 10,000 bootstrap replicates. Each replicate samples the observed number of capture days with replacement, retaining all rows from a sampled day. Pairs belong to the earlier day. The seed is 20261213. These are descriptive intervals for variation within this library. No multiplication of sample size by the number of coefficients, images in one event, or model variants is used.

All 5,964 library payload trials finished without error. We used one codec thread and compared every decoded file with its original in a fresh process. Both RPJA 0.9.0 and 0.9.1 readers restored all 478 JPEGs from the 239 selected M9 archives. Public source digests and archive digests are available. Only aggregate private results are released.

### 9.2   Separation of selection and evaluation

We recorded the plan while baseline jobs were running. It was not a prospective registration. The M9 code was fixed using only public development groups. An exploratory follow-up, triggered by an unexpected control result, has a separate protocol and a separate confirmation contrast in Section 13.

## 10   Independent-file results

The new code reuses the parser and coefficient pipeline of PJA [1]. We also tested JPEG XL [20] in JPEG-recovery mode at effort 9 on one thread for the first 128 native files in SHA-256 order.

| From → to | From bytes | To bytes | Saved | W/T/L |
| --- | ---: | ---: | ---: | ---: |
| Native JPEG → PJA | 1,000,909,727 | 746,716,049 | 25.396% | 608/0/0 |
| Native JPEG → M9 | 1,000,909,727 | 734,073,212 | 26.659% | 608/0/0 |
| Native PJA → M9 | 746,716,049 | 734,073,212 | 1.693% | 608/0/0 |
| Native M5 → M9 | 743,185,415 | 734,073,212 | 1.226% | 608/0/0 |
| Derived JPEG → PJA | 1,163,180,916 | 885,732,113 | 23.853% | 400/0/0 |
| Derived JPEG → M9 | 1,163,180,916 | 870,460,673 | 25.165% | 400/0/0 |
| Derived PJA → M9 | 885,732,113 | 870,460,673 | 1.724% | 400/0/0 |
| Derived M5 → M9 | 880,487,584 | 870,460,673 | 1.139% | 400/0/0 |

Table 3. Independent payloads. W/T/L counts files for which the second method used fewer, equal or more bytes. M5 is our earlier within-block model. M9 adds boundary evidence and changes the online updates.

For native files the additional saving over PJA was 12,642,837 bytes. The median file-level reduction was 1.450%. Charging a complete one-member wrapper per file changes the reduction from the input JPEGs to 26.654%. Each wrapper includes the original digest.

| Contrast | Reduction | Day interval |
|---|---:|---:|
| Native, PJA to M9 | 1.6931% | 1.6142% to 1.7715% |
| Derived, PJA to M9 | 1.7242% | 1.6463% to 1.7925% |
| Native, M5 to M9 | 1.2261% | 1.1790% to 1.2721% |
| Derived, M5 to M9 | 1.1388% | 1.0884% to 1.1913% |

Figure 2. Total-byte savings relative to each stated baseline. Bars show the 95% day-resampled interval. Intervals for paired photographs appear separately.

### 10.1   Second baseline

| Native subset | From bytes | To bytes | Saved | W/T/L |
| --- | ---: | ---: | ---: | ---: |
| JPEG → JPEG XL | 214,742,440 | 172,513,005 | 19.665% | 128/0/0 |
| JPEG XL → PJA | 172,513,005 | 160,497,755 | 6.965% | 128/0/0 |
| JPEG XL → M9 | 172,513,005 | 157,806,871 | 8.525% | 128/0/0 |
| PJA → M9 | 160,497,755 | 157,806,871 | 1.677% | 128/0/0 |

Table 4. The same 128 JPEGs in each row. JPEG XL 0.13.0 produced exact JPEG recoveries for this subset. The percentages have different denominators and cannot be added.

Most of the absolute reduction comes from PJA. The PJA-to-M9 comparison measures the incremental benefit of changing an existing installation.

## 11   Which additions carry the gain?

We first test the interpretation suggested by the mathematical example. M2 replaces matched first-sign votes in M8 with products. Both require the same three nonzero operands. The learned table shape, optimizer and active counts agree. M30 retains only the adjacent product over the single-sign base. M32 keeps that product and uses matched first signs in the other slots.

| Contrast | Bytes saved | Change | Day interval (%) | W/T/L |
| --- | ---: | ---: | ---: | ---: |
| M8 → M2 | 113,056 | 0.0706% | 0.0550 to 0.0874 | 122/1/5 |
| M30 → M2 | 100,792 | 0.0630% | 0.0498 to 0.0775 | 128/0/0 |
| M32 → M2 | 86,313 | 0.0539% | 0.0412 to 0.0680 | 119/0/9 |
| M31 → M2 | -250,709 | -0.1570% | -0.1916 to -0.1230 | 7/0/121 |
| M31 → M9 | 1,914,043 | 1.1984% | 1.0843 to 1.3138 | 128/0/0 |
| M29 → M9 | 198,390 | 0.1256% | 0.1094 to 0.1423 | 128/0/0 |
| M2 → M34 | 8,638 | 0.0054% | 0.0039 to 0.0069 | 122/2/4 |
| M2 → M35 | 10,998 | 0.0069% | 0.0053 to 0.0085 | 121/4/3 |
| M35 → M34 | -2,360 | -0.0015% | -0.0017 to -0.0013 | 2/3/123 |

Table 5. Paired contrasts on 128 native files. Change is a percentage of the first model. Some effects are small despite a high fraction of wins. These overlapping interventions cannot be added.

**A stronger historical control.** M31 adds a learned intercept for each of the 27 ADCTC contexts to our single-sign base. It saved 250,709 bytes relative to M2. That reversal matters. Demonstrating that products beat matched first signs does not establish that the larger collection of products beats a full historical context scheme. M9 still improved on M31 by 1.198%.

**Boundary channels.** M29 removes the two new normal differences while keeping value projections and earlier gradient evidence. Their inclusion reduced bytes by 0.126%. On the four pilot albums removing only the farther response cost 986 bytes, with mixed signs across groups. Removing the nonlinear tangential votes cost 6,888 bytes. These are modest parts of the whole M5-to-M9 difference.

**Direct geometry test.** M34 bins the two normalized cosine-plane contrasts from (6) on up to nine isolated rectangles. Every available triple still emits a product, even in a zero bin. M35 uses unit spatial factors. Both helped. The simpler version saved 2,360 more bytes. We found no additional compression advantage from using the exact cosine weights in this intervention.

### 11.1   Public replay at fixed geometry

| Cohort | Files | M5 bytes | M9 bytes | vs M5 | vs M29 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pilots | 8 | 22,328,165 | 22,101,314 | 1.016% | 0.086% |
| Related | 28 | 83,116,993 | 81,961,796 | 1.390% | 0.181% |
| Unrelated | 4 | 9,584,193 | 9,470,791 | 1.183% | 0.104% |
| Single phones | 6 | 16,748,234 | 16,510,963 | 1.417% | 0.155% |

Table 6. Public complete archives. M9 improved on M5 in all 13 related evaluation albums. The 1,155,197-byte difference includes multiple changes beyond the derivative channels.

## 12   The incremental value of another photo

The reference experiment asks a practical question after the independent model is already installed. Can a collection encoder save enough on signs and magnitudes to pay for the reference map? Each candidate uses the same member names, original file digests, decoder and quantization. The two candidate directions are tested separately.

| Comparison | Baseline | Selected | Change | Day interval (%) |
| --- | ---: | ---: | ---: | ---: |
| Native, optional | 102,941,983 | 102,225,643 | 0.696% | 0.251 to 1.182 |
| Native, forced | 102,941,983 | 102,305,272 | 0.619% | 0.155 to 1.119 |
| Native, bare | 102,936,445 | 102,225,643 | 0.691% | 0.245 to 1.177 |
| Derived, optional | 870,489,073 | 856,458,078 | 1.612% | 1.335 to 1.899 |
| Derived, forced | 870,489,073 | 856,826,853 | 1.569% | 1.290 to 1.860 |
| Derived, bare | 870,460,673 | 856,458,078 | 1.609% | 1.331 to 1.896 |

Table 7. All rows use M9. Optional compares two-direction selection with framed independent storage. Forced uses the later image as the child even on a loss. Bare gives the independent baseline free framing. In the forced rows, the second size is the forced choice.

| Cohort | Pairs | Forward | Backward | Independent | Map bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| Native | 39 | 8 | 14 | 17 | 109,268 |
| Derived | 200 | 82 | 88 | 30 | 905,848 |

Table 8. Forward uses the earlier capture as parent. Backward uses the later capture. Map costs include the length prefix. A tie with independence retains the independent encoding.

For the 39 native pairs, 22 benefited from a reference after all side costs and 17 stayed independent. Simply forcing a forward reference grew 20 pairs. Trying the other direction in addition to optional forward coding saved 0.021%. Thus the ability to decline a reference and the ability to reverse it answer different questions.

On the 200 rapid pairs, 170 benefited from a reference. The optional policy saved 14,030,995 bytes beyond the independently framed M9 baseline. Its reduction from the derived JPEGs was 26.369%. The rapid sample differs in image source, processing, resolution, event rate and scene composition. We cannot attribute the contrast between cohorts solely to capture interval.

### 12.1   Denominators and variation across pairs

Against stock PJA payloads with free framing, the entire selected M9 archives reduced native pair bytes by 2.452% and derived pair bytes by 3.305%. These percentages include both sign-model and reference effects. Against the earlier policy with PJA anchors and the original conditional predictor on identical fields, M9 saved 1.705% and 1.565%, respectively.

The median saving from optional reference coding was 0.061% per native pair and 0.993% per rapid pair. The 90th percentiles were 1.147% and 4.041%, respectively. The intervals in Table 7 resample 32 and 125 capture days, respectively. They describe the change in total bytes, which gives more weight to larger pairs.

## 13   A secondary test of sign imbalance

On the 128 native files M31 also beat M5 by 42,601 bytes. Adding the 27-way table to M9 as M36 saved 391,346 bytes. The same addition on the four public pilot albums had saved only 382 bytes. Adding explicit collinear middle signs and products instead, M37, saved 6,237 bytes on the native subset. The odd votes in Section 6 cannot detect a purely even residual. A constant term tests its mean.

### 13.1   An independent coefficient count

On the first 32 native files the earlier single-sign model forecast a negative sign with mean probability 50.158%, while 59.522% of 32,098,446 eligible events were negative. Thirty-one files had more negative signs than positive signs. The same public probe saw 49.687% negative signs. These differences provide a direct reason to admit features that do not reverse with a sign flip.

| Input and component | Events | Negative signs | Fraction |
| --- | ---: | ---: | ---: |
| Native, primary | 32,078,100 | 19,095,294 | 59.528% |
| Native, embedded | 20,346 | 10,463 | 51.425% |
| Public, primary | 119,429,519 | 59,335,299 | 49.682% |
| Public, embedded | 2,310,019 | 1,153,417 | 49.931% |

Table 9. Libjpeg 6b via jpeglib 1.0.2. For embedded parts, PJA supplied byte offsets. Primary plus embedded counts exactly match the diagnostic totals in both samples. The imbalance is present in the native primary coefficients themselves.

Directed rounding can skew AC coefficients [21]. The data do not identify the camera processing that produced this imbalance. In particular, the positive or negative sign preference cannot be generalized to all phones or all encoders.

### 13.2   Selection and confirmation

| Base M9 | M36 | M37 | M38 | M39 | M40 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 36,755,318 | 36,646,955 | 36,753,595 | 36,646,240 | 36,559,559 | 36,557,930 |

Table 10. Total independent bytes on the 32-file selection subset. M38 adds one intercept. M39 also conditions biases on position, size, frequency and block density. M40 adds the ADCTC table to M39. We selected M40 by the smallest total under the published follow-up rule.

The remaining 480 native files outside the larger 128-file subset had already been used for baseline comparisons. They had not been used for these candidate comparisons. On that confirmation set M9 used 576,266,341 bytes and M40 used 573,497,633. The additional reduction was 0.480% (95% day interval 0.456 to 0.506%). The win/tie/loss count was 480/0/0. M40 reduced bytes by 2.170% relative to stock PJA on those same files.

On the 32 selection files, M39 alone saved 195,759 of the 197,388 bytes gained by M40 over M9. Only M40 advanced to the disjoint confirmation set in the same library. M9 remains primary.

### 13.3   End-to-end search on the native pairs

The client tested 468 fields across both models and directions. All 39 pairs used M40, with 29 choosing the coarser global fit. Total size fell to 101,735,202 bytes, saving 490,441 (0.480%) over Table 7’s M9 policy. All 78 JPEGs were restored exactly. This exploratory test combines model and field search.

## 14   Transfer, runtime and limitations

### 14.1   Does the new bias term travel?

| Public groups | Groups | M9 bytes | M40 bytes | Change | Wins |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pilots | 4 | 22,101,314 | 22,100,102 | 0.0055% | 4 |
| Related | 13 | 81,961,796 | 81,955,483 | 0.0077% | 7 |
| Unrelated | 2 | 9,470,791 | 9,470,277 | 0.0054% | 2 |
| Single phones | 6 | 16,510,963 | 16,508,924 | 0.0123% | 4 |

Table 11. M40 was chosen on the separate 32-file selection sample. The public images use the same saved fields, order and framing for both methods. Positive changes favor M40.

The public sample was close to balanced overall. M40 saved just 6,313 bytes on the 13 related evaluation groups and lost on six. Smaller cells may still be biased, yet learning many intercepts from limited data can cost more than it saves. This weak transfer is why M40 remains optional.

### 14.2   Cost of an installed reader

| Model | Payload bytes | Encode (s) | Decode (s) |
| --- | ---: | ---: | ---: |
| PJA | 4,674,649 | 2.500 | 1.304 |
| M5 | 4,629,567 | 7.581 | 3.808 |
| M9 | 4,573,490 | 12.030 | 5.952 |
| M40 | 4,573,081 | 12.307 | 6.077 |

Table 12. Four serial, rotating-order trials summing two independent T01 files, 6,049,096 input bytes. Medians include process launches and codec I/O. One thread per process on an Intel Core i7-13700H under Windows x64. No field fitting, projection, wrapper or model selection.

M9 uses 65,536 sign entries and 262,144 hashed reference entries. The sign and projection state together occupy 2,659,752 bytes per component coding unit, excluding image buffers and the existing PJA state. The client ZIP with both engines and the projector is about 4.5 MB. Vision dependencies are extra. On a small archive the cost of preserving the reader can outweigh any incremental savings.

### 14.3   Conclusion and availability

The geometric result identifies an exact degeneracy between two sign features. The practical tests support three separate conclusions. Products beat a matched first-sign control. The full spatially weighted rectangle extension lost to a simpler magnitude-only version. A strong remaining signal in one camera population was sign imbalance. The ablations prevent attributing the entire system gain to the theorem.

The [repository](https://github.com/leac87/compression) contains the manuscript, executable and build sources, public-input checksums, formal development and aggregate study data. Private photographs are unavailable for independent replay. The code is experimental, supports trusted JPEG inputs and provides no archival safety or universal compression guarantee. External replication and review are welcome.

## References

[1] Y. Bravo. [PJA, packJPG Algorithm](https://github.com/YadeWira/PJA/tree/f73091dd138ad446ab3b0b1d9b14e93975505d6e). Release 0.9.16, revision f73091d, 2026. See the version 7 coefficient loop.

[2] D. R. Horn, K. Elkabany, C. Lesniewski-Lass and K. Winstein. [The design, implementation, and deployment of a system to transparently compress hundreds of petabytes of image files for a file-storage service](https://www.usenix.org/conference/nsdi17/technical-sessions/presentation/horn). USENIX NSDI, pp. 1–15, 2017.

[3] N. Ponomarenko, V. Lukin, K. Egiazarian and J. Astola. [ADCTC, advanced DCT-based image coder](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3). LNLA, Fig. 4, p. 3, 2008.

[4] PAQ8PX contributors. [JpegModel.cpp](https://github.com/hxim/paq8px/blob/a6e1bf1e1dca7964573fdca1c8d41814b3237521/src/model/JpegModel.cpp). Revision a6e1bf1, lines 324–348, 419–450 and 1328–1368, 2026.

[5] O. Miroshnichenko, M. Ponomarenko, V. Lukin and K. Egiazarian. [Compression of signs of DCT coefficients for additional lossless compression of JPEG images](https://doi.org/10.2352/ISSN.2470-1173.2018.13.IPAS-385). Electronic Imaging 30(13), IPAS-385, 2018.

[6] L. Guo et al. [Practical learned lossless JPEG recompression with multi-level cross-channel entropy model in the DCT domain](https://arxiv.org/abs/2203.16357). CVPR, 2022.

[7] A. Filippov, V. Rufitskiy, A. Karabutov and J. Chen. [Residual sign prediction in transform domain for next-generation video coding](https://doi.org/10.1017/ATSIP.2019.6). APSIPA Transactions on Signal and Information Processing, 2019.

[8] J. Lainema. [Transform sign compression in video encoding and decoding](https://patents.google.com/patent/WO2019185980A1/en). WO2019185980A1, paragraphs 161–171, 2019.

[9] J. N. Shingala et al. [Sign prediction in video coding](https://patents.google.com/patent/EP4508851A1/en). EP4508851A1, paragraph 34(b), 2025.

[10] J.-C. Hausmann and A. Knutson. [Polygon spaces and Grassmannians](https://arxiv.org/pdf/dg-ga/9602012#page=16). Section 6.1, arXiv dg-ga/9602012, 1996.

[11] A. Mandini and M. Pabiniak. [On the Gromov width of polygon spaces](https://arxiv.org/pdf/1501.00298#page=16). Section 4.1, arXiv 1501.00298, revised 2017.

[12] V. T. Khoi. [On the symplectic volume of the moduli space of spherical and Euclidean polygons](https://arxiv.org/pdf/math/0507281#page=6). Kodai Mathematical Journal 28, pp. 199–208, Proposition 3.1, 2005.

[13] H. Wu, X. Sun, J. Yang, W. Zeng and F. Wu. [Lossless compression of JPEG coded photo collections](https://doi.org/10.1109/TIP.2016.2551366). IEEE Transactions on Image Processing 25(6), pp. 2684–2696, 2016.

[14] OpenAI. [Sharp binary-information contraction on the discrete cube](https://github.com/openai/math/tree/main/preprints/Sharp-binary-information-contraction-on-the-discrete-cube-September-24-2026). Research manuscript and formalization materials, September 2026.

[15] H. Mahdavifar and A. Beirami. [The most informative bit and beyond: A proof of the Courtade–Kumar conjecture and multibit extensions](https://arxiv.org/abs/2609.26444). Section VI.B, Eqs. 27–28, arXiv 2609.26444, 2026.

[16] S. Della Pietra, V. Della Pietra and J. Lafferty. [Inducing features of random fields](https://arxiv.org/pdf/cmp-lg/9506014#page=15). Proposition 3.2, arXiv cmp-lg/9506014, 1995.

[17] O. Chapelle and L. Li. [An empirical evaluation of Thompson sampling](https://proceedings.neurips.cc/paper/2011/file/e53a0a2978c28872a4505bdb51db06dc-Paper.pdf#page=6). NeurIPS, Algorithm 3, 2011.

[18] B. Knoll and N. de Freitas. [A machine learning perspective on predictive coding with PAQ](https://arxiv.org/abs/1108.3298). Section 3.2.3, arXiv 1108.3298, 2011.

[19] Microsoft and contributors. [Lepton JPEG Rust port](https://github.com/microsoft/lepton_jpeg_rust/tree/ce9584042c4c23abd40e71af21f74992458b29d2). Revision ce95840. RPJA uses a modified local projection path.

[20] JPEG XL contributors. [libjxl](https://github.com/libjxl/libjxl/releases/tag/v0.13.0). Release 0.13.0, JPEG reconstruction mode.

[21] S. Agarwal and H. Farid. [A JPEG corner artifact from directed rounding of DCT coefficients](https://digitalcommons.dartmouth.edu/cs_tr/375/). Dartmouth Computer Science, Technical Report TR2018-838, 2018.
