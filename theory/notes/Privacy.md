# How much can a feature reveal while hiding each sign?

This is a second way to state a consequence of the same history comparison. It connects the math to [perfect sample privacy](https://arxiv.org/abs/1904.01711), where the released feature must be independent of each individual input. It is a statement about a probability model. It offers no privacy guarantee for actual photos, faces, locations, or other information outside that model.

## A closed expression for noisy targets

Let $X$ consist of $m\ge1$ independent fair signs and $Y$ be their independent noisy versions, with arbitrary fixed $0<r_i\le1$. Let $F-X-Y$ and require $F$ to be independent of each $X_i$ separately. It may use private randomness. In the notation of [the main proof](Budget.md),

$$
 \boxed{\max_F I(F;Y)=\sum_i\psi(r_i)-C([m]).}
$$

The smallest label alphabet that attains this value has $2^{m-1}$ elements, **even for unequal reliabilities**. This optimization differs from maximizing the general signed error. In the latter, the full subset can lose to another subset when the reliabilities vary.

**Proof.** Every conditional input has zero mean in every coordinate. The chain inequality at these priors gives $I(X;Y\mid F=f)\ge C([m])$ for each positive-weight label. The Markov property gives

$$
 I(F;Y)=I(X;Y)-I(X;Y\mid F).
$$

The first term is $\sum_i\psi(r_i)$ by uniformity. The bound is attained by reporting all adjacent products $X_iX_{i+1}$. These identify an antipodal pair. Each conditional law repeats a common fair sign with fixed flips, attaining the comparison. The single-letter case uses the empty label.

For equality, place any two signs first in the conditional comparison. Every increment must be tight because the fair repeated-sign increments telescope in every order. The second increment forces $|E[X_iX_j\mid F=f]|=1$ by strict monotonicity of $\psi$ on nonnegative arguments. Therefore each conditional law is supported on a single pair of opposite words with equal weights. Covering all $2^m$ inputs takes at least $2^{m-1}$ labels. For $m=1$ the result follows directly from individual independence. $\square$

For a three-sign example at $r_i=1/2$ the maximum is about $0.119759$ bits. The feature needs two bits of label capacity. The unrestricted one-bit signed-error computation in this project allows a nonuniform input, so its extremizers need not be feasible here.

## What the formal proof covers

[Hidden.lean](../formal/Hidden.lean) checks the upper bound for individually centered conditional laws on active channels and the existence of a fitting finite binary construction at the specified rates. In the code the zero score condition is equivalent to zero conditional means on every active coordinate. The scalar expression on the right uses twice nats, and the code converts information in bits to that scale. The mask construction permits duplicated conditional rows. Identifying the adjacent-product labels, matching the fair cube source, proving necessity of the cardinality, and translating this statement into privacy terminology use the arguments above.

## How much of this is already known?

The release rule itself is old. For a binary alphabet, consecutive modular sums in [Rassouli, Rosas and Gündüz, PDF p. 25](https://arxiv.org/pdf/1904.01711#page=25) are exactly these adjacent products in sign notation. For noiseless observations the displayed optimum reduces to $(m-1)\ln2$. That special case and its attainment should be credited. Their broader framework also covers a latent target. The candidate result worth checking is the explicit **heterogeneous noisy-target value together with its equality condition**, which we present as a corollary of the main argument. A generic linear program may already compute the correct answer at any one fixed dimension. We did not establish independent publication priority for this corollary.
