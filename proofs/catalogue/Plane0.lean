import VoteRectangle
noncomputable section
namespace SignBridge.Spatial.Catalogue.P0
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


def k9 : ℕ := 21050822328033354065128573092601080855602674328457365676732347182803725023300954750213756879395172459858085724157118569114316325167011639187829452777824852953949669415510930492654196860517505624335350684879694339
def k10 : ℕ := 21050822328033354065128573092600237351824076229650471927481569773573040888064093303908981345758427446485925629125248212770970870893877145467309361176471589876366626469252118420234751662162607803175196019636861450
def k11 : ℕ := 21050822328033354065128573092602183387026488579244306511154500736730942741950494315931643451804358044930158812548525228848910134715553600594777702838541988765132228304454829478061117062486447835955097006182005268
def k12 : ℕ := 21050822328033354065128573092599135612197414461272271477226387229245841432250196269186090633208835384796619567429711953386291808156557136753031403866774558456794344388336681442020974081560204606118245671183057435
def k13 : ℕ := 21050822328033354065128573092602765741235148517096162219970887773643703677019731977324595655458901226279403948003799159024737521741156448702383805955688987237789873660595425639141654754992942612540788293441114653
def k14 : ℕ := 21050822328033354065128573092599266391795316978606490680284724235733666623217570770655278654197704221020729734579798702805389230573751601300680320825601591959729534463487881674717117118930996187756336353612065305
def k15 : ℕ := 21050822328033354065128573092601793040958247512307195746766051961393740018479579752713789490909943712867603462238663251081912979446851331132323023542798053033298513286427161896147297627770437754796439913802705422
def k17 : ℕ := 21050822328033354065128573092600237224958834501014915505960050748195059584118228415984346922490301643719166292189008518808017622458511626336836180363440713248360643542319941870720506871307274784896588002414860810
def k18 : ℕ := 21050822328033354065128573092603286805810320511742098271583968605112703085570445590750840722661917684194242384682855568282384345666716190569032400164141617439500832952813819869402681740678261700915899746848188965
def k19 : ℕ := 21050822328033354065128573092596281110727571493203622812185851039221867115408084243326852425801122462660030819277351932604756874200051161213001759120149603379004394709400398268576419278164420521727929610440651335
def k20 : ℕ := 21050822328033354065128573092607240132860616849824399575987825516299568787394770107845181862898718325352552624602815219266571050384677095224042061942321004440547420115531293485996283077010407806689532894411489890
def k21 : ℕ := 21050822328033354065128573092594016118500600260761252231369575674374519661878840288798985008371484677387757960903330064574157125937146548096758135278122080037059137487144476067247751620928259081729396141095484010
def k22 : ℕ := 21050822328033354065128573092606782230255562426944849967261463987356119226348494249375881502505029337413545370180128417302106818645114625727042072427025217540517177401868706237423619733067467544818832644223271515
def k23 : ℕ := 21050822328033354065128573092597517744510222813906537460036509774328013751599619812771264621542994809987271336550223115788298676338408450841906399924992287923703693220135098604087844688589580193272427469685457460
def k25 : ℕ := 21050822328033354065128573092602184052701349647343116006380997076506757933855927349942686962675909904721292265449175927357445045850740894349035363133794658583902085009845765656692602889365898850304670390503416340
def k26 : ℕ := 21050822328033354065128573092596279621241480186656905059361125718625937343539507558269120739036567809435988893948736541652673102667504297328016013876062599947217428010500024100592292780320192098936950647789136455
def k27 : ℕ := 21050822328033354065128573092609642333001028934744560315909167868945608589801729981657078935414373612277788819741069016687221287889284358007249626452194324493840121443704928755560608770089722714840244066911992455
def k28 : ℕ := 21050822328033354065128573092588826661913821023033964535632928751314368301990895280610743275602542422679085916957060489708526344019820271395781711941304000139023517447415440590412588276043403868323051669449343674
def k29 : ℕ := 21050822328033354065128573092613978188842949662777542884642200077644415086575128763862040316568400328460564320667992043481453646630883551819960572670200597759127998743012290352612383979089659112142288741026441930
def k30 : ℕ := 21050822328033354065128573092589742055875304745701690485918657611405770609842669002502725674576472824256332131956904923157510170324240783257575865986849689134160242100713068984913269550974827703637657566214384300
def k31 : ℕ := 21050822328033354065128573092607299212424339479864215605878500214109522345766042780973142821715682237997253834161667745529960955087990766892709037229820231848765071754285817073332122002599233289224343171902362211
def k33 : ℕ := 21050822328033354065128573092599134027860159182129165176316642885568722685768852203907302419414832252710655327670836737972572398846279315783447194590733408618615461518983030809954383965919687636889896663815131675
def k34 : ℕ := 21050822328033354065128573092607244536392916554735665139685964133078652554611366805874490952842967740918421574932031864694083511980789573162667703402330343468257445792887288924065718590847282316673166540310600290
def k35 : ℕ := 21050822328033354065128573092588822164753023589778519364383688009775772247547000483086843518245725392018570753931104629017039235287911450161652347279705768157490913036701135493518297317259705473899862781592892090
def k36 : ℕ := 21050822328033354065128573092617484246978904668954289492743115452112278999438694913759590335482020301370861245709706611049530480507094945087700710607383633915890371023810471672231201980313974363643990869506261760
def k37 : ℕ := 21050822328033354065128573092582868475399820886182939705770004371649889276912751819724438726465541838852024384689232016120041336636760386935063179986044033328144442025908931250522171925623911429504243513497836310
def k38 : ℕ := 21050822328033354065128573092616241793295935525039277019468184848385276891391461380258133190747821697962276616687532288270324453931682163625402190755186699462254460912128051744950734238372369411772058029546377965
def k39 : ℕ := 21050822328033354065128573092592076409240337669792375163719726641189141749016498472631123620287179809527645859248645342783742427036454013909721377237368626552979124934033578642238523983809758590526879926776769160
def k41 : ℕ := 21050822328033354065128573092602768148548660467751145229690439791259328193280760801749378297517923217248511061334475573194022194207047182609824248343952405596198743648895291260449266571993418752749915866494251549
def k42 : ℕ := 21050822328033354065128573092594008771459143841624149778192395567069322242928443018547191982845706366638365406575192059813406338267708512239315452140991171767275194264214579749624307030128460946067181283919051370
def k43 : ℕ := 21050822328033354065128573092613988002909974125039176045616082823633159832628174211455895017139910156473687575212640071443279932406984137235203776044812450008020071348344016722942892845903255321701595677113768650
def k44 : ℕ := 21050822328033354065128573092582861734705704065059598255048023452510466299450543618895589898240697428314413796503648776785982381972750909731280872245125106093706698827263163322410352916312192980110860004159914774
def k45 : ℕ := 21050822328033354065128573092620459400256211554780645755656594799498155724255893000925829590950484330351832556744256267602550069301436882166127512230798401974502085268894572825653211614895326616870987254316190510
def k46 : ℕ := 21050822328033354065128573092584234778191408859040933694907982897248329773985621485479847592439043587805462501970773469261857603520729817075567462182279388225968204555024552837401054987565138749577422875199318785
def k47 : ℕ := 21050822328033354065128573092610473306200343642586339447170812569737000533644259910165955401828152104236954300934787563436109824800637211490189545098248598676079318937779131320688908980046722551220719450122058388
def k49 : ℕ := 21050822328033354065128573092599263826932188323832834075345549472812396797904242474692842077187017757924763737147101930118150134644039354517224160073549566485025279267996665976408657465086764016117439592697786905
def k50 : ℕ := 21050822328033354065128573092606790334778157897173533289193218205048993752436192282490892864512007665319381822302628687872201075321333318774589940960929459742874382936954758599719165639216812412091791872982516315
def k51 : ℕ := 21050822328033354065128573092589730219432059439600965503803769304533367307290331675737565318943360865136803719064097679690241616943148869032121148980619210227366146889166563792697733257147081520085336917261163180
def k52 : ℕ := 21050822328033354065128573092616252359838097905894366021667423279877992636010828126670950815473367298089544423439097186570128432221560213465070271356293199489733952268541449687227351183606722051045242289301488365
def k53 : ℕ := 21050822328033354065128573092584229528524247963323920104143260077634857591712147148361167148629643357505911036008179936724972790849782579647770833230042570485969845950131853578719911342721672907688304525995268865
def k54 : ℕ := 21050822328033354065128573092615075533221225824341171724846367309648028041174476575060988245082807006106839285496439224557674756350621326730702564128893816964929950389404257686280030224841705001744265668135901915
def k55 : ℕ := 21050822328033354065128573092592724169926688992786272917927206940081543098248032434306406214355227585210265447245954782879618024096484155558327110764020954282540632952831744070478065927818131287069702888633188990
def k57 : ℕ := 21050822328033354065128573092601794750506541040941785299030429196807579815227982327796541232288390496331898756088443865557115275646433924538146515670121865861592585149524347933302535671811515481734830100508105230
def k58 : ℕ := 21050822328033354065128573092597512363743564004166746384295745747791745050685865450056532872472780449319355636846676622941148538184332742117917465518448360237185033250054057830068804814310550026375560743353471540
def k59 : ℕ := 21050822328033354065128573092607307344293541172281151834352568742974580685945567832118675633994329516092750883087564976759329078437016611834832296005218162718079171173249668039259471729617853677406877638909385315
def k60 : ℕ := 21050822328033354065128573092592068470179101978454815775203998397734934253379832753601163064306205011454987811510639891944029109932482916920769594328354257138063636816295069879872186431278306027627950055810400904
def k61 : ℕ := 21050822328033354065128573092610478365085036853772500429043528118649947385952839787754517911696582593932276253806635967081398917514256172306217835106154624445282838592281560557103502155833574048576495520236468884
def k62 : ℕ := 21050822328033354065128573092592722463112572437979536467388972672044027976139368563133507151558088839596281998668056764840405698731683304983605840713959451791991758936156120089601292424154423102346399398757036670
def k63 : ℕ := 21050822328033354065128573092605550185811202363334041125072583778955558053870147596323634723539344050142054674192441174161357308338987563976037593815400095720117336317560760816142429957970413634059480518424779336

theorem plane0_x1_2_y1_2 : Both (block k9 k10 k17 k18) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y1_2


theorem plane0_x1_2_y1_4 : Both (block k9 k10 k33 k34) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y1_4


theorem plane0_x1_2_y1_6 : Both (block k9 k10 k49 k50) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y1_6


theorem plane0_x1_2_y2_3 : Both (block k17 k18 k25 k26) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y2_3


theorem plane0_x1_2_y2_5 : Both (block k17 k18 k41 k42) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y2_5


theorem plane0_x1_2_y2_7 : Both (block k17 k18 k57 k58) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y2_7


theorem plane0_x1_2_y3_4 : Both (block k25 k26 k33 k34) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y3_4


theorem plane0_x1_2_y3_6 : Both (block k25 k26 k49 k50) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y3_6


theorem plane0_x1_2_y4_5 : Both (block k33 k34 k41 k42) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y4_5


theorem plane0_x1_2_y4_7 : Both (block k33 k34 k57 k58) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y4_7


theorem plane0_x1_2_y5_6 : Both (block k41 k42 k49 k50) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y5_6


theorem plane0_x1_2_y6_7 : Both (block k49 k50 k57 k58) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_2_y6_7


theorem plane0_x1_4_y1_2 : Both (block k9 k12 k17 k20) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y1_2


theorem plane0_x1_4_y1_4 : Both (block k9 k12 k33 k36) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y1_4


theorem plane0_x1_4_y1_6 : Both (block k9 k12 k49 k52) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y1_6


theorem plane0_x1_4_y2_3 : Both (block k17 k20 k25 k28) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y2_3


theorem plane0_x1_4_y2_5 : Both (block k17 k20 k41 k44) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y2_5


theorem plane0_x1_4_y2_7 : Both (block k17 k20 k57 k60) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y2_7


theorem plane0_x1_4_y3_4 : Both (block k25 k28 k33 k36) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y3_4


theorem plane0_x1_4_y3_6 : Both (block k25 k28 k49 k52) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y3_6


theorem plane0_x1_4_y4_5 : Both (block k33 k36 k41 k44) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y4_5


theorem plane0_x1_4_y4_7 : Both (block k33 k36 k57 k60) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y4_7


theorem plane0_x1_4_y5_6 : Both (block k41 k44 k49 k52) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y5_6


theorem plane0_x1_4_y6_7 : Both (block k49 k52 k57 k60) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_4_y6_7


theorem plane0_x1_6_y1_2 : Both (block k9 k14 k17 k22) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y1_2


theorem plane0_x1_6_y1_4 : Both (block k9 k14 k33 k38) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y1_4


theorem plane0_x1_6_y1_6 : Both (block k9 k14 k49 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y1_6


theorem plane0_x1_6_y2_3 : Both (block k17 k22 k25 k30) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y2_3


theorem plane0_x1_6_y2_5 : Both (block k17 k22 k41 k46) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y2_5


theorem plane0_x1_6_y2_7 : Both (block k17 k22 k57 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y2_7


theorem plane0_x1_6_y3_4 : Both (block k25 k30 k33 k38) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y3_4


theorem plane0_x1_6_y3_6 : Both (block k25 k30 k49 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y3_6


theorem plane0_x1_6_y4_5 : Both (block k33 k38 k41 k46) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y4_5


theorem plane0_x1_6_y4_7 : Both (block k33 k38 k57 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y4_7


theorem plane0_x1_6_y5_6 : Both (block k41 k46 k49 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y5_6


theorem plane0_x1_6_y6_7 : Both (block k49 k54 k57 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x1_6_y6_7


theorem plane0_x2_3_y1_2 : Both (block k10 k11 k18 k19) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y1_2


theorem plane0_x2_3_y1_4 : Both (block k10 k11 k34 k35) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y1_4


theorem plane0_x2_3_y1_6 : Both (block k10 k11 k50 k51) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y1_6


theorem plane0_x2_3_y2_3 : Both (block k18 k19 k26 k27) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y2_3


theorem plane0_x2_3_y2_5 : Both (block k18 k19 k42 k43) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y2_5


theorem plane0_x2_3_y2_7 : Both (block k18 k19 k58 k59) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y2_7


theorem plane0_x2_3_y3_4 : Both (block k26 k27 k34 k35) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y3_4


theorem plane0_x2_3_y3_6 : Both (block k26 k27 k50 k51) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y3_6


theorem plane0_x2_3_y4_5 : Both (block k34 k35 k42 k43) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y4_5


theorem plane0_x2_3_y4_7 : Both (block k34 k35 k58 k59) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y4_7


theorem plane0_x2_3_y5_6 : Both (block k42 k43 k50 k51) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y5_6


theorem plane0_x2_3_y6_7 : Both (block k50 k51 k58 k59) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_3_y6_7


theorem plane0_x2_5_y1_2 : Both (block k10 k13 k18 k21) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y1_2


theorem plane0_x2_5_y1_4 : Both (block k10 k13 k34 k37) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y1_4


theorem plane0_x2_5_y1_6 : Both (block k10 k13 k50 k53) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y1_6


theorem plane0_x2_5_y2_3 : Both (block k18 k21 k26 k29) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y2_3


theorem plane0_x2_5_y2_5 : Both (block k18 k21 k42 k45) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y2_5


theorem plane0_x2_5_y2_7 : Both (block k18 k21 k58 k61) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y2_7


theorem plane0_x2_5_y3_4 : Both (block k26 k29 k34 k37) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y3_4


theorem plane0_x2_5_y3_6 : Both (block k26 k29 k50 k53) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y3_6


theorem plane0_x2_5_y4_5 : Both (block k34 k37 k42 k45) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y4_5


theorem plane0_x2_5_y4_7 : Both (block k34 k37 k58 k61) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y4_7


theorem plane0_x2_5_y5_6 : Both (block k42 k45 k50 k53) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y5_6


theorem plane0_x2_5_y6_7 : Both (block k50 k53 k58 k61) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_5_y6_7


theorem plane0_x2_7_y1_2 : Both (block k10 k15 k18 k23) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y1_2


theorem plane0_x2_7_y1_4 : Both (block k10 k15 k34 k39) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y1_4


theorem plane0_x2_7_y1_6 : Both (block k10 k15 k50 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y1_6


theorem plane0_x2_7_y2_3 : Both (block k18 k23 k26 k31) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y2_3


theorem plane0_x2_7_y2_5 : Both (block k18 k23 k42 k47) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y2_5


theorem plane0_x2_7_y2_7 : Both (block k18 k23 k58 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y2_7


theorem plane0_x2_7_y3_4 : Both (block k26 k31 k34 k39) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y3_4


theorem plane0_x2_7_y3_6 : Both (block k26 k31 k50 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y3_6


theorem plane0_x2_7_y4_5 : Both (block k34 k39 k42 k47) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y4_5


theorem plane0_x2_7_y4_7 : Both (block k34 k39 k58 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y4_7


theorem plane0_x2_7_y5_6 : Both (block k42 k47 k50 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y5_6


theorem plane0_x2_7_y6_7 : Both (block k50 k55 k58 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x2_7_y6_7


theorem plane0_x3_4_y1_2 : Both (block k11 k12 k19 k20) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y1_2


theorem plane0_x3_4_y1_4 : Both (block k11 k12 k35 k36) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y1_4


theorem plane0_x3_4_y1_6 : Both (block k11 k12 k51 k52) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y1_6


theorem plane0_x3_4_y2_3 : Both (block k19 k20 k27 k28) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y2_3


theorem plane0_x3_4_y2_5 : Both (block k19 k20 k43 k44) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y2_5


theorem plane0_x3_4_y2_7 : Both (block k19 k20 k59 k60) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y2_7


theorem plane0_x3_4_y3_4 : Both (block k27 k28 k35 k36) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y3_4


theorem plane0_x3_4_y3_6 : Both (block k27 k28 k51 k52) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y3_6


theorem plane0_x3_4_y4_5 : Both (block k35 k36 k43 k44) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y4_5


theorem plane0_x3_4_y4_7 : Both (block k35 k36 k59 k60) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y4_7


theorem plane0_x3_4_y5_6 : Both (block k43 k44 k51 k52) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y5_6


theorem plane0_x3_4_y6_7 : Both (block k51 k52 k59 k60) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_4_y6_7


theorem plane0_x3_6_y1_2 : Both (block k11 k14 k19 k22) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y1_2


theorem plane0_x3_6_y1_4 : Both (block k11 k14 k35 k38) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y1_4


theorem plane0_x3_6_y1_6 : Both (block k11 k14 k51 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y1_6


theorem plane0_x3_6_y2_3 : Both (block k19 k22 k27 k30) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y2_3


theorem plane0_x3_6_y2_5 : Both (block k19 k22 k43 k46) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y2_5


theorem plane0_x3_6_y2_7 : Both (block k19 k22 k59 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y2_7


theorem plane0_x3_6_y3_4 : Both (block k27 k30 k35 k38) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y3_4


theorem plane0_x3_6_y3_6 : Both (block k27 k30 k51 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y3_6


theorem plane0_x3_6_y4_5 : Both (block k35 k38 k43 k46) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y4_5


theorem plane0_x3_6_y4_7 : Both (block k35 k38 k59 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y4_7


theorem plane0_x3_6_y5_6 : Both (block k43 k46 k51 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y5_6


theorem plane0_x3_6_y6_7 : Both (block k51 k54 k59 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x3_6_y6_7


theorem plane0_x4_5_y1_2 : Both (block k12 k13 k20 k21) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y1_2


theorem plane0_x4_5_y1_4 : Both (block k12 k13 k36 k37) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y1_4


theorem plane0_x4_5_y1_6 : Both (block k12 k13 k52 k53) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y1_6


theorem plane0_x4_5_y2_3 : Both (block k20 k21 k28 k29) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y2_3


theorem plane0_x4_5_y2_5 : Both (block k20 k21 k44 k45) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y2_5


theorem plane0_x4_5_y2_7 : Both (block k20 k21 k60 k61) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y2_7


theorem plane0_x4_5_y3_4 : Both (block k28 k29 k36 k37) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y3_4


theorem plane0_x4_5_y3_6 : Both (block k28 k29 k52 k53) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y3_6


theorem plane0_x4_5_y4_5 : Both (block k36 k37 k44 k45) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y4_5


theorem plane0_x4_5_y4_7 : Both (block k36 k37 k60 k61) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y4_7


theorem plane0_x4_5_y5_6 : Both (block k44 k45 k52 k53) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y5_6


theorem plane0_x4_5_y6_7 : Both (block k52 k53 k60 k61) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_5_y6_7


theorem plane0_x4_7_y1_2 : Both (block k12 k15 k20 k23) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y1_2


theorem plane0_x4_7_y1_4 : Both (block k12 k15 k36 k39) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y1_4


theorem plane0_x4_7_y1_6 : Both (block k12 k15 k52 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y1_6


theorem plane0_x4_7_y2_3 : Both (block k20 k23 k28 k31) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y2_3


theorem plane0_x4_7_y2_5 : Both (block k20 k23 k44 k47) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y2_5


theorem plane0_x4_7_y2_7 : Both (block k20 k23 k60 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y2_7


theorem plane0_x4_7_y3_4 : Both (block k28 k31 k36 k39) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y3_4


theorem plane0_x4_7_y3_6 : Both (block k28 k31 k52 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y3_6


theorem plane0_x4_7_y4_5 : Both (block k36 k39 k44 k47) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y4_5


theorem plane0_x4_7_y4_7 : Both (block k36 k39 k60 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y4_7


theorem plane0_x4_7_y5_6 : Both (block k44 k47 k52 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y5_6


theorem plane0_x4_7_y6_7 : Both (block k52 k55 k60 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x4_7_y6_7


theorem plane0_x5_6_y1_2 : Both (block k13 k14 k21 k22) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y1_2


theorem plane0_x5_6_y1_4 : Both (block k13 k14 k37 k38) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y1_4


theorem plane0_x5_6_y1_6 : Both (block k13 k14 k53 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y1_6


theorem plane0_x5_6_y2_3 : Both (block k21 k22 k29 k30) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y2_3


theorem plane0_x5_6_y2_5 : Both (block k21 k22 k45 k46) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y2_5


theorem plane0_x5_6_y2_7 : Both (block k21 k22 k61 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y2_7


theorem plane0_x5_6_y3_4 : Both (block k29 k30 k37 k38) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y3_4


theorem plane0_x5_6_y3_6 : Both (block k29 k30 k53 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y3_6


theorem plane0_x5_6_y4_5 : Both (block k37 k38 k45 k46) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y4_5


theorem plane0_x5_6_y4_7 : Both (block k37 k38 k61 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y4_7


theorem plane0_x5_6_y5_6 : Both (block k45 k46 k53 k54) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y5_6


theorem plane0_x5_6_y6_7 : Both (block k53 k54 k61 k62) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x5_6_y6_7


theorem plane0_x6_7_y1_2 : Both (block k14 k15 k22 k23) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y1_2


theorem plane0_x6_7_y1_4 : Both (block k14 k15 k38 k39) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y1_4


theorem plane0_x6_7_y1_6 : Both (block k14 k15 k54 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y1_6


theorem plane0_x6_7_y2_3 : Both (block k22 k23 k30 k31) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y2_3


theorem plane0_x6_7_y2_5 : Both (block k22 k23 k46 k47) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y2_5


theorem plane0_x6_7_y2_7 : Both (block k22 k23 k62 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y2_7


theorem plane0_x6_7_y3_4 : Both (block k30 k31 k38 k39) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y3_4


theorem plane0_x6_7_y3_6 : Both (block k30 k31 k54 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y3_6


theorem plane0_x6_7_y4_5 : Both (block k38 k39 k46 k47) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y4_5


theorem plane0_x6_7_y4_7 : Both (block k38 k39 k62 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y4_7


theorem plane0_x6_7_y5_6 : Both (block k46 k47 k54 k55) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y5_6


theorem plane0_x6_7_y6_7 : Both (block k54 k55 k62 k63) := by
  apply certify _ true true
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane0_x6_7_y6_7

end SignBridge.Spatial.Catalogue.P0
