# One feature bit and three noisy signs

**Computer-assisted proof · 13 December 2026.** See [definitions](Budget.md). Run `python budget-lab/src/check.py` with the [positive](../budget-lab/results/positive.json), [negative](../budget-lab/results/negative.json) and [deterministic](../budget-lab/results/hard.json) data. The analytic reductions and the connection of the code to the theorem require human review. The optimizer that found the data is outside the verification path.

## 1. Exact endpoints

Let $X$ have any law on three signs. Flip each independently with probability $1/4$, so $r_i=1/2$. Let $F-X-Y$ with at most two feature labels. Write $C_j$ for information from repeating one fair sign through $j$ channels. Define

$$
 g(u)=2\left[\frac7{16}\psi\left(\frac{13u}{14}\right)
 +\frac9{16}\psi\left(\frac u2\right)\right]-\frac34 u^2.
$$

**Theorem 2.** The following are the sharp errors for approximating $2I(F;Y)$ by $B$.

| Endpoint | Formula | Rational enclosure |
|---|---|---|
| $P_2=P_2^{\rm det}$ | $2(C_1+C_2-C_3)$ | $[0.10285359,0.10285360]$ |
| $N_2$ | $-g(u_*)$ | $[0.13421841,0.13421842]$ |
| $N_2^{\rm det}$ | $-g(1)$ | $[0.1311492672,0.13114927]$ |

Here $u_*$ uniquely minimizes $g$ on $[0,1]$, approximately $0.9538334862$. The larger absolute error comes from **overestimating** information. This reverses the winning direction from the unrestricted case $M=2(3C_1-C_3)\approx0.16602148$. Divide by $2\ln2$ for error in bits per triple.

The positive example uses two equally probable classes, one uniform on 000 and 111, the other uniform on 001 and 110. A relative sign carries the information. Every conditional mean vanishes. For the negative example all three signs repeat one common fair sign. The randomized feature is a noisy copy of that sign with reliability $u_*$. The deterministic feature reports it exactly. These are choices of input laws as well as labels.

## 2. Representation and arithmetic

Represent a plus sign by a zero bit and a minus sign by a one bit. The sign vector of word $i$ is $x_i$ and its output row is $W_i(y)=3^{3-d_H(i,y)}/64$. The two conditional input laws $A,B'$ have class probabilities $p,q=1-p$, conditional means $a,b$ and output rows $U,V$. Write $T=pU+qV$. Then

$$
 R=2{\rm JS}_p(U,V)-pq\,\|a-b\|^2/4,\quad
 {\rm JS}_p=pD_{\rm KL}(U\Vert T)+qD_{\rm KL}(V\Vert T).
$$

At $p=0,1$ the error vanishes. Every interior choice defines a randomized feature by Bayes' rule. Determinism is equivalent to disjoint supports.

The [checker](../budget-lab/src/check.py) encloses logarithms by factoring out powers of two. On $1\le z\le2$ it sums $2\sum_{j\ {\rm odd}}w^j/j$ through $j=71$ with $w=(z-1)/(z+1)$. The tail is at most $3w^{73}$ since $w\le1/3$. Floors and ceilings at scale $2^{96}$ bracket each power and sum. The same rule gives $\ln 2$. Only the printed approximations use floats. In each simplex split the two children replace either endpoint of an edge by its midpoint. Comparing the two barycentric coefficients proves coverage. Each interval split also covers its parent.

The checker evaluates explicit lower witnesses, including $95383349/10^8$ as a trial value of the randomized bias. Exactness follows from the local arguments below. A [second implementation](../src/alternate.py) replays these certificates using binary digit extraction. See [the verification note](Checks.md) for its assumptions. The [ledger](../budget-lab/results/universal.json) reports upper estimates before these arguments.

## 3. Positive error, global reduction

Fix $p$ and $a-b$. Joint convexity of relative entropy makes the information convex in the two rows. The two probability sums and three mean differences impose five linear constraints. With more than five occupied atoms there is a nonzero perturbation on those atoms annihilating all five constraints. Move to one of its extreme endpoints without decreasing the objective and iterate. Pad with zero masses and exchange classes to get sizes $(1,4)$ or $(2,3)$. Overlap is allowed. There are $8\binom84+\binom82\binom83=2128$ pairs of supports. The checker verifies coverage by 65 representatives under permutations and simultaneous sign flips.

On a product of two conditional simplices and a prior interval $[l,h]$ take vertices $i,j$ with output rows $U_i,V_j$ and input half-differences $d_{ij}=(a_i-b_j)/2$. Write $d=\sum\lambda_{ij}d_{ij}$ using product barycentric weights. For $t=(l+h)/2$ let $Z_{ij}=tU_i+(1-t)V_j$. By convexity and the minimizing property of the true output mixture,

$$
 R\le\sum_{ij}\lambda_{ij}
 [2p D_{\rm KL}(U_i\Vert Z_{ij})+2q D_{\rm KL}(V_j\Vert Z_{ij})]-pq\|d\|^2.
$$

The right side is convex in $p$. At either endpoint and any vector $c$, its final term is at most $pq\sum\lambda_{ij}(\|c\|^2-2c\cdot d_{ij})$. Check each vertex expression separately. The two vectors $c$ per leaf are stored at scale $2^{-26}$. All 6,767 leaves pass the decimal upper bound. Only 128 leaves have upper bounds above the cutoff $0.1028535981$. This cutoff is strictly below the positive witness. Those 128 leaves require local analysis.

## 4. Positive error, local proof

The verifier checks that every such leaf has first support $\{0,7\}$ and second support $\{e,j,7-j\}$ with $(e,j)=(0,1)$ or $(1,2)$. Also $0.499\le p\le0.501$ and all conditional input mean coordinates have magnitude at most $0.0005$. Put

$$
 A_0=(W_0+W_7)/2,\quad B_0=(W_j+W_{7-j})/2,\quad T_0=(A_0+B_0)/2,
$$

and let $u,v$ be the corresponding half-differences. Write

$$
 U=A_0+\alpha u,\qquad V=(1-\delta)(B_0+\beta v)+\delta W_e.
$$

Then $|\alpha|\le0.0005$. The second input mean is $(1-\delta)\beta x_j+\delta x_e$. Comparing coordinates where the two patterns agree and disagree gives $\delta,|(1-\delta)\beta|\le0.0005$, hence $|\beta|<0.001$.

**Remove the extra atom.** Along the segment from zero to the given $\delta$, the derivative of $R$ divided by $2q$ is

$$
 \sum_y(W_e-B_0-\beta v)_y\ln(V_y/T_y)
 +\frac{p}{4}(a-b)\cdot(x_e-\beta x_j).
$$

At $\alpha=\beta=\delta=0,p=1/2$ the first term is below $-0.08$ in both cases by the rational check. Relative to their centered laws, $U,V$ differ by at most $0.001,0.0045$ respectively, since $W_e/B_0\le4.5$ and $|v|\le B_0$ entrywise. The mixture differs from $T_0$ by at most $0.007$ relatively, including the prior change. The log ratio changes by at most $0.013$ using $|\ln(1+s)|\le|s|/(1-|s|)$. At the center its magnitude is below one since the centered rows have entries between $6/64$ and $14/64$. The multiplier has $\ell_1$ norm at most two and changes by at most $0.001$. Each entry of the mean difference is below $0.003$ in magnitude and the second vector has entries bounded by $1.001$. The total change is at most $0.026+0.001+0.002<0.08$. Increasing $\delta$ therefore decreases $R$.

**Center the remaining pairs.** At $\delta=0$ group complementary outputs. For any symmetric row $D$ and antisymmetric perturbation $z$ the entropy decrease is $\sum_y D_y\psi(z_y/D_y)$ by pairing equal-weight entries. Centered information is maximal at $p=1/2$ by concavity and label-exchange symmetry. Let this maximum be $I_*$. From the series, $x^2\le2\psi(x)\le x^2/(1-x^2)$. Since $pA_0+qB_0\le1.002T_0$, comparison gives

$$
 2I\le 2I_*+1.001\,\frac{29}{56}(p\alpha^2+q\beta^2)
 -\sum_y\frac{(p\alpha u_y+q\beta v_y)^2}{1.002(T_0)_y}.
$$

The checker gives $\sum u^2/A_0=\sum v^2/B_0=29/56$, $\sum u^2/T_0=\sum v^2/T_0=13/20$ and $\sum uv/T_0=3/20$. Subtract $pq(3\alpha^2+3\beta^2-2\alpha\beta)/4$ since $x_0\cdot x_j=1$. Each diagonal coefficient is below $-0.08$ and the absolute coefficient of $\alpha\beta$ is below $0.06$. This quadratic is nonpositive. Thus $R\le2I_*=2(C_1+C_2-C_3)$ by the symmetric construction in [the budget note](Budget.md). The witness is deterministic, so both maxima agree.

## 5. Negative error, global reduction

Complete the square with an auxiliary vector $z$.

$$
 -R=\max_z J(p,z),\qquad
 J(p,z)=pq[z\cdot(a-b)-\|z\|^2]-2{\rm JS}_p(U,V).
$$

The maximizing vector is $(a-b)/2$. By exchanging labels and flipping and permuting input and output signs, take $0\le p\le1/2$ and $1\ge z_1\ge z_2\ge z_3\ge0$, the simplex with vertices $000,100,110,111$ in ordinary real coordinates.

For deterministic labels assign each pole 0 and 7 to exactly one class. Allow words 1 through 6 in **both** classes. These four relaxed problems together cover all deterministic possibilities including zero masses at poles. Mask bit 1 assigns word 0 to the first class and bit 2 assigns word 7 to it. A cleared bit assigns the corresponding pole to the second class. In the randomized problem both poles are unrestricted.

At fixed rows and $z$, $-2{\rm JS}_p$ is convex in $p$. The multiplier of $pq$ is at most 3 since $2|z_i|-z_i^2\le1$. Thus linear interpolation over $[l,h]$ costs at most $3(h-l)^2/4$. At an endpoint replace $-\|z\|^2$ by $\|c\|^2-2c\cdot z$, an upper tangent with $c$ stored at scale $2^{-28}$. The expression becomes affine in $z$ before optimizing rows. Bound it at simplex vertices.

For each such vertex take any guessed posterior $s_y\in(0,1)$ at scale $2^{-40}$. Define scores

$$
 L_i=q z\cdot x_i-2\sum_y W_i(y)\ln(s_y/p),\qquad
 H_i=-p z\cdot x_i-2\sum_y W_i(y)\ln((1-s_y)/q).
$$

Then $pqz\cdot(a-b)-2{\rm JS}_p\le p\max_i L_i+q\max_i H_i$ on the respective allowed supports. Replacing the true posterior $\theta_y=pU_y/T_y$ by $s_y$ increases the weighted score average by

$$
 2\sum_y T_y D_{\rm KL}({\rm Ber}(\theta_y)\Vert{\rm Ber}(s_y)).
 \tag{3}
$$

Separate maxima can only increase it further. At $p=0$ use zero. Adding the tangent and interpolation allowances establishes the rational upper endpoints. There are 938 randomized leaves and $24+105+20+33=182$ deterministic leaves.

## 6. Negative error, exact support

Suppose a feasible point exceeds the appropriate lower trial threshold $0.13421841$ or $0.1311492672$. Fix the corresponding $p,z$ and maximize $J$ over the two rows in the applicable relaxation. This still exceeds the threshold. There are 59 randomized leaves and two deterministic leaves requiring this step, the latter both in mask 1.

For these same maximizing rows, the interpolation argument bounds the objective by a weighted average of verified vertex upper estimates, each minus at least its own nonnegative slack (3). The average slack is at most $10^{-8}$, the largest difference between our thresholds. At some vertex with positive weight (3) is at most $10^{-8}$. Since $T_y\ge1/64$, binary Pinsker $D_{\rm KL}\ge2(\theta_y-s_y)^2$ gives $|\theta_y-s_y|\le0.0004$ at that vertex for every output. This binary inequality follows by Taylor's theorem in the first argument, whose second derivative is $1/[x(1-x)]\ge4$.

The verified neighborhoods are as follows. Width refers to the prior interval. Both priors belong to $[0.49,0.5]$.

| Case | Width at most | Coordinate range of $z$ | Minimum of $s_y,1-s_y$ | Score gap |
|---|---|---|---|---|
| Randomized | 0.001 | 0.95 to 0.96 | 0.04 | 0.25 |
| Deterministic relaxation | 0.0002 | 0.99 to 1 | 0.03 | 0.20 |

The gap is the best allowed pole score minus the best score of the other six words in **each** class at each vertex. For fixed rows the derivative of $\theta$ with respect to $p$ is $\theta(1-\theta)/(pq)\le1.01$. For prior width $w$ the true posterior at the maximizing point differs from the guessed one by at most $\epsilon=0.0004+1.01w$. Within a class the change in a score difference is at most

$$
 6(0.51\cdot0.01+w)+\frac{4\epsilon}{s_{\min}-\epsilon}.
$$

The first term bounds the change of a three-coordinate linear form on a difference of signs. The second bounds the logarithms by the mean value theorem. Both values are strictly smaller than the respective gaps, as the checker also verifies. The scores with the actual posterior are derivatives of $J$ with respect to each conditional input mass divided by its class probability, up to a class constant. A positive mass off the poles could move toward a better allowed pole and strictly increase the objective. Thus both rows use only poles. This holds for the relaxation because the allowed sets were fixed before optimizing the two rows.

## 7. Solve the two-pole problem

All three input signs now equal a sign $L$. For fair $L$, the output posterior mean has magnitude $13/14$ on unanimous outputs of total mass $7/16$ and $1/2$ elsewhere. Under bias $u$ the output density relative to this fair-output law is $1+u E_0[L\mid Y]$. The fair-output log density is even under sign reversal. Its expectation is unchanged by bias. Pairing opposite words therefore gives $G(P_u)-G(P_0)=g(u)$ and

$$
 -R=g(E L)-E_F g(E[L\mid F]).
$$

The function $s\mapsto g(\sqrt s)$ is strictly convex on $[0,1]$ by the positive terms of degree two and higher in the $\psi$ series. It is zero at zero and negative at one. Its derivative at one is positive. Both endpoint sign tests are enclosed by the checker. The maximum is zero and the minimum occurs at a unique interior $u_*$ satisfying

$$
 \frac7{16}\frac{13}{14}\operatorname{atanh}(13u_*/14)
 +\frac9{32}\operatorname{atanh}(u_*/2)=\frac34 u_*.
$$

Balanced biases $\pm u_*$ attain $-g(u_*)$. Mask 1 permits only opposite pure poles, giving $-g(1)$ at balance. A bound on $J$ follows since $J\le -R$ for every auxiliary vector on those rows. This completes the upper bounds for points above the thresholds. All remaining points are already below explicit feasible examples. $\square$

## Verification boundary

The decimal enclosures need the global reductions and finite rational replay. The exact identities also need the local arguments. [Lean](../budget-lab/formal/Endpoint.lean) checks selected component lemmas. The whole computer-assisted proof has not been translated into a theorem prover. Independent reimplementation of the cover, bounds and local arguments would be valuable before publication.
