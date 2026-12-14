import VoteRectangle
noncomputable section
namespace SignBridge.Spatial.Catalogue.P1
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


def k9 : ℕ := 21050079215988381442291112990440149141410138645766868712997695368656543825550831622418741610212460975833038426079874890273161884843180827530912593568529612219451434823213029779603989526051064792603832321425156645
def k10 : ℕ := 21053553162196679678563353409412367771581629508871703976588718810716191581705988044905771045442778354438532904371896683774838580637325595980697297372438321782191256414190906354179237657836745914106738886732808840
def k11 : ℕ := 21045643415267439818573917764130612988027757848882106364271575674228186465386437370401631862191413567289558738631971585506287216618864327276107569157408428637025389677604579934989399754880700550916184502948997890
def k12 : ℕ := 21057945694579371763298145601638754018395253421888571617556408404026163515175993824480958487461327659776452070829472412860814756488160176803189033425567263397142023548715901012839955570608001684365084423663649635
def k13 : ℕ := 21043079810287366962417425203139363470333279021336137347507706927800893549414447847438601991470416951966528773784456559227723225440031876009696852543605597693291794615253568654256076875232869755720475674753289090
def k14 : ℕ := 21057399374380083373373851443886199872348542450738712120365527715678851452134370069643907791214656207601980067772009397849028102386394042338359422837750335980679657078738316178437729775138988978935027191194420040
def k15 : ℕ := 21047053360184934423093069357374341034117952297607677622548022012186069379708856333662282134661903348063002275173954131745335957911260626884420894668100781386825619490581712113982774846677740184018872791317422780
def k17 : ℕ := 21051525269206460880696200796635604727213292018792083888796426622480909638531327969470486374188099237411329660089181691253465165433681391153715741703025684768146932556948105227492934608324679907777116611200289315
def k18 : ℕ := 21048252128292057422685801048739621083948275856914213347005546395309374433158607919148729256400550119977732075965460278964478270758787167834599722202672137240523516630461742308065061538585452376971325227754957440
def k19 : ℕ := 21055700145661970466851821682368851160366182959776992073106312097402348876020037242571831871460190007221793264358989762643364162414760539159322935228394922464926935134414867583312481973930446576039228362989097715
def k20 : ℕ := 21044120343733720512484524591149255324814123069635079216069630127690352191148174463711383618209506549195090915927129123760942769023195075274138098988808384106581357293454777908267062371529119288407718917380768590
def k21 : ℕ := 21058103498385441525905685680202923791690837503905510242570861083655142715908638232189587154145081803105307321497050096290046503305071489918953804252277173099206333545846515007865263387677358127672909215415358315
def k22 : ℕ := 21044626267932591805676267824436050164485641225900639302625603457313934767098958825202449154389540628179748397428419572547624859502164650447380205407695735754957986239156129330823018479955117027466754175893920565
def k23 : ℕ := 21054390833452383613125460327893237021568082676431901926453690684940211818077606397122967696354166814800578070892708792152438400828927212652064973411151326517165282686006956602914556920757921539712190634019635890
def k25 : ℕ := 21050179643163261893592020020375837574941607490062384277487605027316505374761457211978819480611936505122610607168680780555312928853010110967176434700404548991891660866036127272074668526993133775203424447191177760
def k26 : ℕ := 21053131495614132802045065701001427696051221223595330307213488374010248897603235991677092331931529188367509940242513894861141318062861967275413614214561885201934090373309487575814483467527255283445141480448268915
def k27 : ℕ := 21046426276339372923839605747003713764006741057009006412510388341030632280566875516118746597453043951637527322053103863211048305953430201665728769749956041471917448468682182047743212657853239263579724990752570075
def k28 : ℕ := 21056862140231526817661083867848463089479618949543359904098676321781562195614252169009652712611794402559825321779376722479049234085122751176036609222045752489129019170135357024851178544880091283274454230270739245
def k29 : ℕ := 21044263253004803529446551362571547352443912376269972962297288537180262393407029780493735386012537812178742305764442404996910575489161503058118469800646214591728586308365167832521736437542446657511703456011268935
def k30 : ℕ := 21056396778480287633323178702238624198142437002421532859747949641527542548933303455770698896730290753126025657254179754298610454734812116881995050443508993748321071699879951855773345977449317748413475762720717590
def k31 : ℕ := 21047614684362361579238456505986023223772929914212018834376033701181145010276288814450880534292880608719124743418345093413913443025224904541797070288640190516514660257867555418686581008957967754050262956719393440
def k33 : ℕ := 21051364595535907548335597545789253278037882197619619880939546204851728510846973720680168052782463301299536266860958387696550316168910878524824754388580265799384066672159681809545658829758804627965766844023935515
def k34 : ℕ := 21048854514722991029891428023805453781196040512113359242563250113519602436601737593459473081327284288955794314859062475848320587634108356278260848576801589135428275346318771169512950444388084309250620578524846690
def k35 : ℕ := 21054555962590895773010868313457402902067196381532454660500896596164522504391988283180662943360313833859370346323499407542226698146459088494057123118348202763003381090756122792322546258411913967662664174902997690
def k36 : ℕ := 21045685477791718767293613762170447207941539743257917384731343751930612363694094463827523004326438687365114864447104883950588676273371277726236319690988618736476796807014208150597456339741292512334391796875395840
def k37 : ℕ := 21056398540198844949302942888316727452680067307625698049542593067211383975077753158615956618867411782489169319601119446642687629381689968824029580156284828764361344645851883433959711919256133578258819583415245590
def k38 : ℕ := 21046069998581995039150499341538960083052382054341733535163385911525122627961147855657581418077303275643076775238095068649638953235558402471500412086318561947322887065442932514542130126815069248846035591492899565
def k39 : ℕ := 21053548822703778316909873208336105526723232213220358273891174148357705233011534797688783238251578706612979287553237295963230072451964830380159156738264057079020189387536397855801249720824885425110414823118088840
def k41 : ℕ := 21050400563329490442981915714695830617718847627295640853367917358617255707037006136164008917412874684520115366934711254118407996758119943195771398270362394142319427437161519185536631090478925072070746366872205845
def k42 : ℕ := 21052368464963403602533302517648381202003084227673709301923897916154096645491396414380786348999701252466105472204918929514751918564560488308171228970945985275743758180608454019784553260438363699001443257228159565
def k43 : ℕ := 21047891620368999512143317676999441737511878645751107335298531464882752126041723697938912098968181559059539679143160508998047136930975990347542902237009386184925610336146615205942605411672993289853059582154474130
def k44 : ℕ := 21054855558105888029444302879374175775158852448652779509178845884430032807793350158330920994730304338203399108384711536549353778269743277781568167398191113096090206319997237152477113331930193841637988973996409545
def k45 : ℕ := 21046429548792317193541761609229518538198805384534067764961229754676673284231130653652249582628937187787631092191309864505111809937339325177635034062791607496275083042868919780371974589119159980375793984219040475
def k46 : ℕ := 21054551995754092833988898979010939203388932237492281375127738670394945083731258308211653290444635289496930498667682097844486704957326228459519797354742924502062919911839244582578218745931921001886145421813205690
def k47 : ℕ := 21048677213573412531556118066173374813056701277847779997809941186001899543073519371567682163854713382183052790612943852979677712935225729478148391967963585876266165522096569792473877279851617539324903922762111595
def k49 : ℕ := 21051123580131190735182677429453539042875624140591041947605623347661527659015033130306565050589927785516314066719878956312157314146898132809671954076927053371098105867073926170628361140604547446119270697367820815
def k50 : ℕ := 21049758104167158062013996421735198650272788070724651543977881424119410253039214872574106617258164338539945525435620843508476712420106787936572970472408853712737308244594818118971185368339489979663685221115648565
def k51 : ℕ := 21052849730690284176958720889787978067259624666848576066347164347659713581860913850417496008225802590672656219484075758666860053112803291954428160806312941913802492745761695771137500220002431208685363303160113765
def k52 : ℕ := 21048033178878716149507247518668876825582923722411615383224436988871707419525336664556492499351940860277936872265777801584917577332013026490520835893634589273518055305221757604184063022278640546530730733405733515
def k53 : ℕ := 21053851140726069554420086646537276289909617800513692074369338625561518024753863219658823136607294621813022556795401465444731863348184894455238807583630591549802254918878284803402941891528716835526389920586033815
def k54 : ℕ := 21048255675083574338400113643198758896892455810620174914396317085336238093787359349028080973174388211836903639054422043221584611490936248581409714331866821230221576702803502330314913314641542086341869716386765440
def k55 : ℕ := 21052305867515202446729206469918880839318078958225588018966185662651677830546985037181505867191589041741656153918207444691275872189714065289930460106505296096842690682738199649178848540872778993684094625730249290
def k57 : ℕ := 21050681729996180612244374040430341462247270748544657975721436752020887492291754960055557842828468067543016564358964864923266436776511358348443728330948504689545510779342833582801583066134677802054233782725145095
def k58 : ℕ := 21051364477780747635876462957215071435552527265501088696767286750330626981965520512587827187411575184824202974832135352122052834831218146852560596537605392037980112136014136236441012153848806161212177742537241115
def k59 : ℕ := 21049798588892986640303365393898128759049749451086299974685021130915281993586820329230712820577087403033091961461377678094073900930195987463554838211258281757393670715690927935878294319994193900770070436684839475
def k60 : ℕ := 21052247001342557604762487594391524548229755915018812365725378786906631215512592859621482540135981080999389957651389728661953121860487646255327908802736153374391455315521558605467721974351600856878173547299603015
def k61 : ℕ := 21049277837649366136663025650332964642361465648214424604223553622881586068468066245377727738715966231698828726873974753400634817660846043087217334006133256156123684458622125231597000326280180136908612612834339405
def k62 : ℕ := 21052125705642418513588686037304916349947133893825864462064180331897723775424670490341755228268012060017066171979698760654738927479683397370228659871718452914411351889580800297793622434518481868207393521615577665
def k63 : ℕ := 21050080568080633033835342730760354016638622279943251257149708517735487876883940233556646284837615586556418345125211384728804984391361708055160070255410226640831185001841822872094271058820784865743163345991490085

theorem plane1_x1_2_y1_2 : Both (block k9 k10 k17 k18) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y1_2


theorem plane1_x1_2_y1_4 : Both (block k9 k10 k33 k34) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y1_4


theorem plane1_x1_2_y1_6 : Both (block k9 k10 k49 k50) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y1_6


theorem plane1_x1_2_y2_3 : Both (block k17 k18 k25 k26) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y2_3


theorem plane1_x1_2_y2_5 : Both (block k17 k18 k41 k42) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y2_5


theorem plane1_x1_2_y2_7 : Both (block k17 k18 k57 k58) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y2_7


theorem plane1_x1_2_y3_4 : Both (block k25 k26 k33 k34) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y3_4


theorem plane1_x1_2_y3_6 : Both (block k25 k26 k49 k50) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y3_6


theorem plane1_x1_2_y4_5 : Both (block k33 k34 k41 k42) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y4_5


theorem plane1_x1_2_y4_7 : Both (block k33 k34 k57 k58) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y4_7


theorem plane1_x1_2_y5_6 : Both (block k41 k42 k49 k50) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y5_6


theorem plane1_x1_2_y6_7 : Both (block k49 k50 k57 k58) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_2_y6_7


theorem plane1_x1_4_y1_2 : Both (block k9 k12 k17 k20) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y1_2


theorem plane1_x1_4_y1_4 : Both (block k9 k12 k33 k36) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y1_4


theorem plane1_x1_4_y1_6 : Both (block k9 k12 k49 k52) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y1_6


theorem plane1_x1_4_y2_3 : Both (block k17 k20 k25 k28) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y2_3


theorem plane1_x1_4_y2_5 : Both (block k17 k20 k41 k44) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y2_5


theorem plane1_x1_4_y2_7 : Both (block k17 k20 k57 k60) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y2_7


theorem plane1_x1_4_y3_4 : Both (block k25 k28 k33 k36) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y3_4


theorem plane1_x1_4_y3_6 : Both (block k25 k28 k49 k52) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y3_6


theorem plane1_x1_4_y4_5 : Both (block k33 k36 k41 k44) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y4_5


theorem plane1_x1_4_y4_7 : Both (block k33 k36 k57 k60) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y4_7


theorem plane1_x1_4_y5_6 : Both (block k41 k44 k49 k52) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y5_6


theorem plane1_x1_4_y6_7 : Both (block k49 k52 k57 k60) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_4_y6_7


theorem plane1_x1_6_y1_2 : Both (block k9 k14 k17 k22) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y1_2


theorem plane1_x1_6_y1_4 : Both (block k9 k14 k33 k38) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y1_4


theorem plane1_x1_6_y1_6 : Both (block k9 k14 k49 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y1_6


theorem plane1_x1_6_y2_3 : Both (block k17 k22 k25 k30) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y2_3


theorem plane1_x1_6_y2_5 : Both (block k17 k22 k41 k46) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y2_5


theorem plane1_x1_6_y2_7 : Both (block k17 k22 k57 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y2_7


theorem plane1_x1_6_y3_4 : Both (block k25 k30 k33 k38) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y3_4


theorem plane1_x1_6_y3_6 : Both (block k25 k30 k49 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y3_6


theorem plane1_x1_6_y4_5 : Both (block k33 k38 k41 k46) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y4_5


theorem plane1_x1_6_y4_7 : Both (block k33 k38 k57 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y4_7


theorem plane1_x1_6_y5_6 : Both (block k41 k46 k49 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y5_6


theorem plane1_x1_6_y6_7 : Both (block k49 k54 k57 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x1_6_y6_7


theorem plane1_x2_3_y1_2 : Both (block k10 k11 k18 k19) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y1_2


theorem plane1_x2_3_y1_4 : Both (block k10 k11 k34 k35) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y1_4


theorem plane1_x2_3_y1_6 : Both (block k10 k11 k50 k51) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y1_6


theorem plane1_x2_3_y2_3 : Both (block k18 k19 k26 k27) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y2_3


theorem plane1_x2_3_y2_5 : Both (block k18 k19 k42 k43) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y2_5


theorem plane1_x2_3_y2_7 : Both (block k18 k19 k58 k59) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y2_7


theorem plane1_x2_3_y3_4 : Both (block k26 k27 k34 k35) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y3_4


theorem plane1_x2_3_y3_6 : Both (block k26 k27 k50 k51) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y3_6


theorem plane1_x2_3_y4_5 : Both (block k34 k35 k42 k43) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y4_5


theorem plane1_x2_3_y4_7 : Both (block k34 k35 k58 k59) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y4_7


theorem plane1_x2_3_y5_6 : Both (block k42 k43 k50 k51) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y5_6


theorem plane1_x2_3_y6_7 : Both (block k50 k51 k58 k59) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_3_y6_7


theorem plane1_x2_5_y1_2 : Both (block k10 k13 k18 k21) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y1_2


theorem plane1_x2_5_y1_4 : Both (block k10 k13 k34 k37) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y1_4


theorem plane1_x2_5_y1_6 : Both (block k10 k13 k50 k53) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y1_6


theorem plane1_x2_5_y2_3 : Both (block k18 k21 k26 k29) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y2_3


theorem plane1_x2_5_y2_5 : Both (block k18 k21 k42 k45) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y2_5


theorem plane1_x2_5_y2_7 : Both (block k18 k21 k58 k61) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y2_7


theorem plane1_x2_5_y3_4 : Both (block k26 k29 k34 k37) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y3_4


theorem plane1_x2_5_y3_6 : Both (block k26 k29 k50 k53) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y3_6


theorem plane1_x2_5_y4_5 : Both (block k34 k37 k42 k45) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y4_5


theorem plane1_x2_5_y4_7 : Both (block k34 k37 k58 k61) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y4_7


theorem plane1_x2_5_y5_6 : Both (block k42 k45 k50 k53) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y5_6


theorem plane1_x2_5_y6_7 : Both (block k50 k53 k58 k61) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_5_y6_7


theorem plane1_x2_7_y1_2 : Both (block k10 k15 k18 k23) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y1_2


theorem plane1_x2_7_y1_4 : Both (block k10 k15 k34 k39) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y1_4


theorem plane1_x2_7_y1_6 : Both (block k10 k15 k50 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y1_6


theorem plane1_x2_7_y2_3 : Both (block k18 k23 k26 k31) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y2_3


theorem plane1_x2_7_y2_5 : Both (block k18 k23 k42 k47) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y2_5


theorem plane1_x2_7_y2_7 : Both (block k18 k23 k58 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y2_7


theorem plane1_x2_7_y3_4 : Both (block k26 k31 k34 k39) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y3_4


theorem plane1_x2_7_y3_6 : Both (block k26 k31 k50 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y3_6


theorem plane1_x2_7_y4_5 : Both (block k34 k39 k42 k47) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y4_5


theorem plane1_x2_7_y4_7 : Both (block k34 k39 k58 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y4_7


theorem plane1_x2_7_y5_6 : Both (block k42 k47 k50 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y5_6


theorem plane1_x2_7_y6_7 : Both (block k50 k55 k58 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x2_7_y6_7


theorem plane1_x3_4_y1_2 : Both (block k11 k12 k19 k20) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y1_2


theorem plane1_x3_4_y1_4 : Both (block k11 k12 k35 k36) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y1_4


theorem plane1_x3_4_y1_6 : Both (block k11 k12 k51 k52) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y1_6


theorem plane1_x3_4_y2_3 : Both (block k19 k20 k27 k28) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y2_3


theorem plane1_x3_4_y2_5 : Both (block k19 k20 k43 k44) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y2_5


theorem plane1_x3_4_y2_7 : Both (block k19 k20 k59 k60) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y2_7


theorem plane1_x3_4_y3_4 : Both (block k27 k28 k35 k36) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y3_4


theorem plane1_x3_4_y3_6 : Both (block k27 k28 k51 k52) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y3_6


theorem plane1_x3_4_y4_5 : Both (block k35 k36 k43 k44) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y4_5


theorem plane1_x3_4_y4_7 : Both (block k35 k36 k59 k60) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y4_7


theorem plane1_x3_4_y5_6 : Both (block k43 k44 k51 k52) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y5_6


theorem plane1_x3_4_y6_7 : Both (block k51 k52 k59 k60) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_4_y6_7


theorem plane1_x3_6_y1_2 : Both (block k11 k14 k19 k22) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y1_2


theorem plane1_x3_6_y1_4 : Both (block k11 k14 k35 k38) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y1_4


theorem plane1_x3_6_y1_6 : Both (block k11 k14 k51 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y1_6


theorem plane1_x3_6_y2_3 : Both (block k19 k22 k27 k30) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y2_3


theorem plane1_x3_6_y2_5 : Both (block k19 k22 k43 k46) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y2_5


theorem plane1_x3_6_y2_7 : Both (block k19 k22 k59 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y2_7


theorem plane1_x3_6_y3_4 : Both (block k27 k30 k35 k38) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y3_4


theorem plane1_x3_6_y3_6 : Both (block k27 k30 k51 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y3_6


theorem plane1_x3_6_y4_5 : Both (block k35 k38 k43 k46) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y4_5


theorem plane1_x3_6_y4_7 : Both (block k35 k38 k59 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y4_7


theorem plane1_x3_6_y5_6 : Both (block k43 k46 k51 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y5_6


theorem plane1_x3_6_y6_7 : Both (block k51 k54 k59 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x3_6_y6_7


theorem plane1_x4_5_y1_2 : Both (block k12 k13 k20 k21) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y1_2


theorem plane1_x4_5_y1_4 : Both (block k12 k13 k36 k37) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y1_4


theorem plane1_x4_5_y1_6 : Both (block k12 k13 k52 k53) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y1_6


theorem plane1_x4_5_y2_3 : Both (block k20 k21 k28 k29) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y2_3


theorem plane1_x4_5_y2_5 : Both (block k20 k21 k44 k45) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y2_5


theorem plane1_x4_5_y2_7 : Both (block k20 k21 k60 k61) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y2_7


theorem plane1_x4_5_y3_4 : Both (block k28 k29 k36 k37) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y3_4


theorem plane1_x4_5_y3_6 : Both (block k28 k29 k52 k53) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y3_6


theorem plane1_x4_5_y4_5 : Both (block k36 k37 k44 k45) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y4_5


theorem plane1_x4_5_y4_7 : Both (block k36 k37 k60 k61) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y4_7


theorem plane1_x4_5_y5_6 : Both (block k44 k45 k52 k53) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y5_6


theorem plane1_x4_5_y6_7 : Both (block k52 k53 k60 k61) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_5_y6_7


theorem plane1_x4_7_y1_2 : Both (block k12 k15 k20 k23) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y1_2


theorem plane1_x4_7_y1_4 : Both (block k12 k15 k36 k39) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y1_4


theorem plane1_x4_7_y1_6 : Both (block k12 k15 k52 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y1_6


theorem plane1_x4_7_y2_3 : Both (block k20 k23 k28 k31) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y2_3


theorem plane1_x4_7_y2_5 : Both (block k20 k23 k44 k47) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y2_5


theorem plane1_x4_7_y2_7 : Both (block k20 k23 k60 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y2_7


theorem plane1_x4_7_y3_4 : Both (block k28 k31 k36 k39) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y3_4


theorem plane1_x4_7_y3_6 : Both (block k28 k31 k52 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y3_6


theorem plane1_x4_7_y4_5 : Both (block k36 k39 k44 k47) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y4_5


theorem plane1_x4_7_y4_7 : Both (block k36 k39 k60 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y4_7


theorem plane1_x4_7_y5_6 : Both (block k44 k47 k52 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y5_6


theorem plane1_x4_7_y6_7 : Both (block k52 k55 k60 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x4_7_y6_7


theorem plane1_x5_6_y1_2 : Both (block k13 k14 k21 k22) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y1_2


theorem plane1_x5_6_y1_4 : Both (block k13 k14 k37 k38) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y1_4


theorem plane1_x5_6_y1_6 : Both (block k13 k14 k53 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y1_6


theorem plane1_x5_6_y2_3 : Both (block k21 k22 k29 k30) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y2_3


theorem plane1_x5_6_y2_5 : Both (block k21 k22 k45 k46) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y2_5


theorem plane1_x5_6_y2_7 : Both (block k21 k22 k61 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y2_7


theorem plane1_x5_6_y3_4 : Both (block k29 k30 k37 k38) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y3_4


theorem plane1_x5_6_y3_6 : Both (block k29 k30 k53 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y3_6


theorem plane1_x5_6_y4_5 : Both (block k37 k38 k45 k46) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y4_5


theorem plane1_x5_6_y4_7 : Both (block k37 k38 k61 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y4_7


theorem plane1_x5_6_y5_6 : Both (block k45 k46 k53 k54) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y5_6


theorem plane1_x5_6_y6_7 : Both (block k53 k54 k61 k62) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x5_6_y6_7


theorem plane1_x6_7_y1_2 : Both (block k14 k15 k22 k23) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y1_2


theorem plane1_x6_7_y1_4 : Both (block k14 k15 k38 k39) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y1_4


theorem plane1_x6_7_y1_6 : Both (block k14 k15 k54 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y1_6


theorem plane1_x6_7_y2_3 : Both (block k22 k23 k30 k31) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y2_3


theorem plane1_x6_7_y2_5 : Both (block k22 k23 k46 k47) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y2_5


theorem plane1_x6_7_y2_7 : Both (block k22 k23 k62 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y2_7


theorem plane1_x6_7_y3_4 : Both (block k30 k31 k38 k39) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y3_4


theorem plane1_x6_7_y3_6 : Both (block k30 k31 k54 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y3_6


theorem plane1_x6_7_y4_5 : Both (block k38 k39 k46 k47) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y4_5


theorem plane1_x6_7_y4_7 : Both (block k38 k39 k62 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y4_7


theorem plane1_x6_7_y5_6 : Both (block k46 k47 k54 k55) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y5_6


theorem plane1_x6_7_y6_7 : Both (block k54 k55 k62 k63) := by
  apply certify _ true false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane1_x6_7_y6_7

end SignBridge.Spatial.Catalogue.P1
