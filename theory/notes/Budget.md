# What changes when the feature has only K labels?

**Revised research draft · 13 December 2026.** All logarithms are natural. We study a worst-case approximation error, then solve a different, operational problem for a fixed source in [the encoder study](Packets.md). Conflating the two would make a bound on an estimator look like a promise of smaller archives.

## 1. The two ends of the interval

Take a vector $X$ of $n$ signs with arbitrary law. Given $X$, the coordinates of $Y$ are independent with $E[Y_i\mid X]=r_i X_i$, $0\le r_i\le1$. Let $F-X-Y$ be a Markov chain with at most $K$ labels. In the deterministic version $F=f(X)$. In the randomized version any conditional law of $F$ given $X$ is allowed. Put

$$
\begin{aligned}
 a_i&=r_i^2,\qquad t=\sum_i a_i,\qquad
 \psi(u)=\ln 2-h((1+u)/2),\\
 B&=\sum_i a_i\operatorname{Var}(E[X_i\mid F]),\qquad
 R=2I(F;Y)-B,\\
 P_K&=\max R,\qquad N_K=\max(-R).
\end{aligned}
$$

Here $h$ is binary entropy in nats. The maxima range over both the input law and the feature. We write a superscript “det” for the deterministic restriction. Both endpoints are nonnegative since a constant feature is feasible. The worst absolute error is $\max(P_K,N_K)$. In bits the approximation to $I$ is $B/(2\ln 2)$ and its error is $R/(2\ln 2)$. Both endpoints vanish at $K=1$.

For any law $P$ of the input define $\mu_i=E_P X_i$ and

$$
D(P)=2D_{\rm KL}(P_Y\Vert U),\qquad
G(P)=D(P)-\sum_i a_i\mu_i^2,\qquad
R=E_F G(P_{X\mid F})-G(P_X),
$$

where $U$ is uniform on the output cube. The last equality follows by expanding entropy and variance. A positive extremum can be caused by information in relative signs even when every conditional mean vanishes. A negative extremum can be caused by counting many observations of the same hidden bit as separate gains.

## 2. Exact minimum number of labels for saturation

Write $m$ for the number of **active** coordinates, those with $r_i>0$. In this section work on their projection. A zero-reliability coordinate gives an independent fair output. Projecting it out leaves $R$ unchanged and may turn a deterministic rule into a randomized rule. Our necessity argument allows this, and our attaining constructions ignore the inactive inputs.

For a subset $S$ of active coordinates, $C(S)$ is the mutual information from observing a single fair sign repeatedly through the channels in $S$. Set $C(\varnothing)=0$ and

$$
 b(S)=\sum_{i\in S}a_i-2C(S),\qquad
 M=\sum_i[2\psi(r_i)-a_i]+\max_S b(S).
$$

The previous [unrestricted theorem](../budget-lab/formal/PhotoInfo/Exact.lean) gives $\max_K P_K=M$ and $N_K\le M$. Here is a further claim, with an ordinary proof.

**Theorem 1.** For $m>0$ the smallest budget giving absolute error $M$ is the same for deterministic and randomized labels. It is

$$
 K_*=\begin{cases}
 2^{m-1} &\text{if some nonempty } S \text{ maximizes } b,\\
 2^{m} &\text{if the empty set is the only maximizer.}
 \end{cases}
$$

For $K<K_*$ both endpoints are strictly below $M$. No negative endpoint reaches $M$. For $m=0$ every error is zero and one label suffices.

**Proof.** Subadditivity of output entropy and $2\psi(u)\ge u^2$ give $G\ge0$. The scalar inequality is strict off zero, by the positive fourth power in the series for $\psi$. Thus equality requires independent fair outputs. The active product channel is invertible as a real matrix since each factor has eigenvalues $1,r_i$. Only uniform input yields $G=0$. Also $M>0$ by the empty subset. To get $-R=M$ every positive-weight conditional law would have to give $G=0$ and the mixture would have to give $G=M$, which is impossible. To get $R=M$ the mixture must be uniform and every positive-weight conditional must maximize $G$.

It remains to characterize these latter laws. Write $v_i=1-\mu_i^2$. For any order, let $A_i$ collect the coordinates preceding $i$. The chain comparison from the prior result gives

$$
 I_P(X;Y)\ \ge\ \sum_i v_i [C(A_i\cup\{i\})-C(A_i)].
 \tag{1}
$$

For clarity, the history of earlier observations is a stochastic degradation of independent noisy copies of $X_i$. Independently sample a possible earlier input pattern for each of the two values of $X_i$, using their conditional laws. Where the patterns agree, simulate that fixed sign through fresh noise. Where they disagree, keep or negate the corresponding noisy copy. This simulates the history and is independent of the new noise given $X_i$. Data processing lower bounds the new information increment by the increment in the repetition experiment at prior mean $\mu_i$.

To see the strictness of the second step, start the repetition experiment fair and add an independent observation of reliability $|\mu_i|$ given its sign. Conditioning on this observation implements the biased prior up to sign. The loss of incremental information is at most $\mu_i^2$ times the fair increment. Indeed, if $z$ and $z'$ are fair-prior posterior means before and after the new copy, the difference between this upper bound and the loss is the Jensen gap for

$$
 u\longmapsto \mu_i^2\psi(u)-\psi(\mu_i u)
 =\sum_{j\ge2}\frac{(\mu_i^2-\mu_i^{2j})u^{2j}}{(2j)(2j-1)}.
$$

This follows by writing each information gain as a difference of expected $\psi$, once for the hidden sign and once for the added observation. The function is strictly convex if $0<|\mu_i|<1$. Whenever there is no earlier perfect channel, the fair posterior is interior and an active new copy changes it with positive probability. In that case a fractional $v_i$ makes (1) strict.

Sort by decreasing $v_i$ and let $S_j$ be the first $j$ coordinates. Since $G=\sum_i(2\psi(r_i)-a_i)+\sum_i a_i v_i-2I_P(X;Y)$, (1) bounds the part beyond the constant by a convex average of $b(S_j)$ with weights $v_j-v_{j+1}$, $v_{m+1}=0$, and empty weight $1-v_1$. At equality all prefixes receiving weight must maximize $b$.

If a fractional $v_i$ occurs after a perfect channel, then $v_i<1$ gives a positive drop somewhere **before** $i$, possibly at the empty prefix. If that drop precedes the first perfect channel, the first perfect channel itself has fractional variance and makes (1) strict. Otherwise some proper prefix containing the perfect channel has positive weight. Once a perfect observation is present every further increment of $b$ is the strictly positive $a_j$, so that prefix cannot maximize. This rules out every fractional variance.

The varying coordinates are now individually fair. Put any two of them first. The weighted bound is unchanged by this reordering, so equality is necessary in each increment. The second increment is $\psi(r_2)-\psi(r_1 r_2 E X_1 X_2)$, and the repeated-sign increment has $E X_1 X_2=1$. Equality forces $|E X_1 X_2|=1$. Every varying coordinate therefore equals a common fair sign up to fixed flips. All other coordinates are constant. Such a maximizing law is uniform on a pair differing on a maximizing nonempty subset, or a point mass if the empty subset maximizes.

Covering a uniform cube of $2^m$ points by these supports takes at least the claimed number of labels. A fixed maximizing nonempty subset gives a perfect matching by flipping precisely that subset. Label each pair by its identity under the uniform source. In the singleton case label every word. These deterministic constructions attain the bound. A finite joint probability simplex is compact and the deterministic subclass is a finite union of closed faces, so a failure to attain implies a strict gap. $\square$

**Consequences.** For $m\ge2$ equal positive reliabilities give $K_*=2^{m-1}$. Indeed the increments of $b$ are nondecreasing by diminishing returns for independent observations of a common sign. Also $C_2=2\psi(r)-\psi(r^2)$ and $b_2>0$ since $\psi(r^2)\ge r^4/2$ and $2\psi(r)-r^2\le (2\ln2-1)r^4$. For three such signs the unrestricted result requires four labels. The [one-bit proof](OneBit.md) evaluates both endpoints below that threshold at a nontrivial noise level.

## 3. Other budgets with exact formulas

**Noiseless inputs.** Let all $m=n\ge1$ channels be perfect. For $2\le K\le 2^{m-1}$,

$$
 P_K^{\rm det}=P_K=2\ln K.
$$

The upper bound follows from $I\le\ln K$. Use $K$ distinct antipodal pairs, each with total mass $1/K$ and uniform within the pair. The pair label reveals no individual sign. For $m\ge2$ the full set maximizes $b$ and $C([m])=\ln2$, so $M=2(m-1)\ln2$. Theorem 1 applies as soon as $K\ge2^{m-1}$. In particular for **every integer budget** and $m\ge2$,

$$
 P_K^{\rm det}=P_K=2\ln\min\{K,2^{m-1}\}.
$$

For $m=1$ take zero at one label and $2\ln2-1$ at every budget of at least two. The earlier draft understated the range of the noiseless conclusion.

For every $K\ge2$ the **negative** answers for perfect channels are

$$
 N_K^{\rm det}=\max(0,m-2\ln2),\qquad
 N_K=\max_{0\le u\le1}\{m u^2-2\psi(u)\}.
$$

For the first identity fix the probabilities of the labels. The variance of a conditional mean in $[-1,1]$ is convex in the vector of its values, so it is at most the maximum on signs, of form $4p(1-p)$ for a grouping of the labels of probability $p$. Use the same best grouping to upper bound every coordinate. For deterministic labels $I=H(F)\ge h(p)$. The series gives $\psi(x)\le(\ln 2)x^2$, hence $h(p)\ge4(\ln2)p(1-p)$. The constant and the fair repeated sign attain the alternatives.

For randomized labels, $I(F;X)$ dominates the average of the $I(F;X_i)$. Thus $-R$ is bounded above by the sum of $m$ gaps divided by $m$. Each gap is $E f(E[X_i\mid F])-f(EX_i)$ with $f(u)=m u^2-2\psi(u)$. As a function of $u^2$, $f$ is concave. Its Jensen gap in this direction is at most $\max f$. To check the case $f(EX_i)<0$, the concave function is already decreasing at $(EX_i)^2$ and $E(E[X_i\mid F])^2\ge(EX_i)^2$, so that gap is nonpositive. Repeat a common sign with balanced conditional biases $\pm u$ at a maximizing $u$. This attains the bound.

**A noisy symmetry class.** Suppose each conditional input law is invariant under reversing all signs. Then $B=0$. At fixed label prior, mutual information is convex in the conditional output laws. Replacing each conditional input by an extreme symmetric law, uniform on a single antipodal pair, can only improve the maximum. With two labels the two pairs may be exchanged by a fixed sign translation, so the best prior is fair by concavity and symmetry. If the patterns differ on $S$, the resulting unconditional input uses independent fair signs on the two blocks, up to flips. Thus for two labels in this class

$$
 P_{2,\rm symmetric}=2\max_{S}\{C(S)+C(S^c)-C([n])\}.
$$

When $r_i$ are identical, discrete concavity of $C$ makes a balanced split optimal. Symmetry is an assumption here. Removing it for $n=3,r=1/2$ requires additional work.

## 4. A finite approximation with a worst-case guarantee

This construction solves the arbitrary-profile, finite-budget problem to a chosen accuracy for computable reliabilities, including a deterministic restriction. Its running time is prohibitive at practical dimensions. It also gives a way of checking proposed formulas without assuming smoothness at a zero-probability boundary.

Use all $n$ input coordinates. Put $N=K2^n$, or $N=2^n$ if enumerating deterministic maps separately. Enumerate all nonzero vectors of integers in $\{0,\ldots,L\}^N$, square the entries and normalize by the sum of squares. Use those as joint masses, or as input masses for each deterministic map. Let $V_L$ be the largest value of either chosen signed objective on the grid. Then its true maximum $V$ satisfies

$$
 V_L\le V\le V_L+2(1+t)N/L^2.
 \tag{2}
$$

With certified arithmetic intervals, take the largest lower endpoint for the left side and the largest upper endpoint plus the error for the right side.

**Proof.** Write $p$ for an optimal probability vector. Round each entry to either adjacent square $a^2,b^2$ on the grid of step $1/L$ in square root, with mean equal to the entry. Let $u$ be the resulting unnormalized vector, $s=\sum u_i$. Reweight the law of the draws by $s$ and take $Q=u/s$ on positive-mass draws. Under the reweighted law $E Q=p$ and original zeros stay zero. With $E_0$ denoting the original draws,

$$
 \delta=E D_{\rm KL}(Q\Vert p)
 = E_0\sum_{p_i>0}u_i\ln(u_i/p_i)-E_0 s\ln s
 \le\sum_{p_i>0}\operatorname{Var}_0(u_i)/p_i
 \le N/L^2.
$$

Use $\ln z\le z-1$, Jensen, and $(x-a^2)(b^2-x)\le x(b-a)^2$ because the difference is $(x-ab)^2$. For the draw index $J$, $\delta=I(J;X,F)$ with the induced fixed channel to $Y$. The mean information change is

$$
 E I_Q(F;Y)-I_p(F;Y)
 =I(J;F,Y)-I(J;F)-I(J;Y).
$$

Its magnitude is at most $\delta$ by monotonicity and data processing. For any sign, conditioning the mean additionally on $J$ increases its expected square by the expected squared change of the mean. This is bounded by twice the corresponding mutual information by Pinsker. Starting either from $F$ or from no conditioning, this increase belongs to $[0,2\delta]$. The difference between the two increases gives the change in explained variance. Weighting yields $|E B_Q-B_p|\le2t\delta$. Some draw attains at least the mean of the signed score, proving (2). $\square$

A further reduction for the positive endpoint is to fix label probabilities and differences of all conditional means from one reference label. This fixes $B$. Convexity of information in the channel rows permits an extreme point with at most $k+n(k-1)$ occupied label–input atoms for $k$ positive labels. The same bound holds on each deterministic face. Only this support reduction is used in the positive [one-bit computation](OneBit.md).

## What remains open here

We have no closed expression for all noisy profiles and every intermediate budget. In particular the exact unrestricted-source three-label optimum at $r=1/2$ is still a useful target. The saturation theorem, noiseless formulas and grid argument above are mathematical derivations outside the current Lean replay. The finite-source optimization in the encoder study has a different quantifier and is solved for each observed table.
