# What the math changes in an encoder

## 1. A direct connection, with a limit

Under ideal log-loss coding, knowing the feature reduces average target cost from $H(Y)$ to $H(Y\mid F)$. The gain is exactly $I(F;Y)/\ln 2$ bits per target. If $F$ is a deterministic function of a reference the decoder already has, and the chosen rule is known, feature labels need no additional per-target transmission. A cap on $K$ limits how many distinct contexts the predictor can use. It does not charge the encoder one bit per target whenever $K=2$.

Our mathematical result bounds the error of a cheap estimate of this ideal gain. One concrete example from pair T01_02 illustrates its relevance. The variance score chose majority of three reference signs. Exact fitted information chose the middle sign. The resulting conditional packets were 16,012 and 15,908 bytes. The latter also attained the byte optimum. The theorem did not force that choice. Exact scoring chose it, and the new bound retained all 128 candidates on this particular pair.

In the aggregate on the 19 related pairs, the leading approximation used 502,849 bytes, exact fitted information used 502,668, empirical training information used 502,462, and minimizing actual packet length gave 502,422. The 181-byte difference between the first two comes from just three pairs and amounts to **0.036%**. The previous whole-file savings came from predicting aligned JPEG coefficients across photos. This study has not changed those archives.

## 2. Solving the fixed-source budget problem

A reference sign triple has eight possible values. For deterministic features, group the values into at most $K$ nonempty cells. The cost of a cell $S$ for information optimization is $p(S)H(Y\mid X\in S)$. The weighted sum is conditional entropy. For a fixed joint law of $X,Y$, allowing randomized labels does not improve the best information because the objective is convex in the assignment channel. This does not extend automatically to either signed approximation error.

For any additive cell cost $c$ and exactly $k$ nonempty cells, use

$$
 L(A,k)=\min_{\min A\in S\subseteq A}\{c(S)+L(A\setminus S,k-1)\}
$$

with empty zero base case and infeasible states at infinity. This is standard subset dynamic programming. For $d$ states the basic cost is $O(K3^d)$ after computing cell scores. A header depending on $k$ may be added before taking the minimum over $k\le K$. We cross-checked against all 4,140 partitions. When $K=2$ there are 128 choices including the constant, up to exchange of label names.

[The integer verifier](../src/certify.mjs) uses outward logarithm intervals at scale $2^{176}$. Each winning lower bound must exceed every other upper bound, with the constant alone handled separately. The [certificates](../results/certificates.json) report an index in [the partition list](../src/partition.mjs), masks, endpoints and a runner-up gap. They cover the information optimum under the fitted product channel and the observed training joint table. For the fitted law they also cover the best leading score and the extrema of the two signed errors over deterministic features. In the file `over` denotes maximizing $R$ and `under` denotes maximizing $-R$. These names track the position of true information relative to the approximation. The field `MI` is in nats. All caps 1 through 8 were checked separately on 21 pairs.

## 3. What Lean proves about skipping candidates

For any fixed conditional input law $P$ and permutation $\pi$, write $A_i$ for observations before $i$. Let $\Delta_i(A_i,\mu_i)$ be the information increment for the next copy of one repeated sign, at input mean $\mu_i$. Reuse the history comparison and keep the actual prior in each increment. Output entropy subadditivity gives the other side.

$$
 \sum_i 2\psi(r_i\mu_i)\le D(P)
 \le \sum_i2\psi(r_i)-2\sum_i\Delta_i(A_i,\mu_i).
$$

All permutations are valid separately for each cell. Because $2I(F;Y)=E_F D(P_{X\mid F})-D(P_X)$, the common final term cancels across candidate rules. A candidate whose weighted upper bound lies below an incumbent's weighted lower bound cannot win. See [Budget.lean](../formal/Budget.lean), especially `cell_interval` and `screen_rule`. The Lean definition reports bits. The comparison is unchanged by common positive scaling.

Each of the following columns counts candidate partitions still eligible for exact scoring, summed across 19 related pairs. The middle two columns use the leading score and a global error allowance. The last two use conditional intervals with the same marginal lower bound. The penultimate upper bound multiplies fair repetition increments by the marginal variance. The final column keeps the true prior in the repeated-input comparison.

| Maximum labels | Candidates | Earlier $t^2$ | Sharp unrestricted $M$ | Variance by cell | Prior by cell |
|---|---:|---:|---:|---:|---:|
| 2 | 2,432 | 1,700 | 1,183 | 958 | 899 |
| 4 | 53,105 | 35,519 | 21,591 | 2,401 | 1,768 |
| 8 | 78,660 | 48,067 | 15,878 | 19 | 19 |

The last rule retained every fitted winner. The integer replay and the numerical comparison agreed on the identities of every surviving partition by SHA-256. We evaluated all candidates in this test. The repeated-input calculations have a cost, and no speed claim follows from these counts. More importantly, among the survivors the smallest two-label packet still exceeded the true byte optimum on 6 of 19 pairs by 71 bytes total. At four labels it missed on 7 pairs by 479 bytes total. [The comparison](../results/screen.json) includes each pair. This is direct evidence against using the fitted theorem as a guarantee on practical storage.

## 4. Actual packets at every budget

We reused the previous still-only screen. It rejected whole scenes with motion metadata, movie indicators or large suspicious suffixes. There are 12 primary pairs across ten groups, seven transfer pairs and two unrelated controls. All 21 regenerated public profiles matched their previous SHA-256 values. The 19 related pairs contain 1,563,464 target triples. They are retrospective and some share a photograph.

We take the same two orientations, filtered nonzero locations and checkerboard training split as the earlier work. Agreement frequencies on the training split define three independent binary channels. A second training objective uses the entire observed eight-by-eight training table. The actual encoder may inspect the whole target to choose a partition, pays for its identifier and transmits **all** target triples. The training choices are diagnostics, not held-out estimates of archive savings. This packet format differs from the previous split-stream experiment.

The decoder has the aligned reference triples and valid positions. The packet carries a four-byte marker, four-byte sample count, two-byte rule index, 32-byte digest of reference and target, and three-byte lengths for all but the last cell stream. Each cell has a separate adaptive arithmetic stream with initial count one per symbol and update two, equivalent to half-count smoothing for the eight possible targets. Selection and framing add $42+3(k-1)$ bytes per packet. The format covers neither alignment nor masks, magnitudes, residual image data, reference storage or JPEG metadata.

| Label cap | Related, bytes | Unrelated, bytes | Streams actually built through this cap, related |
|---|---:|---:|---:|
| 1 | 559,708 | 31,694 | 19 |
| 2 | 502,422 | 31,694 | 61 |
| 3 | 470,650 | 31,694 | 121 |
| 4 | 447,465 | 31,694 | 181 |
| 5 | 430,593 | 31,694 | 228 |
| 6 | 419,277 | 31,694 | 267 |
| 7 | 409,494 | 31,694 | 298 |
| 8 | 400,969 | 31,694 | 324 |

A cap allows fewer cells. Some winners do use fewer. Going from one to two bits of reference context saved **54,957 bytes, or 10.94%** of these conditional streams. The unrestricted eight-state lookup did best in aggregate. The two unrelated controls gained nothing. The [exhaustive experiment](../results/streams.json) checked 201 distinct packets including baseline policies. A separate [bounded search](../results/byte-bounds.json) matched the winning sizes and canonical tie choices from exhaustive enumeration for all 168 pair–cap combinations and [decoded every selected packet](../results/restores.json).

## 5. A different, safe test for actual bytes

The [byte bound](../src/bytes.mjs) is an engineering result for [this coder](../src/packet.mjs). It does not invoke the extremal information theorem. For a cell with $m$ symbols and counts $n_y$, the ideal arithmetic cost in bits under the specified half-count model is

$$
 L=\sum_{j=0}^{m-1}\log_2(8+2j)
   -\sum_y\sum_{j=0}^{n_y-1}\log_2(1+2j).
$$

It depends only on counts, so all 255 nonempty cell masks can be evaluated from one joint histogram. Actual bytes also depend on integer rounding, finalization and padding. The following proof allows pruning without simulating every stream.

**Finite precision.** Before a symbol the normalized integer interval width $R_0$ exceeds $2^{30}$. Indeed otherwise one of the low-half, high-half or middle-half rescalings would still apply. Updating at frequency $f$ and total $T$ leaves width at most $R_0 f/T+1$, by subtracting two floors. The relative excess is at most $T/(2^{30} f)$. Thus total reduction of the apparent bit cost due to rounding is bounded by

$$
 \frac{1.5(1800006)}{2^{30}}\cdot 8\cdot16<\frac13\ \text{bit}.
$$

Here $1/\ln2<1.5$, stream length is below 900,000, and the reciprocal odd counts for each symbol sum to at most $1+\ln(900000)<16$. Products in the interval update are below $2^{53}$ and are exact integers in binary64. A nonintegral positive quotient of such a numerator by $T$ lies at least $1/T$ from an integer and cannot round across it, since the maximum rounding error is smaller than $1/T$.

Each rescaling doubles the width. If there are $s$ rescalings, the final normalized width exceeds $2^{30}$, starting from $2^{32}$. Telescoping gives $s>L-1/3-2$. The termination rule resolves every delayed bit and adds two bits before byte padding. The payload therefore needs at least $\lceil (L-1/3)/8\rceil$ bytes and at least one byte.

**Directed table.** The code scales logarithms by $2^{26}$, with 4,096 intervals on $[1,2]$. Each tabulated endpoint is a lower bound within two units, by a rational log series. A chord of the true logarithm is a lower bound by concavity. Its interpolation error is at most $1.5/(8\cdot4096^2)$ from the second derivative, or $0.75$ scaled units. The final floor loses less than one unit. Four units therefore suffice for an upper allowance on each interpolated log. Lower logs in the first sum and upper logs in the subtracted sum give a conservative cost. All table and prefix-sum operations used after tabulation fit exact binary64 integers or dyadic divisions within the stated size limit.

**Search.** Add the exact header to these cell bounds. Visit candidate partitions in increasing lower bound for each exact cell count, starting with the winner at the previous cap. Reuse compressed cells. Skip a partition only if its bound is strictly greater than the best known bytes. Keep ties and prefer the earliest canonical index. The resulting winner is exact for the entire finite packet family. No prior about the image or independence of the flips is required.

**Timing.** The [timing harness](../src/timing.mjs) compares encoding all 255 cell streams per pair with the safe bounded search, each returning packets for **all eight caps**. It alternates order, warms on one pair, works from in-memory ordered triples and checks identical packet bytes and restoration outside the timer. Across three passes on 19 related pairs, median accumulated times were **10.640 s and 0.630 s** on this machine, a ratio of **16.9**. The [ledger](../results/timing.json) includes hardware, runtime and each pass. Both use the same JavaScript arithmetic coder. File I/O, module initialization including the static log table, alignment, sign extraction and full JPEG processing are excluded. The full comparison deliberately builds all candidate cell streams. A different implementation could make that baseline faster. This ratio is local to the measured search.

## 6. What could change an archive

For each restored anchor the decoder can derive reference features only after reconstructing alignment and positions. A complete archive must pay those costs and the cost of every other coefficient and file structure. A meaningful next test would integrate the bounded search into the existing encoder, compare it with its current full-reference prediction under the same time budget, freeze choices, and evaluate previously unseen groups with exact byte recovery. The relevant quantity is the difference against the current conditional codec on the same whole files. Multiplying the packet percentage by the JPEG size would be invalid.
