import VoteRectangle
noncomputable section
namespace SignBridge.Spatial.Catalogue.P3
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


def k9 : ℕ := 41318954760671167081157070912571320581250378867190724049036994769457163765737821657208055539233376811427264975529892310732432515509668419428745472825857472032787358817383549937762221492094117372147909510553211885
def k10 : ℕ := 1978978929712815127596453554968097554304858010093467530393106356201469424038371857122385092085117921273160012131960059413801872485793119731487230320558895692017452039983833113275439214134094617386485398816293840
def k11 : ℕ := 38226482348942250607427672794279010763560275166441892301108007227980171780828387910098996830474320872132792372708718526209175652489727321657051077009253720378122742909539728509670263816015202767482747976762061730
def k12 : ℕ := 6469291008335125912013647092085438721960576298733687018509935140750171971356724364449168692767510208271051081134403246336730380655862643388308477823296841176011972053528041418492854829116322191344135768608402275
def k13 : ℕ := 32506383310881523192667670529903071816560267256995022057770476394915135687382793190613462728005833307431557743814539409808173439209953123058138411476923837836348209022743385710687806433037035126311481965849647895
def k14 : ℕ := 13169924473748840060403775444600508321126838733861329344248158024514139406368378099086267961226148822311681929207429019386658085852936755362488412172660585633032856607707878069168746866410811888227182608155509440
def k15 : ℕ := 25072519605300095750719561836965352291780702414465170357941916546930927488676029359673145553669105708465213824387703715246261498049935909425492067782554086140390683304064928013934017853110866066045579791503411810
def k17 : ℕ := 1974941238034062035051975225037667245149551334008147498976522753115437067627512721716814758459160703465997183782119394730621715045694379313184908959234809815639967734602653413037136375282744461864953869317721040
def k18 : ℕ := 39012885193439253681730139726613977916138305644717491181392880845071740133792094129448687270540598857094445825165953004532153599446232491293188503743055360190532642872488740914491559187217247209781599137120496565
def k19 : ℕ := 4902411921227641847354435375387176220625246980349876831070069567130818599253750380235941953539185142165359982678702410437507841124837261495995914595277822162285677509159706040143568762629281847145276679127901065
def k20 : ℕ := 34769784189383236327495855564089264482534407361632632861945066800155952256302955859768926051245323568317335166231116033774688721439425473355571269868722748953695796573047036479205233343588586716071327129665901390
def k21 : ℕ := 10252196482829701469377853888284343325240940098681620364429507142874849042604499833973121410185263040537988557535516158233394542378539580492507068704538962378640250169951386540809922518013456762849238088140555015
def k22 : ℕ := 28480218766094598550840964051854312233732135590181611862989136356169995576392849613225199114283371186657876762318309006989058618875171398410689180997067703311000973612418656516198691054646545113474647380587600565
def k23 : ℕ := 17275373112740540489315775249189440375225462065191218927015264124256463291727679289099864517119550345211789991966608585313719465470782227607351479304351107729645230281559318048990706596201847582833248629460290140
def k25 : ℕ := 38235559256413154027154774495523740958543670560623529724927656150136507440510517304125095170323661553373724314048557686092030364205506119857038056435862973736761820301774699966322095384967447608205584624950907810
def k26 : ℕ := 4897292187083035107081972932537649911939016317152447566439391434434737134267718313787723302547585288495892934013594426478187674942912323210323181961028520128434381828533074846350221773160349710672954688129014665
def k27 : ℕ := 35596716120591999804039409871763680944673346160742179331929824679958043972982447674178933308357917532221235028364310327714224012769100256811665882327610506711820831311408547651285854313762036628917420475330423650
def k28 : ℕ := 8687326758373729631079016160810970212264341189382064466487507495449073114241893114212089809762087730706006386680281457810754739673472902169320822431829669878631935007901584831519426494148913223864141643895970605
def k29 : ℕ := 30781906007866467063686045645112832704758345330483285731342985901853852533120436489152536120179918735073092373849384316243334135706325326835603955365381913606780065507662474746247783841461369582973081394048332525
def k30 : ℕ := 14360250035797145852349190101484751574025191216129371517684215569274873711871038444310908569178240166316863217491198071003637177024468274191644098196809098067833092798566123688602994378532729515668353023033457315
def k31 : ℕ := 24456939567332660775369771077450648135511973274855004975899844983259449661783472831531960314745673643478144576652880868181698817158371494466241306789265016152203168372960361871199763778255291868748369386894039635
def k33 : ℕ := 6456122380254017253251264653666064878334895165770638404957458895889854555205365822871798673043645085045106975536808076763262026118280675913109441107964846994371548409180849078612869505370569949105943149779970915
def k34 : ℕ := 34779277232467545389660997812978869435366077234672486394844587481937228286776441690527599415857012264261168023423456701933341576003416154536072255588263904766129147100742914163934975944162804405748737663982394190
def k35 : ℕ := 8682712149865656959419376194055499185642938393394572638856258626922116440385268525268992187268383049893246050227890267931744341032606899914580943741623981116812645980295840428884446285779035156298438912177457965
def k36 : ℕ := 31565954772660808733290322483709479720712476455682901611417277980343379054804715622031602669885236734278312545840734925569516580328739053910513492505782461557731112316893330428888780413269997338171942804163920640
def k37 : ℕ := 12797887841296803729169215603548415269761581772874300494729838544349721387755840967223639471500757762097551228056734950591061810312783294318390188479868317544553163249655130669480924652507826275393725363090942665
def k38 : ℕ := 26756302444512271857337240015669672943689755318940240056423705858209490196954744370615752139799348518986331357891117722351051755368678164095288636725898598757651894276827924329582655509578076677529041901841650315
def k39 : ℕ := 18137120978747132976252383921667633743442827617128296429379445900290905285575596272651073744939021030780525612298817076453063372440758792364724427667520480081276189253200744771349340727771281590110966475500665415
def k41 : ℕ := 32521031950021282805040722895284291929306175719178439247414276492625127902819036500058385279721951808426791568042153849753836993396564763393189446304481508983396642341450366789914464436272747762643306109776390935
def k42 : ℕ := 10240700736997656550101551351290317741295268515790443814284632911081402757486033805477559643948354766291211932063946328561145060702885319371004628166025240365637957041926971245131742952712601203616447426024663815
def k43 : ℕ := 30789186353479389169861114218860178360194265658796017165682349888994842479071642395459365423267382678293691106326810831620898167807466341155136374802865305284088899221841254411127316423957019131518293713177430765
def k44 : ℕ := 12794800369556329110829699567677102626873368512400132867380412754029729983628308973575916313172249468310465205559917055897352793755254940646221235862276507429081839240632963581230917402588976253708521237448866505
def k45 : ℕ := 27538204756052275436380975844090282540022912410983619607569362214401861373743752518125879714234108666526727796951844113817840492291210565090996062777922133831048238093364484607058978697804445732058389522642586270
def k46 : ℕ := 16576762585328802331187981278652362058023048336498655333839559824784255382940284745249003019536405556799908952829322265610966104061238020522717415310750481118907396978570889853687187362579837630000902432717523565
def k47 : ℕ := 23307868893452115692867183940699976589655072176964768806716957316113160449852122631150788950719866739051470460603588612849307770500185957033261768187219040429474971466369958959853287607165560309237880096929026615
def k49 : ℕ := 13157346677927932721008665384458935613822229899104140090042876702834954318483197815123669271376164691949704267515338587559934116336106829240286861513605351659896479133524733071394387128603540258110271375474498240
def k50 : ℕ := 28490487452570799521021392090595237592220440014957256328974164992215743450884267482476859097785537519441378452520813758881671265102838855294709785074260179495572185002466525589713037410829265456122665561486416565
def k51 : ℕ := 14353132398987283988656195090255181884538826145996790808509766142055347857683864093349784975411464617455400609684188152277538357783860109377154845269147604513211752711806634172455299434095533742152848505085809315
def k52 : ℕ := 26760210647577167341982022931424052408799471128063098696055421961921799768251930729831046352682288781731662541017272528098256113289079333420108825689480772234274966486039598937104901259318571338266139726562699915
def k53 : ℕ := 16575340114876280607329082640618020299796886456068967385471697793964158034780634366647500114293313934796517444387454369411713492841006609487536531217799748224230300319950237125724804935778163543641091497928557165
def k54 : ℕ := 24129303066370310805729168053562157325494335421184416546313780950298804336551930273842600453041310459258041460828444865326465720537292435145432980532445809919305003596096846671080437104081932202184149972644682315
def k55 : ℕ := 19491405061181723026051075447813368973604161710837139330372257966821081545182491286923941495365300915074069087095028362315952505407406755166915512356361874284139007867747731701418710326665165556696466538571274790
def k57 : ℕ := 25079779880185702062037301422973069181287186323969041569314092429539007283547919678097227140605756230557816629275142539197386262398593932663067311655086019033940567979104136628695302504311070874456456056171305570
def k58 : ℕ := 17269337520161404022688231067393165109009738324608920326344731851094930605959453578251282813977361181303922479889839146837672264800424341407470949488407409350449050657815736922125419858792723760336757216076968540
def k59 : ℕ := 24461309490554735000172858797487455235225264555254906884434040332138081768148982425423542364593394718695011040042936295361016320777296877475030148946595219525002497021899558730535469663378212458336343917285304915
def k60 : ℕ := 18134516064093708434505587927164164150733972861130875516627561384432789382338499431796432867751956964917196756669657801406496463501532674860030580758579057746425145402346949309455026365968816057050699685811833415
def k61 : ℕ := 23309070708832405817738050078763119584973973713121106714001036720093531192061931682418227772345012314990235581875227847267288700426575144120438317916676267765090243263830721240568985940070269951938965039907402295
def k62 : ℕ := 19491064637044256306696770851610245838556085856221581997897944584361952146093186405462627558829472215885191869574290840245535045004781535863933361115906880217437610775789681980161146771105284590060091186275492390
def k63 : ℕ := 21830520943233235829164466416295625151796503265442692634613842787379134999909540574978107259863094153244409062541512859430390399638010852513919045652166294205301207333931242278927180379646084903646814658855062035

theorem plane3_x1_2_y1_2 : Both (block k9 k10 k17 k18) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y1_2


theorem plane3_x1_2_y1_4 : Both (block k9 k10 k33 k34) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y1_4


theorem plane3_x1_2_y1_6 : Both (block k9 k10 k49 k50) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y1_6


theorem plane3_x1_2_y2_3 : Both (block k17 k18 k25 k26) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y2_3


theorem plane3_x1_2_y2_5 : Both (block k17 k18 k41 k42) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y2_5


theorem plane3_x1_2_y2_7 : Both (block k17 k18 k57 k58) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y2_7


theorem plane3_x1_2_y3_4 : Both (block k25 k26 k33 k34) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y3_4


theorem plane3_x1_2_y3_6 : Both (block k25 k26 k49 k50) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y3_6


theorem plane3_x1_2_y4_5 : Both (block k33 k34 k41 k42) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y4_5


theorem plane3_x1_2_y4_7 : Both (block k33 k34 k57 k58) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y4_7


theorem plane3_x1_2_y5_6 : Both (block k41 k42 k49 k50) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y5_6


theorem plane3_x1_2_y6_7 : Both (block k49 k50 k57 k58) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_2_y6_7


theorem plane3_x1_4_y1_2 : Both (block k9 k12 k17 k20) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y1_2


theorem plane3_x1_4_y1_4 : Both (block k9 k12 k33 k36) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y1_4


theorem plane3_x1_4_y1_6 : Both (block k9 k12 k49 k52) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y1_6


theorem plane3_x1_4_y2_3 : Both (block k17 k20 k25 k28) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y2_3


theorem plane3_x1_4_y2_5 : Both (block k17 k20 k41 k44) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y2_5


theorem plane3_x1_4_y2_7 : Both (block k17 k20 k57 k60) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y2_7


theorem plane3_x1_4_y3_4 : Both (block k25 k28 k33 k36) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y3_4


theorem plane3_x1_4_y3_6 : Both (block k25 k28 k49 k52) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y3_6


theorem plane3_x1_4_y4_5 : Both (block k33 k36 k41 k44) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y4_5


theorem plane3_x1_4_y4_7 : Both (block k33 k36 k57 k60) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y4_7


theorem plane3_x1_4_y5_6 : Both (block k41 k44 k49 k52) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y5_6


theorem plane3_x1_4_y6_7 : Both (block k49 k52 k57 k60) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_4_y6_7


theorem plane3_x1_6_y1_2 : Both (block k9 k14 k17 k22) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y1_2


theorem plane3_x1_6_y1_4 : Both (block k9 k14 k33 k38) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y1_4


theorem plane3_x1_6_y1_6 : Both (block k9 k14 k49 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y1_6


theorem plane3_x1_6_y2_3 : Both (block k17 k22 k25 k30) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y2_3


theorem plane3_x1_6_y2_5 : Both (block k17 k22 k41 k46) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y2_5


theorem plane3_x1_6_y2_7 : Both (block k17 k22 k57 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y2_7


theorem plane3_x1_6_y3_4 : Both (block k25 k30 k33 k38) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y3_4


theorem plane3_x1_6_y3_6 : Both (block k25 k30 k49 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y3_6


theorem plane3_x1_6_y4_5 : Both (block k33 k38 k41 k46) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y4_5


theorem plane3_x1_6_y4_7 : Both (block k33 k38 k57 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y4_7


theorem plane3_x1_6_y5_6 : Both (block k41 k46 k49 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y5_6


theorem plane3_x1_6_y6_7 : Both (block k49 k54 k57 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x1_6_y6_7


theorem plane3_x2_3_y1_2 : Both (block k10 k11 k18 k19) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y1_2


theorem plane3_x2_3_y1_4 : Both (block k10 k11 k34 k35) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y1_4


theorem plane3_x2_3_y1_6 : Both (block k10 k11 k50 k51) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y1_6


theorem plane3_x2_3_y2_3 : Both (block k18 k19 k26 k27) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y2_3


theorem plane3_x2_3_y2_5 : Both (block k18 k19 k42 k43) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y2_5


theorem plane3_x2_3_y2_7 : Both (block k18 k19 k58 k59) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y2_7


theorem plane3_x2_3_y3_4 : Both (block k26 k27 k34 k35) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y3_4


theorem plane3_x2_3_y3_6 : Both (block k26 k27 k50 k51) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y3_6


theorem plane3_x2_3_y4_5 : Both (block k34 k35 k42 k43) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y4_5


theorem plane3_x2_3_y4_7 : Both (block k34 k35 k58 k59) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y4_7


theorem plane3_x2_3_y5_6 : Both (block k42 k43 k50 k51) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y5_6


theorem plane3_x2_3_y6_7 : Both (block k50 k51 k58 k59) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_3_y6_7


theorem plane3_x2_5_y1_2 : Both (block k10 k13 k18 k21) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y1_2


theorem plane3_x2_5_y1_4 : Both (block k10 k13 k34 k37) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y1_4


theorem plane3_x2_5_y1_6 : Both (block k10 k13 k50 k53) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y1_6


theorem plane3_x2_5_y2_3 : Both (block k18 k21 k26 k29) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y2_3


theorem plane3_x2_5_y2_5 : Both (block k18 k21 k42 k45) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y2_5


theorem plane3_x2_5_y2_7 : Both (block k18 k21 k58 k61) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y2_7


theorem plane3_x2_5_y3_4 : Both (block k26 k29 k34 k37) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y3_4


theorem plane3_x2_5_y3_6 : Both (block k26 k29 k50 k53) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y3_6


theorem plane3_x2_5_y4_5 : Both (block k34 k37 k42 k45) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y4_5


theorem plane3_x2_5_y4_7 : Both (block k34 k37 k58 k61) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y4_7


theorem plane3_x2_5_y5_6 : Both (block k42 k45 k50 k53) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y5_6


theorem plane3_x2_5_y6_7 : Both (block k50 k53 k58 k61) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_5_y6_7


theorem plane3_x2_7_y1_2 : Both (block k10 k15 k18 k23) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y1_2


theorem plane3_x2_7_y1_4 : Both (block k10 k15 k34 k39) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y1_4


theorem plane3_x2_7_y1_6 : Both (block k10 k15 k50 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y1_6


theorem plane3_x2_7_y2_3 : Both (block k18 k23 k26 k31) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y2_3


theorem plane3_x2_7_y2_5 : Both (block k18 k23 k42 k47) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y2_5


theorem plane3_x2_7_y2_7 : Both (block k18 k23 k58 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y2_7


theorem plane3_x2_7_y3_4 : Both (block k26 k31 k34 k39) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y3_4


theorem plane3_x2_7_y3_6 : Both (block k26 k31 k50 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y3_6


theorem plane3_x2_7_y4_5 : Both (block k34 k39 k42 k47) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y4_5


theorem plane3_x2_7_y4_7 : Both (block k34 k39 k58 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y4_7


theorem plane3_x2_7_y5_6 : Both (block k42 k47 k50 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y5_6


theorem plane3_x2_7_y6_7 : Both (block k50 k55 k58 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x2_7_y6_7


theorem plane3_x3_4_y1_2 : Both (block k11 k12 k19 k20) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y1_2


theorem plane3_x3_4_y1_4 : Both (block k11 k12 k35 k36) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y1_4


theorem plane3_x3_4_y1_6 : Both (block k11 k12 k51 k52) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y1_6


theorem plane3_x3_4_y2_3 : Both (block k19 k20 k27 k28) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y2_3


theorem plane3_x3_4_y2_5 : Both (block k19 k20 k43 k44) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y2_5


theorem plane3_x3_4_y2_7 : Both (block k19 k20 k59 k60) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y2_7


theorem plane3_x3_4_y3_4 : Both (block k27 k28 k35 k36) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y3_4


theorem plane3_x3_4_y3_6 : Both (block k27 k28 k51 k52) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y3_6


theorem plane3_x3_4_y4_5 : Both (block k35 k36 k43 k44) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y4_5


theorem plane3_x3_4_y4_7 : Both (block k35 k36 k59 k60) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y4_7


theorem plane3_x3_4_y5_6 : Both (block k43 k44 k51 k52) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y5_6


theorem plane3_x3_4_y6_7 : Both (block k51 k52 k59 k60) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_4_y6_7


theorem plane3_x3_6_y1_2 : Both (block k11 k14 k19 k22) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y1_2


theorem plane3_x3_6_y1_4 : Both (block k11 k14 k35 k38) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y1_4


theorem plane3_x3_6_y1_6 : Both (block k11 k14 k51 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y1_6


theorem plane3_x3_6_y2_3 : Both (block k19 k22 k27 k30) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y2_3


theorem plane3_x3_6_y2_5 : Both (block k19 k22 k43 k46) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y2_5


theorem plane3_x3_6_y2_7 : Both (block k19 k22 k59 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y2_7


theorem plane3_x3_6_y3_4 : Both (block k27 k30 k35 k38) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y3_4


theorem plane3_x3_6_y3_6 : Both (block k27 k30 k51 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y3_6


theorem plane3_x3_6_y4_5 : Both (block k35 k38 k43 k46) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y4_5


theorem plane3_x3_6_y4_7 : Both (block k35 k38 k59 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y4_7


theorem plane3_x3_6_y5_6 : Both (block k43 k46 k51 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y5_6


theorem plane3_x3_6_y6_7 : Both (block k51 k54 k59 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x3_6_y6_7


theorem plane3_x4_5_y1_2 : Both (block k12 k13 k20 k21) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y1_2


theorem plane3_x4_5_y1_4 : Both (block k12 k13 k36 k37) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y1_4


theorem plane3_x4_5_y1_6 : Both (block k12 k13 k52 k53) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y1_6


theorem plane3_x4_5_y2_3 : Both (block k20 k21 k28 k29) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y2_3


theorem plane3_x4_5_y2_5 : Both (block k20 k21 k44 k45) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y2_5


theorem plane3_x4_5_y2_7 : Both (block k20 k21 k60 k61) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y2_7


theorem plane3_x4_5_y3_4 : Both (block k28 k29 k36 k37) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y3_4


theorem plane3_x4_5_y3_6 : Both (block k28 k29 k52 k53) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y3_6


theorem plane3_x4_5_y4_5 : Both (block k36 k37 k44 k45) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y4_5


theorem plane3_x4_5_y4_7 : Both (block k36 k37 k60 k61) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y4_7


theorem plane3_x4_5_y5_6 : Both (block k44 k45 k52 k53) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y5_6


theorem plane3_x4_5_y6_7 : Both (block k52 k53 k60 k61) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_5_y6_7


theorem plane3_x4_7_y1_2 : Both (block k12 k15 k20 k23) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y1_2


theorem plane3_x4_7_y1_4 : Both (block k12 k15 k36 k39) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y1_4


theorem plane3_x4_7_y1_6 : Both (block k12 k15 k52 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y1_6


theorem plane3_x4_7_y2_3 : Both (block k20 k23 k28 k31) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y2_3


theorem plane3_x4_7_y2_5 : Both (block k20 k23 k44 k47) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y2_5


theorem plane3_x4_7_y2_7 : Both (block k20 k23 k60 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y2_7


theorem plane3_x4_7_y3_4 : Both (block k28 k31 k36 k39) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y3_4


theorem plane3_x4_7_y3_6 : Both (block k28 k31 k52 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y3_6


theorem plane3_x4_7_y4_5 : Both (block k36 k39 k44 k47) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y4_5


theorem plane3_x4_7_y4_7 : Both (block k36 k39 k60 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y4_7


theorem plane3_x4_7_y5_6 : Both (block k44 k47 k52 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y5_6


theorem plane3_x4_7_y6_7 : Both (block k52 k55 k60 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x4_7_y6_7


theorem plane3_x5_6_y1_2 : Both (block k13 k14 k21 k22) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y1_2


theorem plane3_x5_6_y1_4 : Both (block k13 k14 k37 k38) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y1_4


theorem plane3_x5_6_y1_6 : Both (block k13 k14 k53 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y1_6


theorem plane3_x5_6_y2_3 : Both (block k21 k22 k29 k30) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y2_3


theorem plane3_x5_6_y2_5 : Both (block k21 k22 k45 k46) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y2_5


theorem plane3_x5_6_y2_7 : Both (block k21 k22 k61 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y2_7


theorem plane3_x5_6_y3_4 : Both (block k29 k30 k37 k38) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y3_4


theorem plane3_x5_6_y3_6 : Both (block k29 k30 k53 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y3_6


theorem plane3_x5_6_y4_5 : Both (block k37 k38 k45 k46) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y4_5


theorem plane3_x5_6_y4_7 : Both (block k37 k38 k61 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y4_7


theorem plane3_x5_6_y5_6 : Both (block k45 k46 k53 k54) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y5_6


theorem plane3_x5_6_y6_7 : Both (block k53 k54 k61 k62) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x5_6_y6_7


theorem plane3_x6_7_y1_2 : Both (block k14 k15 k22 k23) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y1_2


theorem plane3_x6_7_y1_4 : Both (block k14 k15 k38 k39) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y1_4


theorem plane3_x6_7_y1_6 : Both (block k14 k15 k54 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y1_6


theorem plane3_x6_7_y2_3 : Both (block k22 k23 k30 k31) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y2_3


theorem plane3_x6_7_y2_5 : Both (block k22 k23 k46 k47) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y2_5


theorem plane3_x6_7_y2_7 : Both (block k22 k23 k62 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y2_7


theorem plane3_x6_7_y3_4 : Both (block k30 k31 k38 k39) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y3_4


theorem plane3_x6_7_y3_6 : Both (block k30 k31 k54 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y3_6


theorem plane3_x6_7_y4_5 : Both (block k38 k39 k46 k47) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y4_5


theorem plane3_x6_7_y4_7 : Both (block k38 k39 k62 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y4_7


theorem plane3_x6_7_y5_6 : Both (block k46 k47 k54 k55) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y5_6


theorem plane3_x6_7_y6_7 : Both (block k54 k55 k62 k63) := by
  apply certify _ false false
  · unfold mir
    decide +kernel
  · unfold mir
    decide +kernel
  · unfold Coherent
    decide +kernel
#print axioms plane3_x6_7_y6_7

end SignBridge.Spatial.Catalogue.P3
