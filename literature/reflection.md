# When a spatial sign score becomes a product of three signs

**Scope.** This is an attribution check for a particular identity in the [JPEG predictor study](related-work.md). The identity concerns the margin and slope in the four original block fields of *src/spatial.h*, including when the explicit product predictors are disabled. The signs of a partial block are varied at fixed spectral positions and magnitudes. No statistical assumption about photographs is needed.

## The exact statement

Let $s_i\in\{-1,1\}$ be the physical signs of the three *only* nonzero, previously coded interior coefficients in the current block. Let their frequencies be $k_i=(u_i,v_i)$, with target $k_0$. Assume the four pairs $(u_i\bmod2,v_i\bmod2)$, including the target, are all different. Then every original spatial margin and slope separately satisfies

$$V(s_1,s_2,s_3)=V(+1,+1,+1)\,s_1s_2s_3.$$

The proportionality factor may vanish and depends on the positions, magnitudes and field. This is an identity of scores. The trained probability, the entire bitstream and a given image distribution need not have these symmetries.

### Why it follows

For one field let $G_k$ be its rounded basis array, $A=\sum_{i=1}^3 s_i m_i G_{k_i}$ and $z=m_0 G_{k_0}$. The two scores are

$$M(A)=\tfrac12(\|A+z\|_1-\|A-z\|_1),\qquad
S(A)=\langle G_{k_0},\operatorname{sgn}A\rangle,\quad\operatorname{sgn}(0)=0.$$

At zero samples this slope uses a selected subgradient. It is the symmetric first variation up to the known magnitude scale. It need not equal a one-sided directional derivative.

A global change of sign of $A$ negates both scores. For an ordinary cosine field, reflecting the horizontal sample index $x\mapsto7-x$ multiplies the horizontal frequency basis by $(-1)^u$. With a horizontal first difference, reflect the seven live positions by $x\mapsto6-x$ and leave the eighth, padded zero, fixed. The multiplier is now $(-1)^{u+1}$. The extra minus is common to every coefficient in that field, including the candidate. The vertical case is identical. These are exact identities for the checked integer arrays. They may need rechecking after changes to rounding or edge conventions.

Write $g=(b,h,v)$ for the three binary choices of global reversal and horizontal and vertical reflection. Define

$$\chi_k(g)=(-1)^{b+h u_k+v v_k}.$$

Under $s_i\mapsto \chi_{k_i}(g)s_i$ the partial field changes by a sample permutation and a common sign. The fixed target basis changes by the same permutation and sign times $\chi_{k_0}(g)$. The absolute norm and the inner product with the odd sign function give

$$V(\chi_{k_1}s_1,\chi_{k_2}s_2,\chi_{k_3}s_3)=\chi_{k_0}V(s_1,s_2,s_3).$$

The three distinct vectors $(1,u_i\bmod2,v_i\bmod2)$ of the prior frequencies are independent over $\mathbb F_2$. None is zero, no two coincide, and their sum has first coordinate one. Thus applying the eight transformations to the all-positive signs gives all eight sign triples exactly once. The sum of all four character vectors is zero. Consequently $\chi_{k_0}=\chi_{k_1}\chi_{k_2}\chi_{k_3}$ and the stated formula follows. The proof uses only an eight-element action and symmetry of the scores.

Equivalently, the unique Walsh expansion permits a nonzero monomial only when its frequencies have odd cardinality and their two parity sums match the target modulo two. With these three priors only the cubic qualifies. With a fourth active prior or a matching parity, additional monomials can occur. The block code stores inverted sign conventions for the explicit products. This introduces a fixed overall sign, which the learned weights can absorb.

## What the code check establishes

Run [reflection-audit.mjs](reflection-audit.mjs) with the relation-lab source folder as its sole argument. It checks every horizontal and vertical reflection on every rounded basis entry, then takes all four-frequency sets satisfying the parity condition and uses the latest zigzag position as the target.

| Check | Result |
| --- | ---: |
| Mirror comparisons, including the padded zeros | 32,768 |
| Active interior positions in parity classes 00, 10, 01, 11 | 9, 12, 12, 16 |
| Distinct-parity four-site sets | 20,736 |
| Sets matching a declared local three-sign stencil on those sites | 174 |
| Sign and field combinations at unit clipped amplitudes | 663,552 |
| Failed score comparisons | 0 |

| Field | Nonzero margin at the all-positive input | Nonzero slope at the all-positive input |
| --- | ---: | ---: |
| Mixed difference | 19,219 | 14,785 |
| Horizontal difference | 20,664 | 19,038 |
| Vertical difference | 20,664 | 18,994 |
| Value | 20,704 | 20,499 |

The counts describe constructed unit-amplitude inputs. They do not estimate how often natural images contain these patterns. The proof for arbitrary allowed magnitudes uses the mirror identities, rather than extrapolating from the unit case. The 174 count concerns an explicit local stencil on the identical sites. Other stencils or the separate pooled vote can use other sites on a denser block.

At fixed side information and in this restricted case, taking a score’s sign preserves the cubic or returns zero. Buckets based on absolute strengths are invariant on the sign orbit. Consequently a model retaining the four fields can receive a three-sign interaction with the explicit local and pooled features disabled. The comparison of modes 5 and 6 measures the incremental utility of *adding those explicit features*. It cannot estimate the total contribution of all third-order interactions. Adaptively learned states, left/upper-block predictors, a reference image and the separate boundary predictors lie outside the lemma.

## Prior art and attribution

| Ingredient | Evidence and limit |
| --- | --- |
| DCT reflection law | The Independent JPEG Group’s [transform support code](https://android.googlesource.com/platform/external/jpeg/%2B/b937fcf1c310758b28d2d19bb0e10c5f881365f9/transupp.c) uses odd-indexed columns or rows for coefficient sign changes during mirroring. The corresponding relation for first differences follows by reversing their orientation. |
| Character selection | [O’Donnell, *Analysis of Boolean Functions*, Theorem 1.1](https://arxiv.org/pdf/2105.10386#page=22) gives uniqueness of the multilinear expansion on the sign cube. The restriction on which monomials survive follows immediately by applying the three generator symmetries and comparing coefficients. No new Fourier theorem is required. |
| Explicit same-block sign parity | [Ponomarenko, Lukin, Egiazarian and Astola, LNLA 2008, Fig. 4](https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3) use the same sign product, with a separate zero state, on the adjacent square. That square has all four parity classes. The inspected description states a coding context, without deriving the product from a spatial score. |
| Positive and negative sign tests | [Lainema, WO2019185980A1, ¶¶0161–0171](https://patents.google.com/patent/WO2019185980A1/en) describes weighted prior coefficients and a pair of absolute candidate costs. The passage does not identify a three-sign character of this operation. The context and allowed impact functions need not have the reflection invariances used here. |
| Even and odd kernels in sign retrieval | [Ito, Tsutake, Takahashi and Fujii, 2025, §3.2 following equations (1)–(2)](https://arxiv.org/pdf/2504.21632#page=5) stack 64 subbands and explicitly flag the kernels’ even and odd symmetries as a possible extension. I found no derivation of the identity in that discussion. |

**Priority assessment.** The identity is an elementary deduction from familiar facts. The search found direct use of the explicit product, direct use of a related two-cost primitive, and a discussion of DCT symmetry in sign retrieval. I did not find an inspected source stating the particular equality between each of these four rounded spatial scores and a cubic on the specified three-prior orbit. This distinction supports reporting the identity as an explanation of the ablation, with no claim to have invented sign parity, reflection equivariance or character selection. Search groups L149–L177 and L181–L191 are the closest leads in the [ledger](search-ledger.md).
