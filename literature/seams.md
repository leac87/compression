# Boundary evidence for signs before the axis coefficients are known

**Independent source review · 13 December 2026.** This note covers the experimental optimizer separately from [the original four-field model](related-work.md). It refers to *src/signal.h* with SHA-256 starting **3cdf5c89b4895e7a** and the companion files in the [manifest](local-manifest.json). No image or benchmark run is involved.

## The important distinction is when the prediction is made

Boundary prediction in the transform domain is long established. The original PJA model already extrapolates both edges. Lepton predicts axis terms by reflected projections. PAQ8PX is a particularly strong antecedent because it maintains reflected projections while the current JPEG block is still incomplete. The optimizer tries to extract evidence for an **interior sign**, with its magnitude known and the current axes still unknown. It also corrects the probabilities of **axis signs** and the **DC residual sign** later. These are three distinct interventions.

### Interior sign evidence

Take either a left or an upper boundary. Call $i$ the frequency perpendicular to the boundary and $j$ the frequency parallel to it. Let $c_i(x)=\cos((2x+1)i\pi/16)$ for $i>0$, with $c_0=1/\sqrt 2$. For $j=1,\ldots,7$, define the projections in ideal units

$$N_p(j)=\sum_{i=0}^7(-1)^i n_{ij}c_i(p),\qquad
C_p(j)=\sum_{i=1}^7 a_{ij}c_i(p).$$

Here $n$ is the known adjacent block and $a$ contains just the already-signed interiors of the current block. Both use dequantized coefficients clipped to 16,383 in absolute value. The factor $(-1)^i$ presents the adjacent block in reflected coordinates. Its inward sample $p=0$ touches the current block. When the neighbor is absent the neighbor terms are zero.

Let $D_N^r=N_0-N_r$, $D_C^r=C_0-C_r$ for $r=1,3$ and $B=n_{0j}/\sqrt 2$. Apart from fixed point scaling, the seven individual votes are

$$D_N^1,\quad D_N^3,\quad N_0-C_0,\quad D_C^1,\quad D_C^3,\quad N_0-C_0-B,\quad N_0-B.$$

Three additional combinations are

$$D_N^1+D_C^1,\qquad 2(N_0-C_0)+D_N^1-D_C^1,\qquad D_N^3+D_C^3.$$

The signs and strength classes of these responses feed the adaptive logit correction. They are evidence, so the learner can change the direction and strength assigned to any one response. The same formulas apply after transposing row and column indices at the other side.

**Exactly which missing terms disappear?** Restricting to $j>0$ removes one axis and DC. In the normal differences the $i=0$ response is identically zero, including in the rounded integer tables. These channels therefore require neither axis. For a value projection at $j>0$ the unknown current $i=0$ term is missing, not canceled. $N_0-C_0$ retains the neighbor's known axis. Subtracting $B$ removes that contribution and compares two explicitly truncated projections. Future interior terms are still missing from **all** the current channels.

### Relation to older second-difference costs

For a fixed tangential frequency, the four consecutive projected samples in spatial order are $N_1,N_0,C_0,C_1$. Define two second differences spanning the boundary,

$$e_N=N_1-2N_0+C_0,\qquad e_C=N_0-2C_0+C_1.$$

Direct addition and subtraction give

$$D_N^1+D_C^1=-(e_N+e_C),$$

$$2(N_0-C_0)+D_N^1-D_C^1=e_C-e_N=(3N_0-N_1)-(3C_0-C_1).$$

The second expression is the same half-pixel extrapolation principle used for PJA edge prediction. The first measures a mismatch of slopes after changing the orientation of one block. The two expressions together reparameterize the pair of second differences in ideal arithmetic. Applying separate sign buckets and learned weights can give a different prediction from minimizing the sum of the two absolute errors. The identities hold exactly if $N_1$ and $C_1$ are defined by subtracting the *implemented* near differences from the corresponding implemented values. Separately rounded sample kernels or a complete PJA edge predictor need not produce identical integers.

### Tangential sign hypotheses

The additional three seam arrays apply first differences **along** the boundary. For each parallel frequency $j$, the seven live entries use

$$T_{jp}=\operatorname{round}\{32[c_j(p)-c_j(p+1)]\},\qquad 0\le p<7.$$

The eighth is padded with zero. In ideal arithmetic these arrays synthesize tangential differences of $C_0-N_0$, $D_C^1+D_N^1$ and $D_C^3+D_N^3$. The implementation rounds the normal kernels first, truncates the neighbor projection before tangential synthesis and rounds a kernel product for each current contribution. It maintains these arrays incrementally. For one possible current contribution $z$ and partial seam $A$, it takes the sign of

$$\sum_{p=0}^6(|A_p+z_p|-|A_p-z_p|)$$

and uses confidence buckets relative to the candidate norm and a scaled partial norm. These are applications of the earlier two-hypothesis primitive to a different signal. The first array still includes the known neighbor axis contribution. In the other two, differencing normal to the boundary removes the $i=0$ term and tangential differencing removes the $j=0$ term. The integer tables match the cosine formulas in [the table check](seam-audit.mjs). These seam arrays use a fixed side and neighboring blocks. The [reflection lemma for the original four fields](reflection.md) need not apply to them.

### Separate interventions on the axes and DC

* **Axis coefficients.** PJA already produces an integer edge prediction and a quarter-step value and uses sign, strength, neighboring signs, agreement and relative magnitudes. The optimizer takes the signed quarter-step value even when the integer prediction has rounded to zero. It further calibrates confidence using predictor-to-magnitude ratios, position, the existing counters' logits and, for luma, six projections from the now complete interior. The chroma correction uses available component signs. This changes a probability in a preexisting predictor.
* **DC residual.** PJA already computes a rounded estimate $p$ from extrapolated boundary differences and models the residual sign given spread, fractional remainder, neighboring signs and component context. The optimizer takes the already-coded absolute residual $x>0$ and step $t=2896 q_0 x$. Let $a_i$ be a boundary estimate after subtracting $2896q_0p$, with the integer reinterpretation and division specified in *level_sign*. Its clipped statistic obeys

$$\operatorname{clip}(a_i,-t,t)=\tfrac12(|a_i+t|-|a_i-t|).$$

  Its sum is therefore a two-candidate absolute-cost margin. The sign count $\sum_i\operatorname{sgn}(a_i)$ is the symmetric slope at zero displacement. The code also uses the sum of the discarded tails, separate and combined side statistics, the prior logits and the existing sign contexts. The probability pertains to $DC-p$, which can have a different sign from $DC$.

## Claim chart for the seam experiment

| Primary evidence | Prior mechanism | Narrow comparison |
| --- | --- | --- |
| [Lakhani, ICIP 2007, pp. IV-190–191, equations 5–7 and following paragraph](https://vigir.missouri.edu/~gdesouza/Research/Conference_CDs/IEEE_ICIP_2007/pdfs/0400189.pdf#page=3) | Obtain the one-dimensional transform of an edge from a row or column of the two-dimensional DCT. Reflect the neighboring response by changing signs at odd indices. The article also mentions taking differences within a block. | This is directly the algebra behind $N_0-C_0$. That codec codes interiors without prediction, then predicts the axis coefficients and finally DC. The pre-axis use for interior sign probabilities is the important change. |
| [Ashizawa and Yamatani, IEICE Japanese edition J91-A(8), 2008, pp. 808–816](https://search.ieice.org/bin/summary.php?abst=j&category=A&id=j91-a_8_808&lang=N&year=2008) | DCT coefficient prediction through higher-order derivative matching. | Title and public record only. The exact stencils and entropy-coding schedule remain unresolved. This is a reason to avoid broad derivative-priority claims. |
| [Horn et al., Lepton, NSDI 2017, §3](https://www.usenix.org/system/files/conference/nsdi17/nsdi17-horn-daniel.pdf#page=5), [implementation of compute_lak](https://github.com/dropbox/lepton/blob/f34c7f42d2e0d688239cb880648dc152713c4eae/src/vp8/model/model.hh#L1033-L1071) and [sign contexts](https://github.com/dropbox/lepton/blob/f34c7f42d2e0d688239cb880648dc152713c4eae/src/vp8/model/model.hh#L1110-L1121) | Axis prediction uses the neighbor's odd-frequency reflection and subtracts current contributions. The predicted edge supplies sign and magnitude contexts. | This is another direct precursor to projected boundary evidence. Its interior signs use a shared counter. |
| [PAQ8PX, JpegModel.cpp lines 418–450](https://github.com/hxim/paq8px/blob/a6e1bf1e1dca7964573fdca1c8d41814b3237521/src/model/JpegModel.cpp#L418-L450), also [partial inverse-transform features](https://github.com/hxim/paq8px/blob/a6e1bf1e1dca7964573fdca1c8d41814b3237521/src/model/JpegModel.cpp#L255-L297) | Reflect north and west coefficients into two sums and subtract the current block's decoded coefficients as they become known. The weights are 185 at zero and $16(16+i)$ otherwise. It also computes pixel-domain statistics. | This already combines neighboring information with a partial block for ongoing JPEG prediction. The ordinary JPEG bit order, heuristic kernel, availability of axis terms and modeled symbols differ from the optimizer. A comparison to Lepton alone would miss this precedent. |
| [PJA v0.9.16 kernels](https://github.com/YadeWira/PJA/blob/f73091dd138ad446ab3b0b1d9b14e93975505d6e/pas/pjamodel.pas#L1217-L1233), [quarter-step prediction](https://github.com/YadeWira/PJA/blob/f73091dd138ad446ab3b0b1d9b14e93975505d6e/pas/pjav7c.c#L251-L257), [edge sign path](https://github.com/YadeWira/PJA/blob/f73091dd138ad446ab3b0b1d9b14e93975505d6e/pas/pjav7c_loop.h#L377-L449) and [DC sign path](https://github.com/YadeWira/PJA/blob/f73091dd138ad446ab3b0b1d9b14e93975505d6e/pas/pjav7c_loop.h#L456-L531) | The edge response already uses $3B_0-B_1$ and the DC estimates use $5B_0-B_1$. Multiple sign contexts are already present. | The later correction must be measured incrementally. Crediting the extrapolation or the full axis and DC gain to a new predictor would conflate the code paths. |
| [Filippov et al., 2019, pp. 5–7, Fig. 8 and subsequent transform-domain construction](https://doi.org/10.1017/ATSIP.2019.6) | Test boundary values for competing residual signs, including the absolute error of neighbor extrapolation. Transform-domain scoring can use orthogonal-transform preservation of squared error. | The formula for one side already involves $e_N$ up to sign. Squared residual energy is invariant under an orthonormal change of basis. Absolute cost generally is not, so adding absolute projected values and adding absolute sample differences are different decisions. |
| [ByteDance, US20250234008A1, Fig. 8 and ¶¶0092–0093](https://patents.google.com/patent/US20250234008A1/en), [Alibaba, US20260019643A1, Figs. 6A–B](https://patents.google.com/patent/US20260019643A1/en), [Tencent, US20260323019A1, ¶¶0066–0067](https://patents.google.com/patent/US20260323019A1/en) | Second-derivative costs, directional predicted boundary residuals and sign selection by boundary gradients are all documented. | These publications preclude a broad claim to the cost family. The screened passages do not give the full causal seven-vote, three-combination and tangential construction. More details in the [patent chart](patents.md). |

### Learning from the probability as well as the error

For a logistic probability $p=\sigma(w^Tx)$, the diagonal second derivative of a binary negative log likelihood is $x_i^2p(1-p)$. It equals $p(1-p)$ for one active signed unit vote. In the reviewed *src/relation.h*, the increment to the age of an active feature is the nearest integer to $4096p(1-p)$, where $p$ is the coded fixed-point probability. An accumulated and capped age indexes a quantized reciprocal schedule. The update uses the signed prediction error. This is an inexpensive curvature-based schedule. It is an approximation because probabilities, bins and parameter changes are quantized and cross-feature curvature is omitted. With shared indices its per-occurrence accounting need not equal a diagonal Hessian over the aggregated feature vector.

[Chapelle and Li, NeurIPS 2011, Algorithm 3](https://proceedings.neurips.cc/paper/2011/file/e53a0a2978c28872a4505bdb51db06dc-Paper.pdf#page=6) already add the sum of $x_i^2p(1-p)$ to each feature's precision in a diagonal approximation for regularized logistic regression. Their batch parameter fit and sampling objective differ from the present streaming reciprocal update. [Knoll and de Freitas, 2011, §3.2.3](https://arxiv.org/pdf/1108.3298#page=13) describe adapting a logistic mixing stage with an extended Kalman filter in PAQ8. These are reasons to credit previous work on both the statistic and second-order adaptation in compression. The implementation choices and their measured effect remain testable.

### What the controls can establish

Mode 25 suppresses the extra tangential margins. Mode 26 suppresses the value kernel. Mode 28 drops the longer normal difference. Mode 29 suppresses both normal-difference kernels. Mode 27 retains the interior intervention and bypasses **both** the new axis and DC sign paths in the reviewed integration. Suppressing a kernel can affect several derived votes in several phases. For example, a zero near kernel leaves a value term in the half-pixel combination. These comparisons are ablations of available evidence, not independent contributions that sum to a total.

The reviewed mode 9 also changes the learning-rate calculation, model precision and number of slots, and adds reference-strength terms where a reference exists. A mode 9 versus mode 5 size difference alone cannot attribute savings to the seam. For that purpose compare variants with the same learner and reference calibration. A useful additional control is a PAQ-style weighted value projection at the same event order, followed by an axis-free near derivative and then the longer and tangential evidence. Separate the axis and DC switches to isolate the incremental confidence corrections.

**Scope of possible distinction.** The exact combination of pre-axis response timing, normal offsets 1 and 3, separate value channels with and without the known neighbor axis, mixed tangential hypotheses and post-magnitude probability calibration was not located in the material screened. Its separate ingredients have strong precedents. Report the measured increment from each matched implementation and cite those precedents.
