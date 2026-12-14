# Exact byte choice and the strongest baseline tested

The [original experiment](../budget-lab/notes/Engineering.md) used 19 related still pairs from 17 groups and two controls. The decoder knows the aligned reference sign triples and which positions to use. An adaptive arithmetic coder stores all selected target triples. A partition of the eight possible reference triples selects the coding context. This study is retrospective and concerns one component. It pays no cost for acquiring, registering or transmitting the reference, masks and remaining JPEG data.

## 1. A head-to-head test

[Forchhammer, Wu and Andersen](https://backend.orbit.dtu.dk/ws/files/4108120/Forchhammer.pdf#page=3) explicitly describe adaptive context quantization by the ideal code length determined from counts. We use that principle with our own eight-symbol half-count model and the same packet overhead. We search all 4,140 partitions in both approaches. The baseline is a matched implementation of the criterion. It does not replicate their binary-source optimizer.

For target counts $n_y$ in one cell and $m=\sum_y n_y$, the ideal length in bits is

$$
 L=\sum_{j=0}^{m-1}\log_2(8+2j)-\sum_y\sum_{j=0}^{n_y-1}\log_2(1+2j).
$$

The baseline minimizes the sum of these lengths plus $8[42+3(k-1)]$ bits for $k$ cells. The exact method minimizes actual byte counts including padding and the same headers. Each produces the selected packet, and both use identical stream encoding and caching.

| Maximum labels | Ideal selection, actual bytes | Exact minimum | Difference |
|---|---:|---:|---:|
| 1 | 559,708 | 559,708 | 0 |
| 2 | 502,422 | 502,422 | 0 |
| 3 | 470,650 | 470,650 | 0 |
| 4 | 447,466 | 447,465 | 1 |
| 5 | 430,594 | 430,593 | 1 |
| 6 | 419,278 | 419,277 | 1 |
| 7 | 409,495 | 409,494 | 1 |
| 8 | 400,970 | 400,969 | 1 |

All five nonzero cells come from **one pair, T07_02**, with the same two alternatives. The baseline chose four cells for 7,742 bytes. The exact optimum used three cells for 7,741. At cap two there was a different tied choice on one pair. Controls gave zero byte difference at every budget. See the [interval-certified rankings](../results/ideal.json). The 10.94% saving from increasing the context budget from two to four labels is essentially available to both methods.

The [ten-pass comparison](../results/head-to-head.json) timed all eight budgets on all 19 related pairs from in-memory triples after a complete warm-up. Order alternated and output checks occurred outside the timer. The same JS runtime and machine ran both. Median times were **542.1 ms ideal and 595.4 ms exact**. The exact guarantee cost 9.8% more in this measurement. The [previous 16.9-fold result](../budget-lab/results/timing.json) compared against generating all 255 possible streams per pair. It cannot support a speed claim against the count-based alternative. No comparison with a production codec is implied.

## 2. The 47-symbol reversal

Let the first 22 reference symbols be zero and the remaining 25 be one. In the first group all targets are zero except for two ones. In the second group every target is one. The eight-symbol model starts each symbol with weight one, then updates by two. Only two symbols occur. Positions in the table are numbered from **one**.

| Ones in first group | Pooled bits | Separate bits | Pooled packet | Split packet |
|---|---:|---:|---:|---:|
| 2 and 7 | 64 | 25 and 15 | 50 bytes | 51 bytes |
| 7 and 8 | 65 | 24 and 15 | 51 bytes | 50 bytes |

Both joint histograms have counts $(20,2,0,25)$. A pooled packet costs 42 bytes plus one padded stream and a split packet costs 45 plus two separately padded streams. The pooled size is $42+\lceil S/8\rceil$, with $S$ including termination. Both histograms determine exactly the same ideal costs. The reversal comes from how the coder finishes within a byte.

**Conclusion.** For this coder, no deterministic function of the joint histogram alone can always select a shortest packet. Indeed either choice loses on one row. Even random choice based only on the histogram incurs at least half a byte of worst-case expected excess on this pair, since the two expected losses sum to one byte. With only two occupied reference symbols all partitions induce one of these two groupings. Extra empty streams add cost. This gives a small explicit witness. No minimality in sequence length is claimed.

[Lean](../formal/Reversal.lean) verifies the histogram equality, six exact bit lengths with termination, both packet price comparisons and the deterministic impossibility statement for the two competing rules. It models half-open integer ranges with a checked failure flag. It does not prove the JS implementation correct. [An independent C# calculation](../src/Packets.ps1) embedded in PowerShell reproduces the witness and all [5,355 lengths](../results/integer-replay.json) via exact integer arithmetic. [The generator](../src/witness.mjs) verifies restoration. This is a coder-specific result. Other termination conventions, alphabets, interleaving or headers can change it.

## 3. A two-sided check on the pruning rule

The existing encoder uses a one-sided lower bound. We independently derived a bracket in both directions to test it and quantify the remaining ambiguity. The following assumes this 32-bit update and $1\le m<900000$. An empty cell emits one byte directly.

Before each update, the normalized width $R$ exceeds $2^{30}$. Both floor errors in a difference of floors together change $Rf/T$ by strictly less than one count, with $f$ the symbol frequency and $T$ the current total. Relative error has magnitude below $z=T/(2^{30} f)$. Because $T\le2m+6$, the bound $|\log_2(1\pm z)|\le1.5z$ follows by the mean value theorem. For each symbol the reciprocal odd counts sum to at most $1+H_{m-1}/2<9$, where $H$ denotes a harmonic number and $H_0=0$. Summing gives an absolute log-cost error less than

$$
 e_m=108(2m+6)/2^{30}<0.182\ \text{bits}.
$$

Each renormalization doubles the width and accounts for one emitted or deferred bit. The final width belongs to $(2^{30},2^{32}]$ and termination adds two bits. Telescoping the widths gives

$$
 L-e_m<S\le L+2+e_m .
$$

After byte rounding there are **at most two consecutive possible lengths per cell**. The existing lower bound with its one-third-bit allowance is therefore conservative. [The independent test](../src/ideal.py) uses a directed integer bound on $L$ and adds its numerical uncertainty on both sides. Of 4,845 cells on related pairs, 3,641 had a single possible byte length and 1,204 had two. Every actual length fell inside its bracket.

This also gives a simple guarantee for a histogram-only alternative. Minimize the sum of the lower byte bounds including exact headers. The chosen partition can lose at most one byte per ambiguous selected cell against the true optimum, hence at most $K$ bytes per packet for budget $K$. Its own upper bound minus the global minimum lower bound certifies this. The ideal-length baseline in section 1 minimizes unrounded cost, so the two alternatives should not be conflated.

## 4. Attribution

The predictor estimate, the theorem bounding it, the number of contexts, the choice of context partition, and the probability coder are separate interventions. Maximizing fitted information led to a 181-byte improvement over the leading estimate at two labels. The fitted filter preserved the fitted optimum but excluded all byte-minimizing solutions on six of 19 pairs at that budget. The packet guarantee instead uses coder arithmetic. None of these numbers measures an effect of the mathematical theorem on a whole JPEG archive. The earlier whole-file gains cannot be assigned to the theorem on the basis of this experiment.
