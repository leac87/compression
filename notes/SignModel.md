# Predicting JPEG signs across block boundaries

The earlier mode 5 models the signs of interior luminance coefficients inside a partially decoded block. Mode 9 adds evidence from the left and upper blocks. It also learns corrections for the signs of axis coefficients and DC residuals in all components. The interior chroma path is unchanged. These are changes to the entropy probabilities. The quantized values, decoding order, reference maps and archive framing are preserved. Everything needed for a correction is available to the decoder at the same coding step.

## Why the missing axes matter

The source codec transmits interior ACs before coding row zero, column zero and DC. At the left boundary, fix the frequency parallel to the seam and consider the eight basis functions across it. Write their unscaled cosine value at position r as

    c_i(r) = cos(pi i (2r+1) / 16),   i = 1,...,7.

The same calculation applies at the top with directions exchanged. Reflection gives the factor (-1)^i for a basis contribution from the far side of the previous block. The constant basis is normalized by 1/sqrt(2).

[signal.h](../src/signal.h) keeps three responses for each nonzero tangential frequency at both boundaries. The first uses c_i(0). The others use c_i(0) − c_i(1) and c_i(0) − c_i(3). The weights in the source are those values times 256, rounded to integers. The two differences have exactly zero response to the missing constant across the seam. They therefore remain interpretable before the current axis coefficient has been transmitted. Reflecting the coordinate also reverses the derivative direction, so comparisons between the sides include sums of their inward differences. A value comparison uses a subtraction instead.

The previous block is available in full. For the current block only earlier interior signs and magnitudes are accumulated. Unknown interior terms are absent. The value channel is a proxy with a missing axis. The learner sees separate versions with and without the prior block’s mean along this dimension. Dequantized amplitudes used in these features are bounded at 16,383. This bound never changes the coded coefficient.

The nearest responses can also be expressed with familiar second differences. Let N1, N0, C0, C1 be four consecutive projected samples, with N0 and C0 on opposite sides of the seam. C denotes the current partial reconstruction. Set D_N = N0 − N1, D_C = C0 − C1, e_N = N1 − 2N0 + C0 and e_C = N0 − 2C0 + C1. Then

    D_N + D_C = −(e_N + e_C)
    2(N0 − C0) + D_N − D_C = e_C − e_N.

The second expression is the familiar extrapolation of each side by half a sample, up to a constant scale. These identities hold before integer rounding. This implementation draws on that geometry before axis coding and learns from the responses separately. Mode 28 tests the incremental value of the longer difference. Mode 25 tests the additional nonlinear tangential vote.

## Evidence across frequencies

A second transform combines the seven responses along the seam. Its first-difference basis is the nearest integer to

    64 sin(pi (r+1)j / 8) sin(pi j / 16).

Here r runs over the seven intervals and j over the nonzero tangential frequencies. For normal-difference channels this removes both unknown axis terms and DC. Future interior ACs still contribute uncertainty. The value channel retains sensitivity to the missing normal constant. The stored signed residual A is updated after each sign. Before that update, a positive version z of the known magnitude would give A+z. The competing candidate gives A−z. The feature is the signed difference

    sum_r ( |A_r + z_r| − |A_r − z_r| ).

Separate bins normalize that difference by the candidate mass and existing residual mass. Other inputs include frequency, coefficient size, block density, projected strength and local coefficient energy. The learned correction may invert a vote. This procedure does not commit to any individual sign before consuming its arithmetic-coded bit.

## Training while coding

[relation.h](../src/relation.h) retains the older single-sign, product, pooled-sign and spatial features and adds the new ones. [adapt.mjs](../scripts/adapt.mjs) installs the hooks in the pinned PJA coefficient loop. The underlying predictor first supplies a probability, including the existing cross-image estimate where applicable. A sum of signed weights adjusts its log odds. Mode 9 keeps three extra bits of precision in each weight. Its cumulative learning-rate statistic adds the nearest integer to 4096 p(1−p) per observation, where p is the final probability of a negative value on a 0 to 1 scale. An uncertain sign contributes up to 1,024 units. Each weight uses its own capped statistic.

Axis-sign inputs include the original PJA quarter-quantum estimate, the two existing probability estimates, previous axis signs and the seam responses. For the DC residual sign, mode 9 compares each available boundary estimate with the unchanged PJA trimmed-mean prediction. It clips the individual residuals at the known magnitude before pooling them, and learns from their ranks, the remaining tail, the fractional part of the original predictor and neighboring signs. The old predictor receives its own update after coding the bit. The adaptive sign model learns from the final prediction. No weights, labels or side information are transmitted. Model state is reset with each component coding unit, including the same reset at band boundaries in both directions.

## What the controls measure

| Mode | Change relative to 9 |
| --- | --- |
| 29 | Set both new normal-difference kernels to zero. Mixed responses keep their value terms. |
| 28 | Set the longer normal-difference kernel to zero. |
| 27 | Keep the new interior predictor and use the old axis and DC sign paths. |
| 26 | Set the new value-projection kernel to zero. |
| 25 | Remove only the additional tangential synthesis votes. |

All five retain the original PJA boundary predictors and mode 5 spatial features. In particular, mode 29 still has gradient evidence from the older model and still uses the original edge estimate. It measures the incremental effect of the two new derivative channels in this implementation. The controls overlap and their savings cannot be summed. Mode 5 versus 9 measures the whole change, including calibration and training changes.

The idea of using neighboring DCT projections has prior art. A gain against mode 29 tests whether adding these channels helped the present implementation. That comparison cannot prove global novelty or universal superiority.

## Bounds and implementation checks

The release allocates 65,536 learned entries and space for 320 active signed features. The upper bound for an interior sign is 273 active votes. The components of that bound are 91 preexisting spectral votes, 36 preexisting spatial votes, 138 additional seam votes and 8 calibration votes for a projected reference. Axis and DC signs use fewer. The largest possible key is 53,755. Every feature value is zero or ±1. Zero votes are omitted. The largest absolute sum is bounded by 273 × 1,120,000, below the signed 32-bit limit.

Probabilities entering the arithmetic coder stay in the inclusive interval 1 to 65,535. An adjusted logit uses the same clamped squash table as PJA. Its outputs are multiples of 16 between 16 and 65,520. A zero correction leaves the supplied probability untouched. The largest product in the learning step is bounded by 65,535 × floor(2^24 / 536) = 2,051,245,500. The capped information total indexes a 4,096-entry reciprocal table. Both estimates fit in signed 32-bit arithmetic. The DC model uses signed 64-bit accumulators for boundary residuals and normalization. AVX2 is restricted to integer accumulation for the existing spatial vote, with the ordinary loop retained for machines without that feature.

On the Windows x64 build, the projection state uses 2,121,824 bytes. The sign state grows from 264,968 to 537,928 bytes. The two together use 2,659,752 bytes per active component coding unit. Other image buffers, the PJA model and executable storage are additional costs. The regular code allocates and initializes the state in the same place for encoder and decoder.

The original PJA archive reader and the new entropy stream remain incompatible. Use the exact RPJA mode recorded in the archive. This research code has been tested on selected JPEGs. Its range tests and lossless round trips do not establish correctness for every input.
