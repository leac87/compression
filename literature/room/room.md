# The four-length formula already occurs in polygon geometry

**Supplement to the JPEG sign review · 13 December 2026, Buenos Aires.** The scalar formula in *SignBridge.md* is an established interval length. The alternating sum of absolute values that produces it also has an exact precursor. The interesting application is the mechanism by which the reflected, rounded DCT fields force every contributing term to have the same direction.

## Two citations suffice for the scalar identity

Let $r=(a,b,c,d)\ge0$, $T=\sum_i r_i$, $[x]_+=\max(x,0)$ and

$$R(r)=\left[\min\{2\min_i r_i,\ T-2\max_i r_i\}\right]_+.$$

1. **The interval.** Given four sides, a common diagonal of the two triangles ranges over $[|a-b|,a+b]\cap[|c-d|,c+d]$. [Hausmann and Knutson, §6.1, p. 16](https://arxiv.org/pdf/dg-ga/9602012#page=16) give precisely this construction. [Mandini and Pabiniak, §4.1, p. 16](https://arxiv.org/pdf/1501.00298#page=16) give the interval and its length $\min(2a,a+b+c-d)$ for sorted admissible generic lengths $a\le b\le c\le d$. This is $R$. Empty and point intersections have zero length. The direct interval formula extends to all nonnegative real inputs, including ties and zeros.
2. **The signed sum.** [Vu The Khoi, *Kodai Mathematical Journal* 28, 199–208 (2005)](https://www.jstage.jst.go.jp/article/kodaimath1978/28/1/28_1_199/_article/-char/en), [Proposition 3.1, p. 6 of the manuscript](https://arxiv.org/pdf/math/0507281#page=6), gives the normalized Euclidean polygon volume. Taking $2n=4$ yields

$$R(r)=-\tfrac14\sum_{\epsilon\in\{-1,1\}^4}(\epsilon_1\epsilon_2\epsilon_3\epsilon_4)\,|\epsilon\cdot r|.$$

The normalization matters. [Mandini, Theorem 3.4 and historical note after (1.1)](https://arxiv.org/pdf/0811.4062#page=12) uses a volume convention giving $2\pi R$ at four sides. [Aquilanti et al., equations 15–18, p. 22](https://arxiv.org/pdf/1009.2811#page=22) also identify the symmetric width $2\min_i\{r_i,T/2-r_i\}$ for admissible angular momenta. Their discrete dimension adds one for the endpoint. Neither the symplectic nor the spin interpretation is needed to apply the elementary real identity.

To check the factor, take $f_d(u)=(|u+d|-|u-d|)/2$. Summation over the last sign produces $2f_d$, then pairing the remaining triples with their reversals gives

$$\tfrac14\sum_{\epsilon}(\textstyle\prod_i\epsilon_i)|\epsilon\cdot r|
=f_d(a+b+c)+f_d(a-b-c)-f_d(a+b-c)-f_d(a-b+c)=-R(r).$$

Thus the normalized fourth Walsh coefficient of the absolute linear form is $-R/4$. Equivalently, $f_d(u+c)-f_d(u-c)$ is the overlap length of $[-d,d]$ and $[u-c,u+c]$. Subtract its values at $a+b$ and $a-b$ in that order to obtain the negative diagonal width. These algebraic checks avoid relying on a smoothness hypothesis for degenerate polygons.

## Other equivalent forms and what they establish

* **Box spline and Fourier integral.** Put $B=\mathbf 1_{[-a,a]}*\mathbf 1_{[-b,b]}*\mathbf 1_{[-c,c]}*\mathbf 1_{[-d,d]}$. [Bradley and Gupta, Corollary 1, equation 2.11](https://arxiv.org/pdf/math/0411298#page=9) give the corresponding normalized density. Undo the normalization and differentiate the cubic positive parts twice at zero. This gives $B''(0)=\sum_\epsilon (\prod_i\epsilon_i)[\epsilon\cdot r]_+=-2R$. Fourier inversion using the four interval transforms gives $\int_0^\infty \prod_i\sin(r_it)\,dt/t^2=\pi R/8$. These are deductions from standard formulas. See also [Marichal and Mossinghoff, Theorem 4](https://arxiv.org/pdf/math/0607715#page=7) on sections of a box.
* **Hornich–Hlawka.** Let $H(x,y,z)=|x|+|y|+|z|+|x+y+z|-|x+y|-|x+z|-|y+z|$, the scalar gap in the [classical inequality reviewed by Marinescu and Niculescu, §1](https://doi.org/10.1007/s00025-025-02464-9). For sorted $a\le b\le c\le d$ let $u=(a+b+c-d)/2$. Direct substitution gives $H(a,(b+c)/2,-(a+d)/2)=a+|u|-|u-a|=2\min(a,[u]_+)=R$. This substitution is an elementary cross-check. The cited review supplies the inequality.
* **Derivative vote.** For positive lengths satisfying strict triangle inequalities, the sign of $ax+by+cz$ on three binary signs is majority. Its cubic coefficient is $-1/2$ by the [classical majority expansion](https://arxiv.org/pdf/2105.10386#page=25). If one length strictly dominates, the sign is that coordinate and the cubic vanishes. At a positive triangle equality and with zero mapped to zero, the function is the average of these two rules, giving $-1/4$. A zero input length removes the three-way term. For integer lengths these cases are exactly $R(a,b,c,1)=2,0,1,0$ respectively.

## What remains specific to the JPEG study

[Shingala et al., Dolby EP4508851A1, ¶0034(b)](https://patents.google.com/patent/EP4508851A1/en) and the related [US20250254325A1, item 5(b)](https://patents.google.com/patent/US20250254325A1/en) describe minimizing a **sum of absolute spatial residuals** for sign hypotheses within the current transform unit. This is a close additional precedent for the undifferenced field. The [Nokia disclosure](https://patents.google.com/patent/WO2019185980A1/en) gives a scalar positive versus negative cost test. [ADCTC Fig. 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3) supplies the explicit adjacent-square parity context.

I found no inspected JPEG source explicitly linking these cost tests to the four-side diagonal width **and** proving that all four rounded spatial votes on odd-span rectangles either abstain or return the same stored three-sign product. The [distinct-parity argument](../reflection.md) alone forces proportionality. The separable sign pattern around a rectangle makes the pointwise four-column product nonnegative, so the geometric terms cannot cancel. That last step and the activation criterion explain the specific ablation. They are natural consequences of earlier identities. A priority claim for the scalar formula, Walsh character selection or three-sign coding would be unsupported.

**Reproduction.** Run **node check.mjs** in this folder. [The script](check.mjs) checks all 28,561 ordered length quadruples from 0 to 12 and 456,976 signed cases, including degeneracies. This is a normalization check alongside the algebra. [Supplementary query ledger](queries.jsonl) covers L227–L278, 52 request groups with 88 search strings plus public document lookups, 21:22–21:27 local time. L227–L249 address inequalities, polygon spaces, angular momenta and box splines. L250–L267 trace specific theorems and sign-prediction passages. L268–L278 check alternative forms and the video and Boolean connections. One restricted PDF route at L267 was replaced by the arXiv text at L278. As in the [main ledger](../search-ledger.md), coverage is bounded by indexing, access and terminology.
