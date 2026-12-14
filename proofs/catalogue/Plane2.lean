import VoteRectangle
noncomputable section
namespace SignBridge.Spatial.Catalogue.P2
open Table

set_option maxHeartbeats 4000000
set_option maxRecDepth 16000

/- A column is a literal natural number. Cell zero occupies its lowest
   eleven bits. The shift by 512 represents negative values exactly. -/
def cell (col : ℕ) (i : Fin 64) : ℤ :=
  Int.ofNat ((col / 2^(11*i.val)) % 2048) - 512

def block (a b c d : ℕ) : Plane := fun i =>
  ⟨cell a i, cell b i, cell c i, cell d i⟩

def Both (g : Plane) : Prop :=
  ∀ a b c d : ℤ, 0 ≤ a → 0 ≤ b → 0 ≤ c → 0 ≤ d →
    Gate (response g delta a b c d) (QuadAt g a b c d) ∧
    Gate (response g slope a b c 1) (TriangleAt g a b c)

theorem certify (g : Plane) (dx dy : Bool)
    (hx : mir g (mirror false dx) Row.horizontal)
    (hy : mir g (mirror true dy) Row.vertical)
    (hc : Coherent g) : Both g := by
  intro a b c d ha hb hc' hd
  exact rectangle ⟨⟨perm false dx,hx⟩,⟨perm true dy,hy⟩⟩ hc ha hb hc' hd


def k9 : ℕ := 21050822328033354065128573087685784332388856720419393114235867970526666080903058258987622946152864257554343784047548926888099237554173675382124548581659318529102399112424722069382909162367156180964671865207456293
def k10 : ℕ := 21050822328033354065128573097249315693103164459249591784778960376540041761425447625990847932985082864259475571596261354292003446303952791869276131185015605472208572924231762421125153352851507396420684230670973475
def k11 : ℕ := 21050822328033354065128573088352237271073119632045897751662071357975749701151038528460660945861535260369206923795017050325732259611195688834994747698988183357497162406697570794103192400067681634511177090734213664
def k12 : ℕ := 21050822328033354065128573096184316208936928680300074274063279916069475720464320053043666347619197091988185540444063790685205615447285626060976184671963854067711213349790502884947962909956941362623062096380635675
def k13 : ℕ := 21050822328033354065128573089814810442958439269612655815398682009667446948372139280024716899429383446879622535437122960293932637579697302325908530447811410957331960955661204780854531586277150575736678571928640021
def k14 : ℕ := 21050822328033354065128573094590385503205024262445717608212252083532696721047107291392133045955182175197287714049500519095840893035741365932198020738495760907901885146171510128470423199155718299364477603668748815
def k15 : ℕ := 21050822328033354065128573091672755248533710794556750642719928199456115150523948559492625360923735932431503905287348758389563681018773812956281254857658225660663075154744632917127850987736284510873608426483571207
def k17 : ℕ := 21050822328033354065128573110667036543324183460309715038283225541101724228906922738126686451337091146700905860462326138815602021734294181522471192657797745419030686075455616076925810097775141380466753714087238280
def k18 : ℕ := 21050822328033354065128573075601035780812692581782240145634737332292860749409383387136590041736095045807570224480140628941487605764957708599577893397133567495095938180108141048792578672498334211012795344650087040
def k19 : ℕ := 21050822328033354065128573107869348598544773886219069520548565351126118179839476556514443287350951596074854648324698702023489742441759734300503820713112198324751239272030784463683477528946777527197603325142837875
def k20 : ℕ := 21050822328033354065128573079594362411361639314093856109399106317089579739521672317883919172428817773993217507101678533753596774485730635902159104028388925325165199782419648867490449223390989793198116147779400290
def k21 : ℕ := 21050822328033354065128573102816475686350247357952663277610407851595390930511248711970485835716565627870545038293804726221065600949148661178515881384806015139590721823438499635833153110603085798842388152067015245
def k22 : ℕ := 21050822328033354065128573085571602763534647893516510711313178785322805877679593455746777052516766166281972461769716907502130817455769200254431707526647403484420879263356970746523426287469368628649336328965325365
def k23 : ℕ := 21050822328033354065128573096181078892857261514362817670496435872419456811862258222636859765079444061338537261888103784132579338267295492067726309355804039251772864846502849653731953256528547379158115556520729115
def k25 : ℕ := 21050822328033354065128573058328281905493400762514278568927868747046508394346856818042904040141791071349802695727798262141510618994528101345957779576854625479938601393453232197380500843673598141752261993687341826
def k26 : ℕ := 21050822328033354065128573124874064505290812505143453864282401653461630020258650298445722320074571096501511193462790096041163281288056124580169331853093409833996224107962291615549462139773642604389518798411213555
def k27 : ℕ := 21050822328033354065128573063524395897256584778473343164683268437998708242811105652211078955391421958182051316388829718191533965664117890798654130499583648838311450530988446838892071342939697912070757909263182555
def k28 : ℕ := 21050822328033354065128573117286737439452696754114383715872784241794973361253443666779707367700890546579568057961609939071110703347649012351095556110196730544593961415570526127313706802848051629385183645292704442
def k29 : ℕ := 21050822328033354065128573073231075567529176074342979472503484928240545910236724688564117889407781805792677158715993456713102299179852546467311787557336562464164933393000758932886369305836477762461021042513539730
def k30 : ℕ := 21050822328033354065128573105996373006761213213848690877954056205414319059650526108702770175955092423018265611678740522693158598184576133384504422248484841434854875451702374780048247279001450149765502959396350565
def k31 : ℕ := 21050822328033354065128573085838335933458837506034229614188571369553439430551951796964503931982917339941144234503724567090360354880568368196626846788629656423972771785200107205677797565156956940444366667965493811
def k33 : ℕ := 21050822328033354065128573139758905105972200718484989730240856824927053581182494488946805928327709020463178206919493791646247068699726249973063583388965402953327068266381987660938601776569396896339413269957143395
def k34 : ℕ := 21050822328033354065128573048241855965002496689199336703471989739181085785464862451958927168577067571467967540728390945088554724622733135013935005943405834235878798857514679403647648281264798916775486602343635790
def k35 : ℕ := 21050822328033354065128573132564405537489150337030187567129221648337268596410349188003045447714529907727390718276024572435340090763888210732237640132886573673422301283963198793830819302807778397559676870647991085
def k36 : ℕ := 21050822328033354065128573058624660811226473555209196511320607708471775685607594611089775794409672864515470101294999554035643313896391964992905286645186389298144690534941901644611454160990247707422641128781382400
def k37 : ℕ := 21050822328033354065128573119267555735921395707409078360955576337780068485462500171264204995311196092558604873987922477632685276987496692497605210519507536806335321358421532916326278061683042264690484240288377545
def k38 : ℕ := 21050822328033354065128573074165485650933514195565765931826212604653724608801398890742338081765712892603518418530380485843630819984004278829601044867285060559692768319095268426736043880182159372951517292260594315
def k39 : ℕ := 21050822328033354065128573102015563012485508387861084464228423194840016972285593749444071156754302539184357515169853005570696684937882040999296278180744754422955637797154291979808745975192798383873827532370983495
def k41 : ℕ := 21050822328033354065128573041324861516377380177030204797648796706911473167865719964006711821214674825065975129187935938712170363605458343619976377480961682813850417340740573520930591162151443632782550852569807746
def k42 : ℕ := 21050822328033354065128573140811444514061560367495253212479791576364938020820165943557477825843083614235189932074938662914061204490017896785928166488443623535355064970060102639130876476409956398398556971254201195
def k43 : ℕ := 21050822328033354065128573049185359885292922239003562064048303247325337568087204518434280098453910478554960598297326411675056297665756175912611800179846497459419180435743963505489545442530145069662642461301644103
def k44 : ℕ := 21050822328033354065128573129496943434468109727642160073173930893382372561353295197698670827397594011063398626095386291518601013698632339584314414188392841308121676867282093727889488172636739799741522492753662742
def k45 : ℕ := 21050822328033354065128573063546105404976697468216420584044636730316966866614008941954680557539250135407736733206825659479407593476437301739040470396203065279744952192762462676682787831246847390360116572801200859
def k46 : ℕ := 21050822328033354065128573112627821373500832253756359690420837304702516235450326763407016830311845090591769838281522890235027637657566292442401995233255203188894247411671567281766717905517433465033544496474008215
def k47 : ℕ := 21050822328033354065128573082390668604227813758255966690459413489112510473848557971913540397280538203795403400279539596589435451043463360017123850381929248438881396917705319124813539425842466747856495010952849997
def k49 : ℕ := 21050822328033354065128573136172231947334381809445848441330194272919072232065318629504407080508395878539450589747675745979271938963961270312355891581370767629312323773083783694726756662010069502579172260542198600
def k50 : ℕ := 21050822328033354065128573051562181269467844711599061835995331465247106001626079473539962397026382155699048474094372118069671644227988864921919589565661252472343089287074135600041064805089701816783131356089811765
def k51 : ℕ := 21050822328033354065128573129510751950882948536692924260263516152143738635275513971895750818679174415770136348791363992812069940448804521684188425590247399336277789923657852676639383429819810431129364193151417110
def k52 : ℕ := 21050822328033354065128573061146333788457917538872541803262484272055961622450907781534873252122370581371005289232491463371636154385987596517414433627305659640333882570629904947494035020735731597060984807952521965
def k53 : ℕ := 21050822328033354065128573117277538649434028597101652754801853717464496059442682603681299363772112154660720979423107983059406075211618258261618868727132107361835909875981574216612789831109900165944294108645671610
def k54 : ℕ := 21050822328033354065128573075624495017947691706928893260556322890386291558755494711657013171661389353305202944931719270847915235830851941152770356361183823675855803601303662534500588246307941604147769262637210240
def k55 : ℕ := 21050822328033354065128573101219827838248278628986274665112331703344038214378502985538485245550289410212546072220984363079780669221041584363663124721083100166662026551829964121652656946439524580762923121509020225
def k57 : ℕ := 21050822328033354065128573067627023349341559595203473624458134612671434081285117857128822590942718865516400727416016852967258938790602117676000803013031443955199730705649349330233833202467829233572815894102737596
def k58 : ℕ := 21050822328033354065128573116241322400916863444142386037380997476062479783957396853502611331767903052183807501103388135694500047572967078968989003571411310094716790061616411949893634035932893396214609506607452850
def k59 : ℕ := 21050822328033354065128573071357771368090236341407768125243326824137623168681917656947226311387569110945598308190210272982317644219703058079962237079505959283542103075682315516178773643473067963282936785724693152
def k60 : ℕ := 21050822328033354065128573110650755920422581007631896313893218018896470868098436455390399891303571322308389906784573562996948880127213622700900309818320653509469613318969370603516283037003331532258186764208554632
def k61 : ℕ := 21050822328033354065128573078405132908966856616716153526960717516386790518557092885272900238669892419106057613368295258188389675474916841408630784535107510928310910602557059181365687862643724954758350232762327659
def k62 : ℕ := 21050822328033354065128573102415403849626313406953326739841897212613392051257254754069606953836313436461405192217125612433956094075369415576895284018090527532379749716302398354564152500513676060229357502005408330
def k63 : ℕ := 21050822328033354065128573087694792164025385052168848893622690436439019684951635363108627701526679410095253120907029542712686144619166566193160953839386188055014046979996572576690069395273596482777769388257618469

theorem plane2_x1_2_y1_2 : Both (block k9 k10 k17 k18) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y1_2


theorem plane2_x1_2_y1_4 : Both (block k9 k10 k33 k34) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y1_4


theorem plane2_x1_2_y1_6 : Both (block k9 k10 k49 k50) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y1_6


theorem plane2_x1_2_y2_3 : Both (block k17 k18 k25 k26) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y2_3


theorem plane2_x1_2_y2_5 : Both (block k17 k18 k41 k42) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y2_5


theorem plane2_x1_2_y2_7 : Both (block k17 k18 k57 k58) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y2_7


theorem plane2_x1_2_y3_4 : Both (block k25 k26 k33 k34) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y3_4


theorem plane2_x1_2_y3_6 : Both (block k25 k26 k49 k50) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y3_6


theorem plane2_x1_2_y4_5 : Both (block k33 k34 k41 k42) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y4_5


theorem plane2_x1_2_y4_7 : Both (block k33 k34 k57 k58) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y4_7


theorem plane2_x1_2_y5_6 : Both (block k41 k42 k49 k50) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y5_6


theorem plane2_x1_2_y6_7 : Both (block k49 k50 k57 k58) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_2_y6_7


theorem plane2_x1_4_y1_2 : Both (block k9 k12 k17 k20) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y1_2


theorem plane2_x1_4_y1_4 : Both (block k9 k12 k33 k36) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y1_4


theorem plane2_x1_4_y1_6 : Both (block k9 k12 k49 k52) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y1_6


theorem plane2_x1_4_y2_3 : Both (block k17 k20 k25 k28) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y2_3


theorem plane2_x1_4_y2_5 : Both (block k17 k20 k41 k44) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y2_5


theorem plane2_x1_4_y2_7 : Both (block k17 k20 k57 k60) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y2_7


theorem plane2_x1_4_y3_4 : Both (block k25 k28 k33 k36) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y3_4


theorem plane2_x1_4_y3_6 : Both (block k25 k28 k49 k52) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y3_6


theorem plane2_x1_4_y4_5 : Both (block k33 k36 k41 k44) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y4_5


theorem plane2_x1_4_y4_7 : Both (block k33 k36 k57 k60) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y4_7


theorem plane2_x1_4_y5_6 : Both (block k41 k44 k49 k52) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y5_6


theorem plane2_x1_4_y6_7 : Both (block k49 k52 k57 k60) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_4_y6_7


theorem plane2_x1_6_y1_2 : Both (block k9 k14 k17 k22) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y1_2


theorem plane2_x1_6_y1_4 : Both (block k9 k14 k33 k38) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y1_4


theorem plane2_x1_6_y1_6 : Both (block k9 k14 k49 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y1_6


theorem plane2_x1_6_y2_3 : Both (block k17 k22 k25 k30) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y2_3


theorem plane2_x1_6_y2_5 : Both (block k17 k22 k41 k46) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y2_5


theorem plane2_x1_6_y2_7 : Both (block k17 k22 k57 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y2_7


theorem plane2_x1_6_y3_4 : Both (block k25 k30 k33 k38) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y3_4


theorem plane2_x1_6_y3_6 : Both (block k25 k30 k49 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y3_6


theorem plane2_x1_6_y4_5 : Both (block k33 k38 k41 k46) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y4_5


theorem plane2_x1_6_y4_7 : Both (block k33 k38 k57 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y4_7


theorem plane2_x1_6_y5_6 : Both (block k41 k46 k49 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y5_6


theorem plane2_x1_6_y6_7 : Both (block k49 k54 k57 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x1_6_y6_7


theorem plane2_x2_3_y1_2 : Both (block k10 k11 k18 k19) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y1_2


theorem plane2_x2_3_y1_4 : Both (block k10 k11 k34 k35) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y1_4


theorem plane2_x2_3_y1_6 : Both (block k10 k11 k50 k51) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y1_6


theorem plane2_x2_3_y2_3 : Both (block k18 k19 k26 k27) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y2_3


theorem plane2_x2_3_y2_5 : Both (block k18 k19 k42 k43) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y2_5


theorem plane2_x2_3_y2_7 : Both (block k18 k19 k58 k59) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y2_7


theorem plane2_x2_3_y3_4 : Both (block k26 k27 k34 k35) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y3_4


theorem plane2_x2_3_y3_6 : Both (block k26 k27 k50 k51) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y3_6


theorem plane2_x2_3_y4_5 : Both (block k34 k35 k42 k43) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y4_5


theorem plane2_x2_3_y4_7 : Both (block k34 k35 k58 k59) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y4_7


theorem plane2_x2_3_y5_6 : Both (block k42 k43 k50 k51) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y5_6


theorem plane2_x2_3_y6_7 : Both (block k50 k51 k58 k59) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_3_y6_7


theorem plane2_x2_5_y1_2 : Both (block k10 k13 k18 k21) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y1_2


theorem plane2_x2_5_y1_4 : Both (block k10 k13 k34 k37) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y1_4


theorem plane2_x2_5_y1_6 : Both (block k10 k13 k50 k53) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y1_6


theorem plane2_x2_5_y2_3 : Both (block k18 k21 k26 k29) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y2_3


theorem plane2_x2_5_y2_5 : Both (block k18 k21 k42 k45) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y2_5


theorem plane2_x2_5_y2_7 : Both (block k18 k21 k58 k61) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y2_7


theorem plane2_x2_5_y3_4 : Both (block k26 k29 k34 k37) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y3_4


theorem plane2_x2_5_y3_6 : Both (block k26 k29 k50 k53) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y3_6


theorem plane2_x2_5_y4_5 : Both (block k34 k37 k42 k45) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y4_5


theorem plane2_x2_5_y4_7 : Both (block k34 k37 k58 k61) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y4_7


theorem plane2_x2_5_y5_6 : Both (block k42 k45 k50 k53) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y5_6


theorem plane2_x2_5_y6_7 : Both (block k50 k53 k58 k61) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_5_y6_7


theorem plane2_x2_7_y1_2 : Both (block k10 k15 k18 k23) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y1_2


theorem plane2_x2_7_y1_4 : Both (block k10 k15 k34 k39) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y1_4


theorem plane2_x2_7_y1_6 : Both (block k10 k15 k50 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y1_6


theorem plane2_x2_7_y2_3 : Both (block k18 k23 k26 k31) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y2_3


theorem plane2_x2_7_y2_5 : Both (block k18 k23 k42 k47) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y2_5


theorem plane2_x2_7_y2_7 : Both (block k18 k23 k58 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y2_7


theorem plane2_x2_7_y3_4 : Both (block k26 k31 k34 k39) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y3_4


theorem plane2_x2_7_y3_6 : Both (block k26 k31 k50 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y3_6


theorem plane2_x2_7_y4_5 : Both (block k34 k39 k42 k47) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y4_5


theorem plane2_x2_7_y4_7 : Both (block k34 k39 k58 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y4_7


theorem plane2_x2_7_y5_6 : Both (block k42 k47 k50 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y5_6


theorem plane2_x2_7_y6_7 : Both (block k50 k55 k58 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x2_7_y6_7


theorem plane2_x3_4_y1_2 : Both (block k11 k12 k19 k20) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y1_2


theorem plane2_x3_4_y1_4 : Both (block k11 k12 k35 k36) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y1_4


theorem plane2_x3_4_y1_6 : Both (block k11 k12 k51 k52) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y1_6


theorem plane2_x3_4_y2_3 : Both (block k19 k20 k27 k28) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y2_3


theorem plane2_x3_4_y2_5 : Both (block k19 k20 k43 k44) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y2_5


theorem plane2_x3_4_y2_7 : Both (block k19 k20 k59 k60) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y2_7


theorem plane2_x3_4_y3_4 : Both (block k27 k28 k35 k36) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y3_4


theorem plane2_x3_4_y3_6 : Both (block k27 k28 k51 k52) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y3_6


theorem plane2_x3_4_y4_5 : Both (block k35 k36 k43 k44) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y4_5


theorem plane2_x3_4_y4_7 : Both (block k35 k36 k59 k60) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y4_7


theorem plane2_x3_4_y5_6 : Both (block k43 k44 k51 k52) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y5_6


theorem plane2_x3_4_y6_7 : Both (block k51 k52 k59 k60) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_4_y6_7


theorem plane2_x3_6_y1_2 : Both (block k11 k14 k19 k22) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y1_2


theorem plane2_x3_6_y1_4 : Both (block k11 k14 k35 k38) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y1_4


theorem plane2_x3_6_y1_6 : Both (block k11 k14 k51 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y1_6


theorem plane2_x3_6_y2_3 : Both (block k19 k22 k27 k30) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y2_3


theorem plane2_x3_6_y2_5 : Both (block k19 k22 k43 k46) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y2_5


theorem plane2_x3_6_y2_7 : Both (block k19 k22 k59 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y2_7


theorem plane2_x3_6_y3_4 : Both (block k27 k30 k35 k38) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y3_4


theorem plane2_x3_6_y3_6 : Both (block k27 k30 k51 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y3_6


theorem plane2_x3_6_y4_5 : Both (block k35 k38 k43 k46) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y4_5


theorem plane2_x3_6_y4_7 : Both (block k35 k38 k59 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y4_7


theorem plane2_x3_6_y5_6 : Both (block k43 k46 k51 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y5_6


theorem plane2_x3_6_y6_7 : Both (block k51 k54 k59 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x3_6_y6_7


theorem plane2_x4_5_y1_2 : Both (block k12 k13 k20 k21) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y1_2


theorem plane2_x4_5_y1_4 : Both (block k12 k13 k36 k37) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y1_4


theorem plane2_x4_5_y1_6 : Both (block k12 k13 k52 k53) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y1_6


theorem plane2_x4_5_y2_3 : Both (block k20 k21 k28 k29) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y2_3


theorem plane2_x4_5_y2_5 : Both (block k20 k21 k44 k45) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y2_5


theorem plane2_x4_5_y2_7 : Both (block k20 k21 k60 k61) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y2_7


theorem plane2_x4_5_y3_4 : Both (block k28 k29 k36 k37) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y3_4


theorem plane2_x4_5_y3_6 : Both (block k28 k29 k52 k53) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y3_6


theorem plane2_x4_5_y4_5 : Both (block k36 k37 k44 k45) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y4_5


theorem plane2_x4_5_y4_7 : Both (block k36 k37 k60 k61) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y4_7


theorem plane2_x4_5_y5_6 : Both (block k44 k45 k52 k53) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y5_6


theorem plane2_x4_5_y6_7 : Both (block k52 k53 k60 k61) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_5_y6_7


theorem plane2_x4_7_y1_2 : Both (block k12 k15 k20 k23) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y1_2


theorem plane2_x4_7_y1_4 : Both (block k12 k15 k36 k39) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y1_4


theorem plane2_x4_7_y1_6 : Both (block k12 k15 k52 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y1_6


theorem plane2_x4_7_y2_3 : Both (block k20 k23 k28 k31) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y2_3


theorem plane2_x4_7_y2_5 : Both (block k20 k23 k44 k47) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y2_5


theorem plane2_x4_7_y2_7 : Both (block k20 k23 k60 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y2_7


theorem plane2_x4_7_y3_4 : Both (block k28 k31 k36 k39) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y3_4


theorem plane2_x4_7_y3_6 : Both (block k28 k31 k52 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y3_6


theorem plane2_x4_7_y4_5 : Both (block k36 k39 k44 k47) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y4_5


theorem plane2_x4_7_y4_7 : Both (block k36 k39 k60 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y4_7


theorem plane2_x4_7_y5_6 : Both (block k44 k47 k52 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y5_6


theorem plane2_x4_7_y6_7 : Both (block k52 k55 k60 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x4_7_y6_7


theorem plane2_x5_6_y1_2 : Both (block k13 k14 k21 k22) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y1_2


theorem plane2_x5_6_y1_4 : Both (block k13 k14 k37 k38) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y1_4


theorem plane2_x5_6_y1_6 : Both (block k13 k14 k53 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y1_6


theorem plane2_x5_6_y2_3 : Both (block k21 k22 k29 k30) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y2_3


theorem plane2_x5_6_y2_5 : Both (block k21 k22 k45 k46) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y2_5


theorem plane2_x5_6_y2_7 : Both (block k21 k22 k61 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y2_7


theorem plane2_x5_6_y3_4 : Both (block k29 k30 k37 k38) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y3_4


theorem plane2_x5_6_y3_6 : Both (block k29 k30 k53 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y3_6


theorem plane2_x5_6_y4_5 : Both (block k37 k38 k45 k46) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y4_5


theorem plane2_x5_6_y4_7 : Both (block k37 k38 k61 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y4_7


theorem plane2_x5_6_y5_6 : Both (block k45 k46 k53 k54) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y5_6


theorem plane2_x5_6_y6_7 : Both (block k53 k54 k61 k62) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x5_6_y6_7


theorem plane2_x6_7_y1_2 : Both (block k14 k15 k22 k23) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y1_2


theorem plane2_x6_7_y1_4 : Both (block k14 k15 k38 k39) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y1_4


theorem plane2_x6_7_y1_6 : Both (block k14 k15 k54 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y1_6


theorem plane2_x6_7_y2_3 : Both (block k22 k23 k30 k31) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y2_3


theorem plane2_x6_7_y2_5 : Both (block k22 k23 k46 k47) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y2_5


theorem plane2_x6_7_y2_7 : Both (block k22 k23 k62 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y2_7


theorem plane2_x6_7_y3_4 : Both (block k30 k31 k38 k39) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y3_4


theorem plane2_x6_7_y3_6 : Both (block k30 k31 k54 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y3_6


theorem plane2_x6_7_y4_5 : Both (block k38 k39 k46 k47) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y4_5


theorem plane2_x6_7_y4_7 : Both (block k38 k39 k62 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y4_7


theorem plane2_x6_7_y5_6 : Both (block k46 k47 k54 k55) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y5_6


theorem plane2_x6_7_y6_7 : Both (block k54 k55 k62 k63) := by
  apply certify _ false true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane2_x6_7_y6_7

end SignBridge.Spatial.Catalogue.P2
