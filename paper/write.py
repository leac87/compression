"""Build the public preprint from checked, aggregate evidence. Python 3.12."""
from pathlib import Path
import json,sys
from layout import Article, typeset
from figures import rectangle,ci_plot
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'scripts'))
from tables import data
def read(p):return json.loads(Path(p).read_text(encoding='utf-8-sig'))
draft='--draft' in sys.argv
out=Path(sys.argv[-1]).resolve() if draft else root/'paper'
out.mkdir(parents=True,exist_ok=True)
lib=read(sys.argv[-2] if draft else root/'study/aggregate.json')
pub=data(strict=not draft)
if not draft:
    from verify_results import verify
    verify()
    assert pub==read(root/'results/public_summary.json')
    assert all(t['paired']['9']['same']['count']==t['pairs'] for t in lib.values())
    audit=read(root/'study/audit.json')
    for k,t in lib.items():
        assert audit[k]['allExact'] and audit[k]['archivesBytes']==t['paired']['9']['same']['actual']
        assert audit[k]['archives']==t['pairs'] and audit[k]['restored']==2*t['pairs']
    assert lib['native']['secondary']['vs9']['count']==480
nat=lib['native'];der=lib['derived'];subset=nat['subset']
secondary=nat.get('secondary',{})
def fmt(q,n=0):
    if q is None:
        if not draft:raise KeyError('incomplete measurement')
        return 'pending'
    return f"{q:,.{n}f}"
def pct(t,n=3):return fmt((t or {}).get('percent'),n)+'%'
def iv(t,n=3):
    if not t:return fmt(None)
    x,y=t['day95'];return f"{x:.{n}f} to {y:.{n}f}"
def wtl(t):
    if not t:return fmt(None)
    return '/'.join(str(t[k]) for k in ('win','tie','loss'))
def v(t,k):return fmt((t or {}).get(k))
def pair(t,k='same'):return t['paired'].get('9',{}).get(k)
def row(label,t):return [label,v(t,'baseline'),v(t,'actual'),pct(t),wtl(t)]
def detail(label,t):return [label,v(t,'saved'),pct(t,4),iv(t,4),wtl(t)]
def solo(t,k):return t['solo'].get(k)
nt=solo(nat,'pja_9');dt=solo(der,'pja_9')
a=Article(out/'when-jpeg-sign-predictors-agree.pdf','When JPEG sign predictors agree',draft)
p=a.para;cap=a.cap;e=a.eq;sub=a.sub;table=a.table
a.page('Abstract and introduction')
a.cover('A geometric criterion and a test in lossless recompression')
p('**Abstract.** Two familiar ways of predicting a JPEG coefficient sign use different evidence. One multiplies nearby signs. The other tries both signs in a partially synthesized block and compares absolute costs. We show that for exactly three nonzero prior terms forming an odd-span frequency rectangle with the target, the spatial vote must abstain or equal the product in the stored-sign convention. We give distinct activation tests for the cost and its symmetric slope. A Lean development proves the identities and checks 576 instances from the rounded basis table. Across 46 public JPEGs, 5,516,167 active spatial votes at the tested slice agreed with the product. We also implement a reversible JPEG recompressor that combines these cues with partial block-boundary differences. On 608 camera-tagged JPEGs held out from model design, the locked predictor M9 saved '+pct(nt)+' over PJA 0.9.16. On 200 rapid-capture pairs rendered to JPEG, reference selection saved a further '+pct(pair(der))+' against the same model used independently. The geometry explains an overlap between predictors. The byte gains measure the complete systems.',sz=11.35,lead=14.35,pad=14,after=11)
cap('Keywords    JPEG recompression  ·  transform sign prediction  ·  integer geometry  ·  verified mathematics')
sub('1   Introduction')
p('A JPEG file has already paid for entropy coding. A general-purpose archiver sees bytes in which many short repetitions have disappeared. A reversible JPEG compressor can instead recover the exact quantized coefficients and model the remaining statistical structure. It must also preserve enough information to reconstruct the original bitstream, including metadata and coding choices [1, 2].')
p('Consider the sign of a nonzero interior luminance coefficient. In the pinned PJA path, a direct bit is available once its magnitude is known. One might expect a sign product and a smoothness test to supply independent evidence about this bit. If both respond to the same interaction, removing only the product from a model gives an incomplete test of that interaction.')
p('We identify conditions for this redundancy, characterize the associated fixed-forecast gain, and measure the gap between idealized evidence and complete files. Our implementation, RPJA, adds online sign corrections to PJA and optionally predicts one photo from another. We separate the contribution of within-image modeling from the incremental value of a second image.')
p('The main engineering question is how much can be gained beyond a strong reversible compressor. The main mathematical question is when two apparently distinct votes can disagree. Those questions require different evidence.')
cap('Leandro Cota initiated this project. OpenAI Codex assisted in the research, implementation, formal proofs, experiments and manuscript preparation. This is an unrefereed research preprint.')
a.page('Prior work','2   Prior work and the scope of the result')
sub('2.1   Three signs already encode a useful context')
p('Ponomarenko et al. [3, Fig. 4] use the three earlier corners of a frequency square to classify the fourth sign. Reading IN [1,3] as membership in the set {1,3}, the first context tests the parity of the positive signs when all three coefficients are nonzero. It assigns a separate state when any is zero. Up to relabeling, these are exactly the three outputs of the adjacent sign product used here. ADCTC is a lossy image coder. That difference does not remove its precedence for this feature.')
p('The other two ADCTC contexts use horizontal and vertical triples. For three nonzero signs A, B, C, their signed output can be represented by B when A = C and zero otherwise, or (B + ABC)/2. A conditional table can therefore carry a relationship absent from a set of square stencils. We adapt the full 27-context index as a control. PJA and PAQ8PX provide other implementation precedents [1, 4].')
p('Miroshnichenko et al. [5] combine reference-specific sign probabilities by logistic mixing for JPEG recompression. Their within-block locations can be selected per image. Our implementation uses fixed stencils, pooled displacements and magnitude-conditioned corrections. Learned recompressors model dependencies among frequencies and channels [6]. Their data, operating points and reconstruction contracts vary. We do not infer a ranking from separate benchmark tables.')
sub('2.2   Spatial costs and neighboring blocks')
p('Earlier sign recovery and coding work compares spatial hypotheses and exploits block boundaries [7]. A Nokia publication [8] evaluates the effect of a positive or negative coefficient on a previously reconstructed quantity. A Dolby disclosure [9] describes a sum of absolute residual samples. Partial row and column projections also appear in PAQ8PX. Lepton [2] is a direct predecessor for boundary inference in lossless JPEG recompression.')
p('The technical question here is which prior signs an integer spatial score necessarily represents. The scalar length in our formula is already a diagonal interval in polygon geometry [10, 11]. An equivalent alternating sum occurs in a formula for Euclidean polygon volumes [12]. The particular application combines that identity with the reflection characters of four discrete fields and a pointwise sign condition that rules out cancellation.')
sub('2.3   Reference images and information bounds')
p('Wu et al. [13] compress related JPEGs jointly. Our paired comparison measures a conditional entropy model with explicitly charged registration fields. It gives no priority claim for joint image coding. General information bounds also motivated the experiments. Recent work on noisy Boolean observations [14, 15] constrains information retention under a specified source law. Section 5 explains why a marginal estimate can miss a sign interaction.')
p('The accompanying review includes source revisions, search strings, a mechanism-by-mechanism claim chart and technical patent comparisons. Search failure cannot establish priority. The paper makes no claim of patent clearance. The accompanying search logs contain both keyword queries and direct source checks. They distinguish source inspection from metadata screening.')
a.page('Integer geometry','3   A sign product inside a spatial predictor')
p('Index an 8 by 8 block by k = u + 8v. An interior frequency has u and v both nonzero. The first model sees earlier nonzero interior coefficients in zigzag order. The known candidate magnitude is the absolute quantized value times its quantizer, clipped to 16,383 for the feature calculation. Only predictor inputs are clipped.')
rectangle(a)
cap('Figure 1. Left, the checked square with earlier frequencies 9, 10 and 17 and target 18. The actual scan can also visit other sites before the target. They must contribute zero for the three-term identity. Right, four illustrative lengths give a diagonal interval of width four.')
sub('3.1   The spatial scores')
p('Let g be one of four integer synthesis arrays for the target. At cell i let A be the sum of the earlier signed contributions, and d the positive candidate magnitude. A physical positive coefficient has stored sign −1 because the coded bit is a negative flag. Write sgn(0) = 0. The two scores are')
e(r'f_D(u)=\frac{|u+D|-|u-D|}{2},\qquad M=\sum_i f_{d g_i}(A_i),\qquad S=\sum_i g_i\,\mathrm{sgn}(A_i).',1)
p('A positive M favors a negative coefficient under an absolute-cost model. S is a symmetric slope with zero contribution at a zero field entry. A zero score abstains. Online calibration can reverse either vote. The planes are the cosine synthesis, its two scaled axial first differences, and a scaled mixed first difference. For each axis the generator uses one of the following factors before multiplying the axes, scaling by 512 and rounding.')
e(r'C_j(r)=\cos\!\left(\frac{\pi (2r+1)j}{16}\right),\qquad D_j(r)=\sin\!\left(\frac{\pi(r+1)j}{8}\right)\sin\!\left(\frac{\pi j}{16}\right).',2)
sub('3.2   Rectangle criterion')
p('**Theorem 1.** Suppose exactly three nonzero terms contribute to the partial field. Together with the target they form an axis-aligned frequency rectangle with odd horizontal and vertical spans. For fixed positive integer magnitudes and physical prior signs x, y, z, each of sgn(M) and sgn(S) is either identically zero or identically −xyz over the eight assignments.')
p('At a cell let a, b, c be its three absolute scaled prior contributions. M is active if and only if some cell has four positive lengths a, b, c, d|g|, each strictly smaller than the sum of the others. S is active if and only if at some cell g is nonzero and the three positive lengths a, b, c satisfy the nonstrict triangle inequalities.')
a.page('Proof','4   Proof of the rectangle criterion')
p('For the cosine factor mirror r to 7 − r. For a difference factor mirror r to 6 − r modulo 8, including a fixed zero endpoint. Each factor gains a sign determined by frequency parity, with one extra common minus sign for a difference. The actual rounded arrays satisfy these identities exactly, as checked directly against the integer table.')
p('Order the earlier corners by parity relative to the target. The first differs on both axes, the second only vertically, the third only horizontally. Up to a common sign the two reflections act on the four columns by (−,+,−,+) and (−,−,+,+). Reversing all columns changes neither score. Reversing the three prior signs negates each score. Combinations generate each prior-sign reversal separately. Thus each plane score equals xyz times its value at three positive inputs.')
sub('4.1   The direction cannot cancel')
p('At one cell let a, b, c, D temporarily denote signed contributions for the positive inputs. Sum its margin over the two reflections, their composition and the original, with multiplicity even at a fixed point. The result is')
e(r'f_D(a+b+c)+f_D(a-b-c)-f_D(a+b-c)-f_D(a-b+c).',3)
p('This expression is odd in every argument separately. The four entries have nonnegative product because each unrounded one-dimensional factor occurs twice in a rectangle. Rounding can preserve its sign or produce a zero. Hence the expression is unchanged if we replace the four arguments by their absolute values. Use a, b, c, D for these lengths from now on.')
e(r'f_D(t+c)-f_D(t-c)=\max\{0,\min(2\min(c,D),c+D-|t|)\}.',4)
p('Equation (4) follows by clipping t + c and t − c to the interval [−D,D] and subtracting. Evaluating at a + b and subtracting the value at a − b gives minus the following interval length [10–12].')
e(r'R(a,b,c,D)=\max\{0,\min(2\min(a,b,c,D),a+b+c+D-2\max(a,b,c,D))\}.',5,13.6)
p('Equivalently, R is the length of the intersection of [|a − b|, a + b] and [|c − D|, c + D]. This also follows by expanding the smaller upper endpoint minus the larger lower endpoint and clipping at zero. For integer u the clipped function in (1) with D = 1 equals sgn(u). Summing the four copies gives')
e(r'4M_{+++}=-\sum_i R(a_i,b_i,c_i,d|g_i|),\quad 4S_{+++}=-\sum_i |g_i|R(a_i,b_i,c_i,1).',6)
p('Every term on each right-hand side is nonpositive. Positivity of R gives the strict four-length test. With integral lengths and fourth side one, each of the other three must be no greater than the sum of the remaining two. These are exactly the two claimed activation rules. The sign of each nonzero vote is −xyz, which is the product of the stored signs. This proves the theorem.')
cap('The spatial score can behave differently with additional nonzero terms. The code also has neighboring-block and other predictors whose outputs are outside this identity.')
a.page('Information and log loss','5   What a sign relationship can predict')
sub('5.1   A marginal statistic can miss the entire bit')
p('Let X be a vector of signs, F a feature with at most K values, and Y the result of independent sign flips with each reliability equal to one minus twice the corresponding flip probability. The Markov assumption is F–X–Y. For an arbitrary input law, compare twice the mutual information in nats with a sum of explained coordinate variances.')
e(r'B=\sum_i r_i^2\,\mathrm{Var}\left(\mathbb{E}[X_i\mid F]\right),\qquad E=2I(F;Y)-B.',7)
p('For three independent fair signs without noise, take F to be their product. Every conditional coordinate mean vanishes, so B is zero. The product still gives one bit. This elementary example motivates testing an odd interaction directly in a sign predictor. It gives no rate estimate for camera images.')
p('The supplement studies the more difficult supremum over both input laws and limited-alphabet features. With three independent flip probabilities of one quarter, the one-bit absolute errors in information units are about 0.094604 bits for deterministic features and 0.096818 for randomized ones. These numbers describe an approximation error per triple. The conversion is |E| divided by twice the natural logarithm of two. The supporting ordinary arguments and rational trees are separate from the spatial theorem. General intermediate budgets remain open.')
sub('5.2   A finite certificate for a frozen prediction stream')
p('**Proposition 2.** On events i with nonnegative weights w, let p be a fixed forecast in (0,1), q an observed bit or probability, and s a vote in {−1,0,1}. A correction t times s to the log odds gains the following number of nats in expected binary log loss.')
e(r'G(t)=\sum_i w_i\left(q_i t s_i-\log(1-p_i+p_i e^{t s_i})\right).',8)
p('Discard abstentions and complement p and q together on negative votes. Let D be the remaining weight and P,Q the corresponding weighted means. For D positive and Q strictly between zero and one,')
e(r't=\log\frac{Q(1-P)}{P(1-Q)}\quad\Longrightarrow\quad G(t)\ \geq\ D\left[Q\log\frac{Q}{P}+(1-Q)\log\frac{1-Q}{1-P}\right].',9,14)
p('**Proof.** Write z = 1 − p + p exp(t) after alignment. Concavity of the logarithm bounds the average of log z by the logarithm of its average. Substitution gives (9). Equality requires a zero step or constant aligned forecasts on positive-weight events. The right side recovers the common-normalizer binary-feature gain [16]. Here normalizers can differ.')
p('The exact slack is the weighted sum of r − 1 − log r over the active events, with r equal to each normalizer divided by its weighted mean. For a rounded implementation a further penalty of at most the weighted sum of absolute log-odds errors follows from the unit Lipschitz constant of binary log loss.')
p('By concavity, some finite step improves the forecasts exactly when the derivative at zero, the sum of w(q − p)s, is nonzero. This last statement includes Q at either endpoint. With no active weight the gain is zero. Choosing the step on the scored data uses hindsight. Any operational decoder would have to learn it causally or receive it.')
a.page('Observable consequences','6   Checking the mechanism against the codec')
sub('6.1   A test of the odd residual')
p('For each three-sign pattern u, let e(u) be the sum of w(q − p) over events in that cell. Let c(u) be its sign product. Suppose the three single-coordinate residual moments vanish. Expanding the odd part of e in the four odd Walsh characters on the three-cube leaves just one term.')
e(r'4\left(e(u)-e(-u)\right)=\gamma c(u),\qquad \gamma=\sum_{u\in\{-1,1\}^3}e(u)c(u).',10)
p('Fix the rectangle and magnitudes. By Theorem 1 an active vote admits a strictly improving real log-odds step on these frozen forecasts exactly when some cell residual differs from its reversed partner. There is no assumption that measured JPEG residuals satisfy the three zero-moment equations. In particular, a nonzero even residual can remain invisible to every odd vote.')
sub('6.2   Actual sign events')
p('An M1 probe accumulated counts, hits and Q16 probability sums for interior luma signs, including embedded JPEGs. We encoded each public file independently and verified it with the ordinary M1 decoder. Of 121,739,538 signs, 6,303,090 were at position 18. The three-term slice in Figure 1 occurred 730,147 times (0.600% of all eligible signs). The probe recomputed the eight votes from the prefix and integer table independently of the M9 feature code.')
table(['Plane','Margin active','Slope active','Disagreements'],[
    ['Mixed difference','681,811','652,315','0'],
    ['Horizontal difference','718,297','650,772','0'],
    ['Vertical difference','721,193','660,202','0'],
    ['Cosine synthesis','728,280','703,297','0']],[35,22,22,21])
cap('Table 1. Activity on the 730,147 eligible squares. The eight tests share events. The 5,516,167 nonzero votes are deterministic comparisons with the product. Many come from the same event.')
p('The product agreed with the observed sign on 51.460% of this slice, compared with an aligned forecast mean of 49.978%. Equation (9) gives 462.96 bits after conversion from nats. This illustrates why a perfect match between features can coexist with a small prediction gain.')
p('Across all 31,457,448 active adjacent squares, allowing other earlier terms, the product hit 55.437% against a forecast mean of 49.892%. The pooled bound was 279,618 bits. Substituting the first sign on the identical events gave 54 bits. These are in-sample lower bounds on ideal improvements after separate constant refits. The geometric equality need not hold in this larger population.')
sub('6.3   Formal boundary')
p('Six kernel replays accepted the core Lean 4.36 proofs of the conditional identities and frozen log-loss results. Separate Lean checks cover 144 rectangles in four planes for all nonnegative integer amplitudes. The C helpers matched both criteria in 589,824 tests per path (scalar and AVX2). Reading the table, enumerating cases, compiling the code and selecting images remain outside Lean.')
a.page('Engineering','7   A causal JPEG probability model')
p('We modify the version 7 coefficient loop in PJA 0.9.16 [1]. It visits interior coefficients before either axis and DC. We retain the stream order, the actual quantized values and the side information for byte reconstruction. The change from the earlier M5 to M9 concerns sign probabilities. Enabling a reference also affects counts, presence, exponents and mantissa bits.')
sub('7.1   Within a partially decoded block')
p('The baseline for an independent interior luma sign is one half. When a reference is present, it is the earlier mixture with the conditional model. At a spectral displacement d, let s(k − d) be zero when unavailable. The local features include individual signs, signs at corresponding positions in the previous blocks and products')
e(r'V_{d,e}(k)=s(k-d)s(k-e)s(k-d-e).',11)
p('Of 18 declared offset pairs, 15 can activate under the actual interior zigzag. The other three always include padding or an unavailable site. A pooled feature estimates whether earlier pairs at a common displacement agree. For each of seven lags, the predictor multiplies the sign of that sum by the known sign at k − d. It excludes the target and repeated indices. The four spatial fields in (1) accumulate only coefficients already coded.')
sub('7.2   Evidence across a block boundary')
p('Consider the left boundary. Hold the vertical frequency fixed. A missing term with zero horizontal frequency is constant across the normal direction. Subtracting two normal samples removes it. For frequencies 1 to 7 we use the following responses, rounded after scaling by 256, and their reflections on the left. The upper boundary uses transposed roles.')
e(r'C_j(0),\qquad C_j(0)-C_j(1),\qquad C_j(0)-C_j(3).',12)
p('At zero normal frequency the known neighbor uses the value weight 181, the nearest integer to 256/√2. Both differences have zero weight there. The value approximation can miss a current axis term. A tangential difference across seven spatial gaps, synthesized from seven nonzero frequencies, removes the other axis and DC in the normal-difference channels. Unknown future interior terms still matter. We score candidate signs on these partial boundary signals and bin normalized responses by frequency, magnitude and local activity.')
p('M9 also corrects axis signs and DC residual signs in all components. It uses fractional boundary estimates, earlier signs and clipped predictions from the original model. The interior chroma path stays unchanged. The nearest difference has a close relationship to conventional second-difference boundary predictors. We report the incremental effect of the more distant response and the tangential synthesis separately.')
sub('7.3   Online weights')
p('Active features correct the base log odds through integer weights. Probability error drives the update. An accumulated, rounded estimate of Bernoulli curvature decreases the learning rate, following established second-order adaptation ideas [17, 18]. Weights reset at the same component boundaries on both sides. No fitted table is transmitted. Exact polarity symmetry is a property of the stated votes. The rounded probabilities and trained weights have no such general guarantee.')
a.page('Collection policy and sample','8   Reference images and evaluation protocol')
sub('8.1   Archive policy')
p('A reference must already be decoded. Only the encoder matches SIFT features, fits a robust homography and refines a grid using optical flow and robust local equations. The benchmark fixes the grid spacing at 64 luma pixels. A failure of the global fit can fall back to an identity initialization. The encoder sends a component mask, each changed target quantization table in full, and a compressed field with offsets in eighths of a luma pixel.')
p('The decoder uses the integer projection from a modified Lepton Rust port [19]. It interpolates the field, resamples the reference, and transforms the projected blocks at the target quantization steps. A conditional probability model estimates reliability from already decoded data. It can temper the reference prediction when there is movement or occlusion.')
p('Let A and B be independent payload sizes. Write B|A for the conditional payload of B and L for its side packet, including the length field. For neutral five-byte names, the complete pair size is')
e(r'142+\min\{A+B,\ A+(B\mid A)+L_{BA},\ B+(A\mid B)+L_{AB}\}.',13)
p('Each alternative yields exactly the same original files. The optional comparison against independent storage with equal framing therefore cannot lose bytes. The amount gained and how frequently a prediction is used are informative. We also compare with a forced forward policy that can lose. The client extends this selection to six members by enumerating subsets of already restored originals. For a fixed subset the cost of attaching a new member depends only on the decoded bytes available. Those bytes do not depend on the path taken to reach the subset. A dynamic program over subsets therefore optimizes the total exactly for the supplied alternatives. Untried alignments are outside that statement.')
sub('8.2   Samples and exclusions')
p('**Public replication.** Four pre-existing development albums supplied eight JPEGs. We selected M9 using those files. Thirteen previously studied related albums supplied 28 further JPEGs. Two unrelated groups added four images, and six other public phone JPEGs were coded singly. The order and registration fields are fixed. The public groups are retrospective and do not enter the private-library uncertainty intervals.')
p('**Native camera JPEGs.** We screened 1,619 JPEG entries in a separate personal library. Files had to be RGB, 3 to 30 megapixels, 150,000 bytes to 128 MiB, with EXIF capture time and camera model. The screen included the final JPEG end marker and embedded-motion indicators. Of 609 initial candidates, one was a duplicate. Three model strings occurred, one on 598 of 608 files. Camera tags cannot certify that a JPEG was never edited.')
p('**Capture events.** Group by model, dimensions and orientation. Split the time order on gaps above 120 seconds. Within each event take the closest strictly positive adjacent gap up to that limit. This gives 39 disjoint native pairs, of which 12 are at most ten seconds apart. We use no screen based on visual similarity, registration quality or compression outcome.')
a.page('Sampling and estimands','9   How the comparisons were made')
p('**Rapid-pair supplement.** Most of the library uses HEIC. To test faster sequences, we separately indexed eligible single-image HEIC stills at 3 to 20 megapixels with model and capture time. Within each model, dimension and orientation group we split at 60 seconds and required a closest positive interval no greater than three seconds. Of 2,631 candidate events we took 200 in a deterministic SHA-256 order of capture metadata. We retained only distinct JPEG outputs. The first 200 usable events yielded 400 files.')
p('We decoded the primary still to 8-bit RGB and encoded a new baseline JPEG at quality 92, with 4:2:0 subsampling and no optimization or progressive scans. The study tests lossless restoration of these derived JPEGs. The initial rendering can lose information. It is neither a reversible HEIC codec nor a way to measure the size savings of one. Separate video files were excluded.')
p('Camera tags alone cannot establish whether a person held the camera. Both samples come from one library. In the rapid study 398 of 400 inputs share a camera model string. They need not come from the same device.')
table(['Sample','Files','Raw JPEG bytes','Days','Pairs','Pair limit'],[
 ['Native camera','608',fmt(nat['raw']),fmt(nat['days']),'39','120 s'],
 ['Derived rapid','400',fmt(der['raw']),fmt(der['days']),'200','3 s']],[27,10,24,12,11,16],h=22)
cap('Table 2. The pair study reuses files in the independent study. Native and derived totals have different interpretations. We do not pool them into one headline percentage.')
sub('9.1   Estimands and checks')
p('For byte totals B and C we report 100(B − C)/B. Positive values favor C. Independent comparisons count entire PJA or JPEG XL files without RPJA framing. A separate single-member result charges the 93-byte frame for a five-byte name. Paired comparisons charge both anchors or one anchor plus the predicted member, every transmitted map and the outer index. The comparison assumes installed readers.')
p('We record the paired signs of file-size differences and percentile intervals from 10,000 bootstrap replicates. Each replicate samples the observed number of capture days with replacement, retaining all rows from a sampled day. Pairs belong to the earlier day. The seed is 20261213. These are descriptive intervals for variation within this library. No multiplication of sample size by the number of coefficients, images in one event, or model variants is used.')
p('All 5,964 library payload trials finished without error. We used one codec thread and compared every decoded file with its original in a fresh process. Both RPJA 0.9.0 and 0.9.1 readers restored all 478 JPEGs from the 239 selected M9 archives. Public source digests and archive digests are available. Only aggregate private results are released.')
sub('9.2   Separation of selection and evaluation')
p('We recorded the plan while baseline jobs were running. It was not a prospective registration. The M9 code was fixed using only public development groups. An exploratory follow-up, triggered by an unexpected control result, has a separate protocol and a separate confirmation contrast in Section 13.')
a.page('Independent rates','10   Independent-file results')
p('The new code reuses the parser and coefficient pipeline of PJA [1]. We also tested JPEG XL [20] in JPEG-recovery mode at effort 9 on one thread for the first 128 native files in SHA-256 order.')
table(['From → to','From bytes','To bytes','Saved','W/T/L'],[
 row('Native JPEG → PJA',solo(nat,'jpeg_pja')),
 row('Native JPEG → M9',solo(nat,'jpeg_9')),
 row('Native PJA → M9',nt),
 row('Native M5 → M9',solo(nat,'5_9')),
 row('Derived JPEG → PJA',solo(der,'jpeg_pja')),
 row('Derived JPEG → M9',solo(der,'jpeg_9')),
 row('Derived PJA → M9',dt),
 row('Derived M5 → M9',solo(der,'5_9'))],[29,20,20,13,18],9.8,19.5,2)
cap('Table 3. Independent payloads. W/T/L counts files for which the second method used fewer, equal or more bytes. M5 is our earlier within-block model. M9 adds boundary evidence and changes the online updates.')
p('For native files the additional saving over PJA was '+v(nt,'saved')+' bytes. The median file-level reduction was '+fmt((nt or {}).get('p10MedianP90',[None]*3)[1],3)+'%. Charging a complete one-member wrapper per file changes the reduction from the input JPEGs to '+pct(solo(nat,'jpeg_9framed'))+'. Each wrapper includes the original digest.')
ci_plot(a,[('Native, PJA to M9',nt),('Derived, PJA to M9',dt),('Native, M5 to M9',solo(nat,'5_9')),('Derived, M5 to M9',solo(der,'5_9'))])
cap('Figure 2. Total-byte savings relative to each stated baseline. Bars show the 95% day-resampled interval. Intervals for paired photographs appear separately.')
sub('10.1   Second baseline')
table(['Native subset','From bytes','To bytes','Saved','W/T/L'],[
 row('JPEG → JPEG XL',subset['jpeg_jxl']),row('JPEG XL → PJA',subset['jxl_pja']),row('JPEG XL → M9',subset['jxl_9']),row('PJA → M9',subset['pja_9'])],[29,20,20,13,18],9.6,18)
cap('Table 4. The same 128 JPEGs in each row. JPEG XL 0.13.0 produced exact JPEG recoveries for this subset. The percentages have different denominators and cannot be added.')
p('Most of the absolute reduction comes from PJA. The PJA-to-M9 comparison measures the incremental benefit of changing an existing installation.')
a.page('Controls','11   Which additions carry the gain?')
p('We first test the interpretation suggested by the mathematical example. M2 replaces matched first-sign votes in M8 with products. Both require the same three nonzero operands. The learned table shape, optimizer and active counts agree. M30 retains only the adjacent product over the single-sign base. M32 keeps that product and uses matched first signs in the other slots.')
table(['Contrast','Bytes saved','Change','Day interval (%)','W/T/L'],[
 detail('M8 → M2',subset['8_2']),detail('M30 → M2',subset['30_2']),detail('M32 → M2',subset['32_2']),
 detail('M31 → M2',subset['31_2']),detail('M31 → M9',subset['31_9']),
 detail('M29 → M9',subset['29_9']),detail('M2 → M34',subset['2_34']),
 detail('M2 → M35',subset['2_35']),detail('M35 → M34',subset['35_34'])],[21,19,14,28,18],9.5,18,5)
cap('Table 5. Paired contrasts on 128 native files. Change is a percentage of the first model. Some effects are small despite a high fraction of wins. These overlapping interventions cannot be added.')
p('**A stronger historical control.** M31 adds a learned intercept for each of the 27 ADCTC contexts to our single-sign base. It saved 250,709 bytes relative to M2. That reversal matters. Demonstrating that products beat matched first signs does not establish that the larger collection of products beats a full historical context scheme. M9 still improved on M31 by '+pct(subset['31_9'])+'.')
p('**Boundary channels.** M29 removes the two new normal differences while keeping value projections and earlier gradient evidence. Their inclusion reduced bytes by '+pct(subset['29_9'])+'. On the four pilot albums removing only the farther response cost 986 bytes, with mixed signs across groups. Removing the nonlinear tangential votes cost 6,888 bytes. These are modest parts of the whole M5-to-M9 difference.')
p('**Direct geometry test.** M34 bins the two normalized cosine-plane contrasts from (6) on up to nine isolated rectangles. Every available triple still emits a product, even in a zero bin. M35 uses unit spatial factors. Both helped. The simpler version saved 2,360 more bytes. We found no additional compression advantage from using the exact cosine weights in this intervention.')
sub('11.1   Public replay at fixed geometry')
def publicrow(key,label):
    s=pub[key];t=s['total']
    return [label,fmt(t['files']),fmt(t['5']),fmt(t['9']),pct(s['comparisons']['5_9']),pct(s['comparisons']['29_9'])]
table(['Cohort','Files','M5 bytes','M9 bytes','vs M5','vs M29'],[
 publicrow(k,n) for k,n in [('pilot','Pilots'),('evaluation','Related'),('control','Unrelated'),('single','Single phones')]],
 [24,10,18,18,15,15],9.4,17,1)
cap('Table 6. Public complete archives. M9 improved on M5 in all 13 related evaluation albums. The 1,155,197-byte difference includes multiple changes beyond the derivative channels.')
a.page('Pair results','12   The incremental value of another photo')
p('The reference experiment asks a practical question after the independent model is already installed. Can a collection encoder save enough on signs and magnitudes to pay for the reference map? Each candidate uses the same member names, original file digests, decoder and quantization. The two candidate directions are tested separately.')
def pr(label,t,k):
    r=pair(t,k)
    return [label,v(r,'baseline'),v(r,'actual'),pct(r),iv(r)]
table(['Comparison','Baseline','Selected','Change','Day interval (%)'],[
 pr('Native, optional',nat,'same'),pr('Native, forced',nat,'force'),pr('Native, bare',nat,'same_bare'),
 pr('Derived, optional',der,'same'),pr('Derived, forced',der,'force'),pr('Derived, bare',der,'same_bare')],
 [24,19,19,12,26],9.5,20)
cap('Table 7. All rows use M9. Optional compares two-direction selection with framed independent storage. Forced uses the later image as the child even on a loss. Bare gives the independent baseline free framing. In the forced rows, the second size is the forced choice.')
def policy(label,t):
    x=t['paired'].get('9',{})
    return [label,fmt(t['pairs']),v(x,'forward'),v(x,'backward'),v(x,'noReference'),v(x,'sideBytes')]
table(['Cohort','Pairs','Forward','Backward','Independent','Map bytes'],[policy('Native',nat),policy('Derived',der)],[19,11,15,17,19,19],9.6,20)
cap('Table 8. Forward uses the earlier capture as parent. Backward uses the later capture. Map costs include the length prefix. A tie with independence retains the independent encoding.')
p('For the 39 native pairs, 22 benefited from a reference after all side costs and 17 stayed independent. Simply forcing a forward reference grew 20 pairs. Trying the other direction in addition to optional forward coding saved '+pct(pair(nat,'one_way'))+'. Thus the ability to decline a reference and the ability to reverse it answer different questions.')
p('On the 200 rapid pairs, '+v(pair(der),'win')+' benefited from a reference. The optional policy saved '+v(pair(der),'saved')+' bytes beyond the independently framed M9 baseline. Its reduction from the derived JPEGs was '+pct(pair(der,'jpeg'))+'. The rapid sample differs in image source, processing, resolution, event rate and scene composition. We cannot attribute the contrast between cohorts solely to capture interval.')
sub('12.1   Denominators and variation across pairs')
p('Against stock PJA payloads with free framing, the entire selected M9 archives reduced native pair bytes by '+pct(pair(nat,'pja'))+' and derived pair bytes by '+pct(pair(der,'pja'))+'. These percentages include both sign-model and reference effects. Against the earlier policy with PJA anchors and the original conditional predictor on identical fields, M9 saved '+pct(nat['paired'].get('old_new'))+' and '+pct(der['paired'].get('old_new'))+', respectively.')
def quantile(t,i):
    return fmt((pair(t) or {}).get('p10MedianP90',[None]*3)[i],3)+'%'
p('The median saving from optional reference coding was '+quantile(nat,1)+' per native pair and '+quantile(der,1)+' per rapid pair. The 90th percentiles were '+quantile(nat,2)+' and '+quantile(der,2)+', respectively. The intervals in Table 7 resample '+v(pair(nat),'clusters')+' and '+v(pair(der),'clusters')+' capture days, respectively. They describe the change in total bytes, which gives more weight to larger pairs.')
a.page('Bias follow-up','13   A secondary test of sign imbalance')
p('On the 128 native files M31 also beat M5 by 42,601 bytes. Adding the 27-way table to M9 as M36 saved 391,346 bytes. The same addition on the four public pilot albums had saved only 382 bytes. Adding explicit collinear middle signs and products instead, M37, saved 6,237 bytes on the native subset. The odd votes in Section 6 cannot detect a purely even residual. A constant term tests its mean.')
sub('13.1   An independent coefficient count')
p('On the first 32 native files the earlier single-sign model forecast a negative sign with mean probability 50.158%, while 59.522% of 32,098,446 eligible events were negative. Thirty-one files had more negative signs than positive signs. The same public probe saw '+fmt(100*60488716/121739538,3)+'% negative signs. These differences provide a direct reason to admit features that do not reverse with a sign flip.')
table(['Input and component','Events','Negative signs','Fraction'],[
 ['Native, primary','32,078,100','19,095,294',fmt(100*19095294/32078100,3)+'%'],
 ['Native, embedded','20,346','10,463',fmt(100*10463/20346,3)+'%'],
 ['Public, primary','119,429,519','59,335,299',fmt(100*59335299/119429519,3)+'%'],
 ['Public, embedded','2,310,019','1,153,417',fmt(100*1153417/2310019,3)+'%']],[36,21,24,19],9.4,17)
cap('Table 9. Libjpeg 6b via jpeglib 1.0.2. For embedded parts, PJA supplied byte offsets. Primary plus embedded counts exactly match the diagnostic totals in both samples. The imbalance is present in the native primary coefficients themselves.')
p('Directed rounding can skew AC coefficients [21]. The data do not identify the camera processing that produced this imbalance. In particular, the positive or negative sign preference cannot be generalized to all phones or all encoders.')
sub('13.2   Selection and confirmation')
s=secondary.get('selection',{})
table(['Base M9','M36','M37','M38','M39','M40'],[[fmt(s.get(k)) for k in ['9','36','37','38','39','40']]],[1]*6,9,18)
cap('Table 10. Total independent bytes on the 32-file selection subset. M38 adds one intercept. M39 also conditions biases on position, size, frequency and block density. M40 adds the ADCTC table to M39. We selected M40 by the smallest total under the published follow-up rule.')
t=secondary.get('vs9')
p('The remaining 480 native files outside the larger 128-file subset had already been used for baseline comparisons. They had not been used for these candidate comparisons. On that confirmation set M9 used '+v(t,'baseline')+' bytes and M40 used '+v(t,'actual')+'. The additional reduction was '+pct(t)+' (95% day interval '+iv(t)+'%). The win/tie/loss count was '+wtl(t)+'. M40 reduced bytes by '+pct(secondary.get('vsPJA'))+' relative to stock PJA on those same files.')
p('On the 32 selection files, M39 alone saved 195,759 of the 197,388 bytes gained by M40 over M9. Only M40 advanced to the disjoint confirmation set in the same library. M9 remains primary.')
sub('13.3   End-to-end search on the native pairs')
search={} if draft and not (root/'study/search.json').exists() else read(root/'study/search.json')
w=search.get('vsFixed')
p('The client tested 468 fields across both models and directions. All 39 pairs used M40, with '+v(search.get('step'),'96')+' choosing the coarser global fit. Total size fell to '+v(w,'actual')+' bytes, saving '+v(w,'saved')+' ('+pct(w)+') over Table 7’s M9 policy. All 78 JPEGs were restored exactly. This exploratory test combines model and field search.')
a.page('Transfer, cost and interpretation','14   Transfer, runtime and limitations')
sub('14.1   Does the new bias term travel?')
def transfer(label,k):
    d=pub[k];u=d['total'];r=d['comparisons'].get('9_40',{})
    return [label,fmt(d['groups']),fmt(u['9']),fmt(u.get('40')),pct(r,4),v(r,'wins')]
table(['Public groups','Groups','M9 bytes','M40 bytes','Change','Wins'],[
    transfer(n,k) for n,k in [('Pilots','pilot'),('Related','evaluation'),('Unrelated','control'),('Single phones','single')]],
    [25,10,19,19,16,11],9.5,19)
cap('Table 11. M40 was chosen on the separate 32-file selection sample. The public images use the same saved fields, order and framing for both methods. Positive changes favor M40.')
p('The public sample was close to balanced overall. M40 saved just 6,313 bytes on the 13 related evaluation groups and lost on six. Smaller cells may still be biased, yet learning many intercepts from limited data can cost more than it saves. This weak transfer is why M40 remains optional.')
sub('14.2   Cost of an installed reader')
speed=read(root/'timings/serial.json') if (root/'timings/serial.json').exists() else {}
if not draft:assert speed['repeats']==4 and speed['inputBytes']==6049096
def timing(k):
    t=speed.get('median',{}).get(k,{})
    return ['PJA' if k=='pja' else 'M'+k,v(t,'bytes'),fmt(t.get('encodeSec'),3),fmt(t.get('decodeSec'),3)]
table(['Model','Payload bytes','Encode (s)','Decode (s)'],[timing(k) for k in ['pja','5','9','40']],[21,29,25,25],9.5,17,2)
cap('Table 12. Four serial, rotating-order trials summing two independent T01 files, 6,049,096 input bytes. Medians include process launches and codec I/O. One thread per process on an Intel Core i7-13700H under Windows x64. No field fitting, projection, wrapper or model selection.')
p('M9 uses 65,536 sign entries and 262,144 hashed reference entries. The sign and projection state together occupy 2,659,752 bytes per component coding unit, excluding image buffers and the existing PJA state. The client ZIP with both engines and the projector is about 4.5 MB. Vision dependencies are extra. On a small archive the cost of preserving the reader can outweigh any incremental savings.')
sub('14.3   Conclusion and availability')
p('The geometric result identifies an exact degeneracy between two sign features. The practical tests support three separate conclusions. Products beat a matched first-sign control. The full spatially weighted rectangle extension lost to a simpler magnitude-only version. A strong remaining signal in one camera population was sign imbalance. The ablations prevent attributing the entire system gain to the theorem.')
p('The [repository](https://github.com/leac87/compression) contains the manuscript, executable and build sources, public-input checksums, formal development and aggregate study data. Private photographs are unavailable for independent replay. The code is experimental, supports trusted JPEG inputs and provides no archival safety or universal compression guarantee. External replication and review are welcome.')
a.page('References','References')
refs=[
 ('Y. Bravo','PJA, packJPG Algorithm','Release 0.9.16, revision f73091d, 2026. See the version 7 coefficient loop','https://github.com/YadeWira/PJA/tree/f73091dd138ad446ab3b0b1d9b14e93975505d6e'),
 ('D. R. Horn, K. Elkabany, C. Lesniewski-Lass and K. Winstein','The design, implementation, and deployment of a system to transparently compress hundreds of petabytes of image files for a file-storage service','USENIX NSDI, pp. 1–15, 2017','https://www.usenix.org/conference/nsdi17/technical-sessions/presentation/horn'),
 ('N. Ponomarenko, V. Lukin, K. Egiazarian and J. Astola','ADCTC, advanced DCT-based image coder','LNLA, Fig. 4, p. 3, 2008','https://new.eurasip.org/Proceedings/Ext/LNLA2008/papers/cr1017.pdf#page=3'),
 ('PAQ8PX contributors','JpegModel.cpp','Revision a6e1bf1, lines 324–348, 419–450 and 1328–1368, 2026','https://github.com/hxim/paq8px/blob/a6e1bf1e1dca7964573fdca1c8d41814b3237521/src/model/JpegModel.cpp'),
 ('O. Miroshnichenko, M. Ponomarenko, V. Lukin and K. Egiazarian','Compression of signs of DCT coefficients for additional lossless compression of JPEG images','Electronic Imaging 30(13), IPAS-385, 2018','https://doi.org/10.2352/ISSN.2470-1173.2018.13.IPAS-385'),
 ('L. Guo et al.','Practical learned lossless JPEG recompression with multi-level cross-channel entropy model in the DCT domain','CVPR, 2022','https://arxiv.org/abs/2203.16357'),
 ('A. Filippov, V. Rufitskiy, A. Karabutov and J. Chen','Residual sign prediction in transform domain for next-generation video coding','APSIPA Transactions on Signal and Information Processing, 2019','https://doi.org/10.1017/ATSIP.2019.6'),
 ('J. Lainema','Transform sign compression in video encoding and decoding','WO2019185980A1, paragraphs 161–171, 2019','https://patents.google.com/patent/WO2019185980A1/en'),
 ('J. N. Shingala et al.','Sign prediction in video coding','EP4508851A1, paragraph 34(b), 2025','https://patents.google.com/patent/EP4508851A1/en'),
 ('J.-C. Hausmann and A. Knutson','Polygon spaces and Grassmannians','Section 6.1, arXiv dg-ga/9602012, 1996','https://arxiv.org/pdf/dg-ga/9602012#page=16'),
 ('A. Mandini and M. Pabiniak','On the Gromov width of polygon spaces','Section 4.1, arXiv 1501.00298, revised 2017','https://arxiv.org/pdf/1501.00298#page=16'),
 ('V. T. Khoi','On the symplectic volume of the moduli space of spherical and Euclidean polygons','Kodai Mathematical Journal 28, pp. 199–208, Proposition 3.1, 2005','https://arxiv.org/pdf/math/0507281#page=6'),
 ('H. Wu, X. Sun, J. Yang, W. Zeng and F. Wu','Lossless compression of JPEG coded photo collections','IEEE Transactions on Image Processing 25(6), pp. 2684–2696, 2016','https://doi.org/10.1109/TIP.2016.2551366'),
 ('OpenAI','Sharp binary-information contraction on the discrete cube','Research manuscript and formalization materials, September 2026','https://github.com/openai/math/tree/main/preprints/Sharp-binary-information-contraction-on-the-discrete-cube-September-24-2026'),
 ('H. Mahdavifar and A. Beirami','The most informative bit and beyond: A proof of the Courtade–Kumar conjecture and multibit extensions','Section VI.B, Eqs. 27–28, arXiv 2609.26444, 2026','https://arxiv.org/abs/2609.26444'),
 ('S. Della Pietra, V. Della Pietra and J. Lafferty','Inducing features of random fields','Proposition 3.2, arXiv cmp-lg/9506014, 1995','https://arxiv.org/pdf/cmp-lg/9506014#page=15'),
 ('O. Chapelle and L. Li','An empirical evaluation of Thompson sampling','NeurIPS, Algorithm 3, 2011','https://proceedings.neurips.cc/paper/2011/file/e53a0a2978c28872a4505bdb51db06dc-Paper.pdf#page=6'),
 ('B. Knoll and N. de Freitas','A machine learning perspective on predictive coding with PAQ','Section 3.2.3, arXiv 1108.3298, 2011','https://arxiv.org/abs/1108.3298'),
 ('Microsoft and contributors','Lepton JPEG Rust port','Revision ce95840. RPJA uses a modified local projection path','https://github.com/microsoft/lepton_jpeg_rust/tree/ce9584042c4c23abd40e71af21f74992458b29d2'),
 ('JPEG XL contributors','libjxl','Release 0.13.0, JPEG reconstruction mode','https://github.com/libjxl/libjxl/releases/tag/v0.13.0'),
 ('S. Agarwal and H. Farid','A JPEG corner artifact from directed rounding of DCT coefficients','Dartmouth Computer Science, Technical Report TR2018-838, 2018','https://digitalcommons.dartmouth.edu/cs_tr/375/')]
for i,rec in enumerate(refs,1):a.cite(i,*rec)
a.save(out/'README.md')
if not draft and '--data-only' not in sys.argv:
    typeset(a.path)
