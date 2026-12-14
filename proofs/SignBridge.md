# When a spatial sign vote is exactly a three-sign product

**Result.** Consider four interior DCT frequencies at the corners of an axis-aligned rectangle, with odd spans in both axes. Suppose exactly three earlier nonzero coefficients contribute to the partial spatial field, one at each of the other corners. Hold the four dequantized magnitudes fixed. For each of the four integer planes in the predictor, the absolute-cost vote and its derivative vote each have only two possibilities. They either abstain on every sign assignment or report the same product of the three stored signs on every assignment. **Magnitudes select whether a vote is active. The product selects its direction.** This is a deterministic identity, independent of the image distribution.

One consequence concerns the experimental control. A model that omits an explicit product but retains this spatial score still has access to that product on the stated inputs. For fixed magnitudes and sign-independent addresses, all of these spatial directions together span at most one dimension on the eight sign assignments. Activity and weight sharing across different magnitudes can still matter. The theorem makes no such assertion for a general block with other nonzero prior terms.

## Integer geometry

Use physical coefficient signs $x,y,z\in\{-1,1\}$. A positive physical coefficient has a **negative** stored sign because the modeled bit flags a negative coefficient. The explicit product is therefore $-xyz$. Write $A_i$ for the partial field at a spatial cell $i$, $g_i$ for the candidate basis entry and $d$ for its magnitude. Define

$$
f_D(u)=\frac{|u+D|-|u-D|}{2},\quad
M=\sum_i f_{d g_i}(A_i),\quad S=\sum_i g_i\,\operatorname{sgn}(A_i).
$$

The predictor uses the signs of $M$ and $S$, with zero denoting abstention. The scalar $f_D(u)$ equals $\operatorname{sgn}(u)\operatorname{sgn}(D)\min(|u|,|D|)$. The integer difference is always even. Positive $M$ means the negative candidate has lower absolute cost.

Order the three prior columns so their horizontal and vertical frequency parities differ from the target in both axes, only the vertical axis, and only the horizontal axis, respectively. A horizontal reflection changes the four column signs by $(-,+,-,+)$ up to a common sign. A vertical reflection does the same with $(-,-,+,+)$. Both contrasts are unchanged by a common sign reversal. Reversing the three prior signs alone negates either score. These three operations generate each individual prior-sign reversal. Hence both scores equal $xyz$ times their value on three positive physical signs.

For the all-positive case, sum over the identity, both reflections and their composition, retaining multiplicity at fixed cells. Summing these four copies over every cell gives four times the original score. Let $a,b,c,D$ be the four signed, magnitude-scaled contributions at one cell. The four-term margin is

$$
f_D(a+b+c)+f_D(a-b-c)-f_D(a+b-c)-f_D(a-b+c).
$$

It is odd in every argument separately. The four entries have nonnegative product since each separable factor occurs twice around a rectangle and rounding can preserve a sign or give zero. Thus replacing the arguments by their absolute values preserves the expression. From here onward let $a,b,c,D$ denote these lengths. For $c,D\ge0$,

$$
f_D(u+c)-f_D(u-c)=\max(0,\min(2\min(c,D),c+D-|u|)).
$$

Subtract this expression at $a-b$ from its value at $a+b$. The result equals $-R(a,b,c,D)$, where

$$
R(a,b,c,D)=\max\left(0,\min\left(2\min(a,b,c,D),\ a+b+c+D-2\max(a,b,c,D)\right)\right).
$$

Consequently, with $a_i,b_i,c_i$ the absolute scaled prior contributions,

$$
4M(+,+,+)=-\sum_i R(a_i,b_i,c_i,d|g_i|),\qquad
4S(+,+,+)=-\sum_i |g_i|R(a_i,b_i,c_i,1).
$$

The second identity uses $\operatorname{sgn}(u)=f_1(u)$ for **integer** fields. Neither sum permits cancellation. The margin is active exactly when at least one cell has four positive lengths, each strictly shorter than the sum of the others. The derivative is active exactly when some cell has $g_i\ne0$ and three positive lengths satisfying the nonstrict triangle inequalities. The strict inequality against $1$ becomes nonstrict among the other three lengths by integrality. Both positive-input scores are nonpositive, so either active vote reports $-xyz$.

## A concrete slice

For natural row-major frequencies $9,10,17$ predicting $18$, the corresponding locations in the padded history are the offsets $-17,-16,-1$. Thus the explicit vote for displacements $1,16$ uses exactly these three signs. At unit amplitudes the all-positive values are as follows.

| Integer plane | Margin | Derivative | Sum of absolute target entries |
|---|---:|---:|---:|
| Mixed difference | −68 | −510 | 1,740 |
| Horizontal difference | −513 | −362 | 4,944 |
| Vertical difference | −513 | −362 | 4,944 |
| Cosine synthesis | −3,032 | −3,646 | 13,984 |

On the mixed-difference plane, amplitudes $(1,1,1,2)$ give only the derivative vote. Amplitudes $(1,1,4,1)$ give only the margin vote. Neither activation test subsumes the other.

The general proof assumes two signed reflection permutations and a nonnegative column product. Lean verifies these hypotheses on all four displayed integer slices and proves the result there for **all integer amplitudes** that are nonnegative. The [extended catalogue](README.md#full-catalogue-of-odd-span-rectangles) instantiates the same Lean theorem for all 144 odd-span interior rectangles in each of the four planes. A separate Node.js check verifies the numerical hypotheses directly on the supplied basis table. The C program calls the sign model after learning a nonzero magnitude and skips a plane of zero norm. Claims about actual feature emission presume the usual positive target amplitude and positive norm.

## What one extra vote can predict

For a finite set of events, let $w_i\ge0$, let $p_i\in(0,1)$ be fixed baseline forecasts of a negative coefficient, and let $q_i\in[0,1]$ be target probabilities or observed bits. Adding $t s_i$ to the log odds for a signed vote $s_i\in\{-1,0,1\}$ changes log loss by a gain in nats

$$
G(t)=\sum_i w_i\left[q_i t s_i-\log(1-p_i+p_i e^{t s_i})\right].
$$

Discard abstentions. Complement both $p_i$ and $q_i$ on negative votes. Denote the active mass by $D$ and the two resulting weighted means by $P,Q$. For $D>0$ and $0<Q<1$ take $t=\log(Q(1-P)/(P(1-Q)))$. Then

$$
G(t)\ge D\left[Q\log\frac QP+(1-Q)\log\frac{1-Q}{1-P}\right].
$$

To check the bound, write $z_i=1-p_i+p_i e^t$ using the aligned probabilities and $\bar z=1-P+P e^t$. The slack is exactly $\sum_i w_i[z_i/\bar z-1-\log(z_i/\bar z)]$ on active rows. Equality holds exactly when $t=0$ or all positive-weight aligned forecasts coincide. The chosen step optimizes this pooled guarantee. It need not maximize the realized heterogeneous gain. Including the endpoints $Q=0,1$ and the empty case, **some** shift improves loss if and only if $\sum_i w_i(q_i-p_i)s_i\ne0$. The forward implication uses the tangent at zero. For the converse, moving the pooled forecast halfway toward $Q$ gives a finite improving step.

For a triple $u$ of stored signs put $e(u)=w(u)(q(u)-p(u))$. Assume that all three singleton residual moments vanish. The four odd Walsh characters are the three coordinates and their product $c(u)$. Writing $\gamma=\sum_u e(u)c(u)$, the odd projection gives

$$
4[e(u)-e(-u)]=\gamma c(u).
$$

No independence or uniformity assumption is needed. Thus the matched first-sign control cannot improve the fixed forecasts, and a spatial vote can improve them precisely when its geometric test is active and some residual differs from its reversed partner. If $e$ is odd, $\sum_u w(u)|q(u)-p(u)|=|\gamma|$. The cubic then detects every remaining calibration error on the support. Conditioning or aggregating events into one probability per sign cell is an extra modeling choice. For varying forecasts within a cell, the residual criterion transfers by summation, while the exact pooled slack should be evaluated on the individual forecasts.

## Scope and precedence

The four-length expression has earlier formulations as an overlap of diagonal intervals and an alternating sum of absolute values. See [the geometry audit](../literature/room/room.md), including Mandini and Pabiniak and Vu The Khoi. The adjacent parity context is present in [ADCTC, Fig. 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3). The new question here is when the rounded four-plane computation reproduces that context and why its nonzero terms cannot cancel.

The log-loss analysis is conditional on the supplied forecast sequence. For an implementation with realized log-odds changes $h_i$, the certified lower bound may be reduced by $\sum_i w_i|h_i-t s_i|$ using the unit Lipschitz bound on binary log loss in log odds. A shift selected using future bits would need to be transmitted or learned causally. Predictions made by an adaptive coder can change all subsequent weights. Neither the geometry nor the log-loss inequality implies a particular arithmetic-coded length. In the earlier control models, at the integer rounding stage alone, $A(c)=\lfloor(c+128)/256\rfloor$ obeys $A(c)+A(-c)=1$ at half steps and zero otherwise. Mode 9 uses an analogous shift by 11 bits with an offset of 1024. The entire codec need not have exact polarity symmetry.

Transform sign prediction and recovery have prior work, including [Filippov et al.](https://www.cambridge.org/core/journals/apsipa-transactions-on-signal-and-information-processing/article/residual-sign-prediction-in-transform-domain-for-nextgeneration-video-coding/E937E353960C9E66B6CADFCF23F0C21A) and [Suzuki et al.](https://www.jstage.jst.go.jp/article/mta/12/1/12_110/_article/-char/en). The character expansion is elementary [Boolean Fourier analysis](https://arxiv.org/abs/2105.10386). [Della Pietra, Della Pietra and Lafferty, Proposition 3.2](https://arxiv.org/pdf/cmp-lg/9506014#page=15) give the binary-feature log-odds ratio and Bernoulli divergence gain with a common normalizer. The result to assess here is the exact geometric activation rule for these integer features and its connection to a frozen prediction test. A targeted search did not settle priority. We make no claim to a first discovery, a new general theory of sign coding or a verified implementation of a JPEG codec.
