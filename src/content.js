/* ---- static content: topics (fihrist), elifba lessons, intro, help, reciters ---- */
const L3=(mn,tr,en)=>({mn,tr,en,kk:(I18X.kk.L3[tr]||en),ky:(I18X.ky.L3[tr]||en)});
/* Fihrist: categories → [mn, tr, en, refs] */
const TOPICS=[
{c:L3("Итгэл үнэмшил","İman","Faith"),t:[
["Тавхид (Аллахын ганц бие)","Tevhid","Oneness of God","2:163,2:255,3:18,59:22-24,112:1-4"],
["Аллахын сайхан нэрс","Esmâ-i Hüsnâ","Beautiful Names of God","7:180,17:110,20:8,59:22-24"],
["Ширк (Аллахтай эн зэрэгцүүлэх)","Şirk","Associating partners with God","4:48,4:116,31:13"],
["Мэлэкүүд","Melekler","Angels","2:97-98,2:285,35:1,66:6"],
["Ариун судрууд","İlâhî kitaplar","Revealed books","2:4,3:3-4,4:136,5:44-48"],
["Гэгээн элч нар","Peygamberler","Prophets","2:136,4:163-165,6:83-90"],
["Далд ертөнц (гайб)","Gayb","The unseen","6:59,27:65,31:34"],
["Кадар (хувь тавилан)","Kader","Divine decree","9:51,25:2,54:49,57:22-23"],
["Үхэл","Ölüm","Death","3:185,21:35,29:57,62:8"],
["Ертөнцийн төгсгөл","Kıyamet","The Hour","81:1-14,82:1-5,84:1-6,99:1-8"],
["Хойд ертөнц","Âhiret","The Hereafter","2:4,22:7,101:1-11"],
["Диваажин","Cennet","Paradise","2:25,47:15,55:46-78,56:10-40,76:11-22"],
["Там","Cehennem","Hell","4:56,14:16-17,44:43-50,56:41-56"]]},
{c:L3("Мөргөл","İbadet","Worship"),t:[
["Уншлага мөргөл (намаз)","Namaz","Prayer","2:43,2:238,4:103,11:114,17:78-79,20:14,29:45"],
["Жумагийн мөргөл","Cuma namazı","Friday prayer","62:9-11"],
["Шөнийн мөргөл","Gece namazı (teheccüd)","Night prayer","17:79,73:1-8"],
["Угаал (вузу, гусул)","Abdest ve gusül","Ablution","4:43,5:6"],
["Кибла","Kıble","Qibla","2:142-150"],
["Мацаг барих (ораза)","Oruç","Fasting","2:183-187"],
["Ариуслын өглөг ба садака","Zekât ve sadaka","Alms and charity","2:261-274,9:60,9:103"],
["Хаж","Hac","Pilgrimage","2:196-203,3:96-97,22:26-33"],
["Тахил","Kurban","Sacrifice","22:34-37,108:2"],
["Залбирал (дуа)","Dua","Supplication","2:186,2:201,7:55,25:74,40:60"],
["Аллахыг дурсах (зикр)","Zikir","Remembrance of God","2:152,13:28,33:41-42"],
["Куран унших","Kur'an okumak","Reciting the Qur'an","16:98,73:4"]]},
{c:L3("Ёс суртахуун","Ahlak","Character"),t:[
["Сайн ёс суртахуун","Güzel ahlâk","Good character","17:23-39,25:63-76,31:12-19"],
["Үнэнч шударга байх","Doğruluk","Truthfulness","9:119,33:70-71"],
["Итгэлийг хадгалах, амлалтаа биелүүлэх","Emanet ve ahde vefa","Trust and keeping promises","4:58,17:34,23:8"],
["Уучлах","Affetmek","Forgiveness","3:134,24:22,42:40,42:43"],
["Уур хилэнгээ дарах","Öfkeyi yenmek","Controlling anger","3:134,42:37"],
["Тэвчээр","Sabır","Patience","2:153-157,3:200,39:10,103:1-3"],
["Талархал","Şükür","Gratitude","2:152,14:7,31:12"],
["Аллахад найдах","Tevekkül","Trust in God","3:159,8:2,65:3"],
["Наманчлал (тавба)","Tövbe","Repentance","4:110,9:104,39:53,66:8"],
["Даруу байдал","Alçak gönüllülük","Humility","17:37,25:63,31:18-19"],
["Атаа жөтөө","Haset","Envy","4:54,113:5"],
["Хов жив ба сэжиг","Gıybet ve sû-i zan","Backbiting and suspicion","49:11-12"],
["Сайхан үг","Güzel söz","Kind words","2:83,14:24-26,17:53"],
["Мэндчилгээ","Selamlaşma","Greeting","4:86,24:27,24:61"],
["Гайхуулах (рия)","Riya (gösteriş)","Showing off","2:264,4:142,107:4-7"],
["Харамч байдал","Cimrilik","Stinginess","3:180,4:37,47:38"],
["Үрэлгэн байдал","İsraf","Extravagance","7:31,17:26-27,25:67"]]},
{c:L3("Гэр бүл","Aile","Family"),t:[
["Эцэг эхийн эрх","Anne-baba hakkı","Parents","17:23-24,29:8,31:14-15,46:15"],
["Гэрлэлт ба гэр бүл","Evlilik ve aile","Marriage","4:1,4:19,25:74,30:21"],
["Гэр бүл салалт","Boşanma","Divorce","2:228-232,65:1-7"],
["Хүүхэд","Çocuklar","Children","6:151,17:31,25:74,64:15"],
["Эмэгтэйчүүдийн эрх","Kadın hakları","Rights of women","4:4,4:19,4:32,4:124"],
["Ах дүү, хамаатан садан","Akraba hakkı","Relatives","2:177,4:36,16:90,17:26"],
["Хөршийн эрх","Komşu hakkı","Neighbours","4:36"],
["Өнчин хүүхэд","Yetimler","Orphans","2:220,4:2-10,93:9,107:1-2"],
["Өв залгамжлал","Miras","Inheritance","4:7,4:11-12,4:176"],
["Гэрт орохдоо зөвшөөрөл авах","Evlere izinle girmek","Asking permission to enter","24:27-29,24:58-59"],
["Хувцаслалт","Tesettür","Modesty in dress","24:30-31,33:59"]]},
{c:L3("Нийгэм","Toplum","Society"),t:[
["Шударга ёс","Adalet","Justice","4:58,4:135,5:8,16:90"],
["Ахан дүүсэг ёс","Kardeşlik","Brotherhood","3:103,49:10"],
["Зөвлөлдөх","İstişare","Consultation","3:159,42:38"],
["Удирдагчдад захирагдах","Ulu'l-emre itaat","Obeying those in authority","4:59"],
["Ядуу хүнд туслах","Fakirlere yardım","Helping the poor","2:177,2:273,76:8-9,90:11-16"],
["Худалдаа ба хэмжүүр","Ticaret ve ölçü","Trade and fair measure","17:35,83:1-6"],
["Өр зээл ба гэрээ бичих","Borç ve sözleşme","Debts and contracts","2:282-283"],
["Хүү (риба)","Faiz","Usury","2:275-280,3:130"],
["Хахууль","Rüşvet","Bribery","2:188"],
["Хулгай","Hırsızlık","Theft","5:38-39"],
["Хүний амь","İnsan hayatı","Human life","4:93,5:32,17:33"],
["Завхайралаас зайлсхийх","Zinadan sakınmak","Avoiding adultery","17:32,25:68"],
["Архи ба мөрийтэй тоглоом","İçki ve kumar","Wine and gambling","2:219,5:90-91"],
["Халал ба харам хоол","Helal ve haram yiyecekler","Lawful and unlawful food","2:172-173,5:3,6:145"],
["Үймээн самуун","Bozgunculuk","Corruption","2:11-12,2:205"],
["Энх тайван","Barış","Peace","2:208,4:90,8:61"]]},
{c:L3("Гэгээн элч нар","Peygamberler","Prophets"),t:[
["Адам (а.с)","Hz. Âdem","Adam","2:30-38,7:11-25"],
["Идрис (а.с)","Hz. İdris","Idris","19:56-57"],
["Нух (а.с)","Hz. Nûh","Noah","11:25-49,71:1-28"],
["Худ (а.с)","Hz. Hûd","Hud","11:50-60"],
["Салих (а.с)","Hz. Sâlih","Salih","11:61-68"],
["Ибрахим (а.с)","Hz. İbrâhim","Abraham","2:124-132,14:35-41,37:83-111"],
["Исмаил (а.с)","Hz. İsmâil","Ishmael","2:127-129,19:54-55"],
["Лут (а.с)","Hz. Lût","Lot","11:77-83"],
["Юсуф (а.с)","Hz. Yûsuf","Joseph","12:1-111"],
["Шуайб (а.с)","Hz. Şuayb","Shuayb","11:84-95"],
["Муса (а.с)","Hz. Mûsâ","Moses","20:9-98,28:3-46"],
["Давуд (а.с)","Hz. Dâvûd","David","34:10-11,38:17-26"],
["Сулайман (а.с)","Hz. Süleyman","Solomon","27:15-44,38:30-40"],
["Аюуб (а.с)","Hz. Eyyûb","Job","21:83-84,38:41-44"],
["Юнус (а.с)","Hz. Yûnus","Jonah","21:87-88,37:139-148"],
["Закария ба Яхья (а.с)","Hz. Zekeriyyâ ve Hz. Yahyâ","Zechariah and John","19:2-15"],
["Мариям ба Иса (а.с)","Hz. Meryem ve Hz. Îsâ","Mary and Jesus","3:42-59,19:16-36"],
["Мухаммед (с.а.в)","Hz. Muhammed","Muhammad","21:107,33:21,33:40,48:29"],
["Лукман","Lokmân","Luqman","31:12-19"],
["Агуйн нөхөд","Ashâb-ı Kehf","People of the Cave","18:9-26"],
["Зулкарнайн","Zülkarneyn","Dhul-Qarnayn","18:83-98"]]},
{c:L3("Орчлон ертөнц","Kâinat","Creation"),t:[
["Орчлон дахь тэмдгүүд","Kâinattaki âyetler","Signs in creation","3:190-191,30:20-25,67:3-4"],
["Бүтээл","Yaratılış","Creation of the world","7:54,21:30,41:9-12"],
["Хүний бүтээл","İnsanın yaratılışı","Creation of man","22:5,23:12-14,96:2"],
["Тэнгэр ба газар","Gökler ve yer","Heavens and earth","2:164,51:47"],
["Ус ба бороо","Su ve yağmur","Water and rain","21:30,25:48-49,56:68-70"],
["Амьтад","Hayvanlar","Animals","6:38,16:5-8,16:66-69"],
["Өдөр ба шөнө","Gece ve gündüz","Night and day","3:190,10:6,25:62"]]},
{c:L3("Куран","Kur'ân","The Qur'an"),t:[
["Куран судар","Kur'ân","The Qur'an","2:2,17:9,39:23,54:17"],
["Кураны хамгаалалт","Kur'ân'ın korunması","Preservation","15:9"],
["Араб хэлээр буусан","Arapça indirilmesi","Revealed in Arabic","12:2"],
["Куранд сорилт","Kur'ân'ın i'câzı","The challenge of the Qur'an","2:23-24,17:88"],
["Кураныг тунгаан бодох","Kur'ân'ı tefekkür","Reflecting on the Qur'an","4:82,38:29,47:24"]]}
];
const LETTERS="ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل م ن ه و ي".split(' ');
const LNAME={mn:"Алиф Ба Та Са Жим Ха Хо Даль Заль Ро Зай Син Шин Сод Дод Тоъ Зоъ Айн Гойн Фа Коф Каф Лям Мим Нун Ха Вав Я".split(' '),
tr:"Elif Be Te Se Cim Ha Hı Dal Zel Ra Ze Sin Şın Sad Dad Tı Zı Ayn Ğayn Fe Kaf Kef Lam Mim Nun He Vav Ye".split(' '),
en:"Alif Ba Ta Tha Jim Ha Kha Dal Dhal Ra Zay Sin Shin Sad Dad Ta Za Ayn Ghayn Fa Qaf Kaf Lam Mim Nun Ha Waw Ya".split(' ')};
const NONJOIN='اادذرزو';
const ELIFBA=[
{part:L3("I хэсэг: Үндсэн мэдлэг","I. Bölüm: Temel bilgiler","Part I: Basics")},
{t:L3("Үсгүүд","Harfler","Letters"),type:'letters',x:'letters',d:L3("Араб цагаан толгой 28 үсэгтэй бөгөөд баруунаас зүүн тийш бичигдэнэ. Үсэг дээр дарж томоор, бүх хэлбэрийг нь харна уу. «لا» нь тусдаа үсэг биш, «ل» ба «ا» үсгийн нийлмэл бичлэг юм.","Arap alfabesinde 28 harf vardır ve sağdan sola yazılır. Bir harfe dokunarak büyük hâlini ve şekillerini görün. «لا» ayrı bir harf değil, «ل» ile «ا»nın birleşik yazılışıdır.","The Arabic alphabet has 28 letters written right to left. Tap a letter to see it large with all its forms. «لا» is not a separate letter but «ل» joined with «ا».")},
{t:L3("Үсгийн хэлбэрүүд","Harflerin şekilleri","Letter forms"),type:'forms',x:'forms',d:L3("Ихэнх үсэг үгийн эхэнд, дунд, төгсгөлд өөр хэлбэртэй бичигдэнэ. ا د ذ ر ز و үсгүүд дараагийн (зүүн талын) үсэгтэй нийлдэггүй.","Harflerin çoğu kelimenin başında, ortasında ve sonunda farklı yazılır. ا د ذ ر ز و harfleri kendisinden sonraki (soldaki) harfe bitişmez.","Most letters change shape at the start, middle and end of a word. ا د ذ ر ز و never join the letter after them.")},
{t:L3("Фатха","Fetha (Üstün)","Fatha"),type:'grid',x:'v:fa',g:'َ',d:L3("Үсгийн дээр байх жижиг налуу зураасыг фатха гэнэ. Үсэгт «а» (зөөлөн үсэгт «э»-д ойр) авиа өгнө.","Harfin üstündeki küçük eğik çizgiye fetha (üstün) denir. Harfe «e», kalın harflerde «a» sesi verir.","The small slanted stroke above a letter is fatha; it gives the sound «a».")},
{t:L3("Фатхыг уртасгах","Fetha'nın uzatılması","Long fatha"),type:'grid',x:'vl:fa',g:'َا',skip:'ا',d:L3("Фатхатай үсгийн дараа алиф ирвэл авиаг нэг алифын хэмжээгээр (2 хөдөлгөөн) уртасгаж уншина: «баа».","Fethalı harften sonra elif gelirse ses bir elif miktarı (iki hareke) uzatılır: «bâ».","An alif after a fatha lengthens the vowel by two counts: «baa».")},
{t:L3("Хос фатха (танвин)","Fetha'nın tenvini (İki üstün)","Double fatha (tanwin)"),type:'grid',x:'vt:fa',g:'ًا',skip:'ا',d:L3("Хоёр фатхыг танвин гэнэ, «ан» гэж уншина. Ихэвчлэн ард нь бичигдсэн алиф уншигдахгүй.","İki üstüne tenvin denir, «en/an» okunur. Arkasındaki elif okunmaz.","Two fathas are read «an»; the alif after it is silent.")},
{t:L3("Касра","Kesra (Esre)","Kasra"),type:'grid',x:'v:ka',g:'ِ',d:L3("Үсгийн доор байх зураасыг касра гэнэ. Үсэгт «и» авиа өгнө.","Harfin altındaki çizgiye kesra (esre) denir. Harfe «i» sesi verir.","The stroke below a letter is kasra; it gives the sound «i».")},
{t:L3("Касрыг уртасгах","Kesra'nın uzatılması","Long kasra"),type:'grid',x:'vl:ka',g:'ِي',skip:'ا',d:L3("Касратай үсгийн дараа сукунтай «я» ирвэл авиаг уртасгана: «бии».","Kesralı harften sonra sakin «ye» gelirse ses uzatılır: «bî».","A silent ya after a kasra lengthens the vowel: «bii».")},
{t:L3("Хос касра","Kesra'nın tenvini (İki esre)","Double kasra"),type:'grid',x:'vt:ka',g:'ٍ',skip:'ا',d:L3("Хоёр касрыг «ин» гэж уншина.","İki esre «in» okunur.","Two kasras are read «in».")},
{t:L3("Дамма","Damme (Ötre)","Damma"),type:'grid',x:'v:da',g:'ُ',d:L3("Үсгийн дээр байх жижиг «و» хэлбэрийн тэмдгийг дамма гэнэ. Үсэгт «у» авиа өгнө.","Harfin üstündeki küçük «و» biçimindeki işarete damme (ötre) denir. Harfe «u/ü» sesi verir.","The small «و»-shaped mark above a letter is damma; it gives the sound «u».")},
{t:L3("Даммыг уртасгах","Damme'nin uzatılması","Long damma"),type:'grid',x:'vl:da',g:'ُو',skip:'ا',d:L3("Даммтай үсгийн дараа сукунтай «вав» ирвэл авиаг уртасгана: «буу».","Ötreli harften sonra sakin «vav» gelirse ses uzatılır: «bû».","A silent waw after a damma lengthens the vowel: «buu».")},
{t:L3("Хос дамма","Damme'nin tenvini (İki ötre)","Double damma"),type:'grid',x:'vt:da',g:'ٌ',skip:'ا',d:L3("Хоёр даммыг «ун» гэж уншина.","İki ötre «un» okunur.","Two dammas are read «un».")},
{t:L3("Сукун (үсэг нийлүүлэх)","Cezm (Harflerin birleştirilmesi)","Sukun (joining letters)"),type:'grid',x:'sukun',pre:'أَ',g:'ْ',skip:'ا',d:L3("Сукун (жазм) тавьсан үсэг өөрөө хөдөлгөөнгүй бөгөөд өмнөх үсэгтэйгээ нийлж уншигдана: «аб».","Cezimli (sakin) harf harekesizdir, kendinden önceki harfle birleşerek okunur: «eb».","A letter with sukun has no vowel and joins the previous letter: «ab».")},
{t:L3("Шадда","Şedde","Shadda"),type:'grid',x:'shadda',pre:'أَ',g:'َّ',skip:'ا',d:L3("Шадда тавьсан үсгийг хоёр удаа — эхлээд сукунтай, дараа нь хөдөлгөөнтэй — уншина: «абба».","Şeddeli harf iki kez okunur: önce sakin, sonra harekeli: «ebbe».","A letter with shadda is pronounced twice, first silent then voweled: «abba».")},
{t:L3("Бататгах дасгал","Pekiştirme","Practice"),type:'ayat',x:'review',refs:'1:1-7,112:1-4,108:1-3',d:L3("Сурсан зүйлээ эдгээр айлдвараар давтана уу.","Öğrendiklerinizi bu âyetlerle tekrar edin.","Review what you learned with these verses.")},
{part:L3("II хэсэг: Тажвидын дүрэм","II. Bölüm: Tecvid uygulamaları","Part II: Tajwid")},
{t:L3("Замир (ха үсэг)","Zamir (Hâ harfi)","Pronoun ha"),type:'ayat',x:'zamir',refs:'2:255',d:L3("«هُۥ / هِۦ» гэсэн замирын ард жижиг вав/я байвал, өмнөх нь хөдөлгөөнтэй үед уртасгаж уншина (لَهُۥ). Жижиг тэмдэггүй бол уртасгахгүй.","Zamir hâsının altında/üstünde küçük vav ya da ye varsa (لَهُۥ) bir elif miktarı uzatılır; bu küçük işaret yoksa uzatılmaz.","When the pronoun ha carries a small waw or ya (لَهُۥ) it is lengthened; without that mark it is not.")},
{t:L3("Вакф (зогсох)","Vakf","Stopping (waqf)"),type:'signs',x:'vakf',d:L3("Айлдварын төгсгөл эсвэл зогсох тэмдэгт дээр зогсоход сүүлийн үсгийг сукунтай уншина. Хос фатха «а» болж уншигдана. Мусхаф дахь тэмдгүүд:","Âyet sonunda ya da durak işaretinde durulurken son harf sakin okunur; iki üstün «e/a»ya dönüşür. Mushaftaki işaretler:","When stopping at a verse end or stop sign, the last letter is read with sukun and double fatha becomes «a». Signs in the mushaf:")},
{t:L3("Ро үсэг","Râ harfi","The letter Ra"),type:'ayat',x:'ra',refs:'108:2,97:1-5',d:L3("«ر» нь фатха, дамма авсан үед зузаан, касратай үед нимгэн уншигдана.","«ر» üstün ve ötreli iken kalın, esreli iken ince okunur.","«ر» is heavy with fatha or damma and light with kasra.")},
{t:L3("«Аллах» үгийн лям","Lafzatullah'ın lâmı","Lam of «Allah»"),type:'ayat',x:'lafz',refs:'1:1,112:1-2',d:L3("«ٱللَّه» үгийн өмнөх үсэг фатха эсвэл даммтай бол лям зузаан; касратай бол нимгэн уншигдана.","«ٱللَّه» lafzından önceki harf üstün ya da ötreli ise lâm kalın, esreli ise ince okunur.","The lam of «ٱللَّه» is heavy after fatha or damma and light after kasra.")},
{t:L3("Изхар","İzhâr","Izhar"),type:'rule',x:'izhar',l:'ء ه ع ح غ خ',refs:'2:62',d:L3("Сукунтай нун эсвэл танвины дараа эдгээр хоолойн үсэг ирвэл нуныг тод, ганна (хамрын авиа)-гүй уншина.","Sakin nun veya tenvinden sonra bu boğaz harflerinden biri gelirse nun açıkça, ğunnesiz okunur.","Before these throat letters, nun sakin or tanwin is pronounced clearly without nasalisation.")},
{t:L3("Ихфа","İhfâ","Ikhfa"),type:'rule',x:'ihfa',l:'ت ث ج د ذ ز س ش ص ض ط ظ ف ق ك',refs:'2:25',d:L3("Сукунтай нун эсвэл танвины дараа эдгээр 15 үсгийн нэг ирвэл нуныг хамраар далдлан ганнатай уншина.","Sakin nun veya tenvinden sonra bu 15 harften biri gelirse nun genizden gizlenerek ğunneli okunur.","Before these 15 letters, nun sakin or tanwin is hidden with nasalisation.")},
{t:L3("Ганнагүй идгам","İdğâm-ı bilâ ğunne","Idgham without ghunna"),type:'rule',x:'idb',l:'ل ر',refs:'2:5',d:L3("Сукунтай нун эсвэл танвины дараа «ل» эсвэл «ر» ирвэл нун тэр үсэгт нэвтэрч, ганнагүй уншигдана.","Sakin nun veya tenvinden sonra «ل» ya da «ر» gelirse nun o harfe katılır, ğunnesiz okunur.","Before «ل» or «ر», nun merges into the letter without nasalisation.")},
{t:L3("Ганнатай идгам","İdğâm-ı mea'l-ğunne","Idgham with ghunna"),type:'rule',x:'idm',l:'ي ن م و',refs:'2:8',d:L3("Сукунтай нун эсвэл танвины дараа «ي ن م و» ирвэл нун тэр үсэгт нэвтэрч, ганнатай уншигдана.","Sakin nun veya tenvinden sonra «ي ن م و» gelirse nun o harfe katılır, ğunneli okunur.","Before «ي ن م و», nun merges into the letter with nasalisation.")},
{t:L3("Мим-ийн ганнатай идгам","İdğâm-ı misleyn mea'l-ğunne","Merging of mim"),type:'rule',x:'mim2',l:'م',refs:'2:10',d:L3("Сукунтай мимийн дараа мим ирвэл хоёуланг нь нийлүүлж ганнатай уншина.","Sakin mimden sonra mim gelirse ikisi birleştirilip ğunneli okunur.","A silent mim before mim merges with nasalisation.")},
{t:L3("Иклаб","İklâb","Iqlab"),type:'rule',x:'iklab',l:'ب',refs:'2:27',d:L3("Сукунтай нун эсвэл танвины дараа «ب» ирвэл нун «м» болж хувирч, ганнатай уншигдана (жижиг «ۢ» тэмдэг).","Sakin nun veya tenvinden sonra «ب» gelirse nun «mim»e dönüşür ve ğunneli okunur (küçük «ۢ» işareti).","Before «ب», nun turns into mim with nasalisation (small «ۢ»).")},
{t:L3("Уруулын ихфа","İhfâ-i şefevî","Labial ikhfa"),type:'rule',x:'ihfas',l:'ب',refs:'105:4',d:L3("Сукунтай мимийн дараа «ب» ирвэл мимийг уруулаар далдлан ганнатай уншина.","Sakin mimden sonra «ب» gelirse mim dudaklarda gizlenerek ğunneli okunur.","A silent mim before «ب» is hidden at the lips with nasalisation.")},
{t:L3("Ижил үсгийн идгам","İdğâm-ı misleyn bilâ ğunne","Merging identical letters"),type:'ayat',x:'misl',refs:'2:16',d:L3("Сукунтай үсгийн дараа яг ижил үсэг ирвэл хоёуланг нь нэг шадда мэт нийлүүлж уншина.","Sakin bir harften sonra aynı harf gelirse ikisi şeddeli tek harf gibi okunur.","A silent letter followed by the same letter is read as one doubled letter.")},
{t:L3("Ойролцоо ба төстэй үсгийн идгам","İdğâm-ı mütekâribeyn / mütecâniseyn","Merging close letters"),type:'ayat',x:'mutek',refs:'77:20,2:256',d:L3("Гарах цэг нь ойролцоо (ق→ك) эсвэл ижил (د→ت) хоёр үсэг дараалан ирвэл эхнийх нь хоёр дахьдаа нэвтэрнэ.","Mahreçleri yakın (ق→ك) ya da aynı (د→ت) iki harf art arda gelirse birincisi ikincisine katılır.","When two letters with close (ق→ك) or shared (د→ت) articulation meet, the first merges into the second.")},
{t:L3("Калкала","Kalkale","Qalqala"),type:'rule',x:'kalk',l:'ق ط ب ج د',refs:'112:1-4',d:L3("«قُطْبُ جَدٍّ» гэсэн 5 үсэг сукунтай эсвэл зогсох үед бага зэрэг чичиргээтэй (цохилттой) уншигдана.","«قُطْبُ جَدٍّ» harfleri sakin olduğunda ya da üzerinde durulduğunda hafif bir sarsıntıyla okunur.","The letters of «قُطْبُ جَدٍّ» are pronounced with a slight echo when silent or at a stop.")},
{t:L3("Мадд: тобиъи ба муттасил","Medd-i tabîî ve muttasıl","Natural and joined madd"),type:'ayat',x:'madd1',refs:'1:1-7,110:1',d:L3("Байгалийн мадд 2 хөдөлгөөн уртасгана. Мадд үсгийн ард нэг үгэнд хамза ирвэл (جَآءَ) 4–5 хөдөлгөөн уртасгана.","Medd-i tabîî iki hareke uzatılır. Med harfinden sonra aynı kelimede hemze gelirse (جَآءَ) 4–5 hareke uzatılır.","Natural madd is two counts; with a hamza in the same word (جَآءَ) it is 4–5 counts.")},
{t:L3("Мадд: мунфасил, лазим, ариз, лин","Medd-i munfasıl, lâzım, ârız, lîn","Other madd types"),type:'ayat',x:'madd2',refs:'108:1,1:7,1:2-4,106:1-4',d:L3("Мунфасил: хамза дараагийн үгэнд (إِنَّآ أَعۡطَيۡنَٰكَ). Лазим: ард нь шадда/сукун (ٱلضَّآلِّينَ) — 6 хөдөлгөөн. Ариз: зогсох үед 2–4–6. Лин: сукунтай вав/я-ийн өмнө фатха (قُرَيۡشٍ).","Munfasıl: hemze sonraki kelimede (إِنَّآ أَعۡطَيۡنَٰكَ). Lâzım: ardında şedde/sükûn (ٱلضَّآلِّينَ), 6 hareke. Ârız: vakıfta 2–4–6. Lîn: sakin vav/ye'den önce üstün (قُرَيۡشٍ).","Munfasil: hamza in the next word. Lazim: followed by shadda/sukun, 6 counts. Arid: at a stop, 2–4–6. Lin: fatha before silent waw/ya (قُرَيۡشٍ).")},
{t:L3("Хуруф мукатаъа","Hurûf-u mukattaa","Disjointed letters"),type:'ayat',x:'muk',refs:'2:1,19:1,36:1,42:1-2,50:1',d:L3("Зарим сурегийн эхэнд байх тусдаа үсгүүдийг нэр тус бүрээр нь уншина: «الٓمٓ» = алиф-лям-мим.","Bazı surelerin başındaki harfler isimleriyle okunur: «الٓمٓ» = elif-lâm-mîm.","The separate letters opening some surahs are read by their names: «الٓمٓ» = alif-lam-mim.")},
{t:L3("Танвинаас дамжих","Tenvinli kelimelerden geçiş","Joining after tanwin"),type:'ayat',x:'tenv',refs:'2:180',d:L3("Танвинтай үгийн дараа васлын алиф (ٱ) ирвэл зогсолгүй дамжихдаа касратай «н» (нун васл) нэмж уншина: «хайран-ил-васийя».","Tenvinli kelimeden sonra vasl elifi (ٱ) gelirse geçerken araya esreli bir «nun» eklenir: «hayranil-vasiyye».","After tanwin, when a wasla alif (ٱ) follows, a nun with kasra is added when joining: «khayranil-wasiyya».")},
{t:L3("Суре дээр дадлага","Uygulama (Sure tatbikatı)","Practice on surahs"),type:'ayat',x:'surah',refs:'1:1-7,2:1-5,105:1-5,106:1-4,107:1-7,108:1-3,109:1-6,110:1-3,111:1-5,112:1-4,113:1-5,114:1-6,59:22-24,2:255,2:285-286',d:L3("Богино суре болон онцлох айлдваруудаар дадлага хийнэ үү. Айлдвар дээр дарж уншлагын хэсэгт шилжинэ.","Kısa sureler ve önemli âyetlerle uygulama yapın. Âyete dokunarak okuma bölümüne geçin.","Practise with short surahs and key verses. Tap a verse to open it in the reader.")}
];
const SIGNS=[['ۘ',L3("Заавал зогсох (лазим)","Durmak gerekir (lâzım)","Must stop")],['ۗ',L3("Зогсох нь дээр","Durmak daha iyidir","Stopping is better")],['ۖ',L3("Үргэлжлүүлэх нь дээр","Geçmek daha iyidir","Continuing is better")],['ۚ',L3("Зогсож ч, үргэлжлүүлж ч болно","Durulabilir de geçilebilir de","Either is allowed")],['ۙ',L3("Зогсохгүй","Durulmaz","Do not stop")],['ۛ',L3("Хоёр тэмдгийн зөвхөн нэгэнд зогсоно","İki işaretten yalnız birinde durulur","Stop at only one of the two")],['ۜ',L3("Сакта: амьсгал авалгүй богино түр зогсолт","Sekte: nefes almadan kısa durak","Brief pause without breath")],['۩',L3("Сажда айлдвар","Secde âyeti","Verse of prostration")],['۞',L3("Хизбийн (дөрөвний нэг) эхлэл","Hizb (rub') başlangıcı","Start of a hizb quarter")]];
/* Mukaddime: [title, paragraphs[]] per language */
const INTRO={
mn:[["Куран гэж юу вэ","Ариун Куран бол Аллахаас Мухаммед гэгээн элчид (с.а.в) 610–632 оны хооронд, 23 жилийн турш хэсэг хэсгээр буулгагдсан эцсийн ариун судар юм. «Куран» гэдэг нь «уншигдах зүйл» гэсэн утгатай. Мусульманчууд үүнийг Аллахын үг гэж итгэдэг бөгөөд амьдралын удирдамж болгодог."],
["Буулгалт ба эмхэтгэл","Айлдварууд буух бүрд гэгээн элчийн зааврын дагуу бичигдэж, олон хүн цээжилдэг байв. Абу Бакрын үед (633) Зайд ибн Сабит айлдваруудыг нэг мусхаф болгон эмхэтгэв. Османы үед (650 орчим) энэ мусхафаас албан ёсны хувиудыг хуулж, бүс нутгуудад илгээсэн. Өнөөгийн бүх мусхаф эдгээрээс улбаатай."],
["Бүтэц","Куран 114 суре, 6236 айлдвараас бүрдэнэ. Уншихад хялбар болгох үүднээс 30 жуз, 60 хизбд хуваагдсан. Мекке хотод буусан суренүүдэд итгэл үнэмшил, Мадинад буусан суренүүдэд нийгэм, хууль ёсны асуудал голлон өгүүлэгддэг. Суренүүд буусан дарааллаар бус, гэгээн элчийн заасан дарааллаар байрласан."],
["Унших ёс","Куран уншихын өмнө ариун цэвэр байх, «Аузу биллахи минаш-шайтаанир-ражиим» болон «Бисмиллах»-аар эхлэх нь ёс юм. Аажуу, тажвидын дүрмийг баримтлан, утгыг нь тунгаан уншихыг Куран өөрөө зөвлөдөг (73:4)."],
["Энэ хэвлэлийн тухай","Араб эх: Хафс уншлагын Усмани бичвэр (Мадина мусхаф, 604 хуудас). Монгол утга агуулга нь араб эхийн шууд орлох зүйл биш, айлдварын утгыг ойлгоход туслах орчуулга юм. Зургаан газарт хоёр айлдварыг хамтад нь орчуулсан (11:96–97, 15:92–93, 20:29–30, 26:47–48, 40:30–31, 52:11–12)."]],
tr:[["Kur'an nedir","Kur'ân-ı Kerîm, Allah tarafından Hz. Muhammed'e (s.a.s.) 610–632 yılları arasında, 23 yılda parça parça indirilen son ilâhî kitaptır. «Kur'an» kelimesi «okunan» anlamına gelir. Müslümanlar onu Allah'ın kelâmı olarak kabul eder ve hayatlarına rehber edinir."],
["İniş ve derleniş","Âyetler indikçe Hz. Peygamber'in gözetiminde yazıya geçirilmiş ve pek çok sahâbî tarafından ezberlenmiştir. Hz. Ebû Bekir döneminde (633) Zeyd b. Sâbit âyetleri tek bir mushafta topladı. Hz. Osman döneminde (650 civarı) bu mushaftan resmî nüshalar çoğaltılıp merkezlere gönderildi. Bugünkü mushafların hepsi bunlara dayanır."],
["Yapısı","Kur'an 114 sure ve 6236 âyetten oluşur; okumayı kolaylaştırmak için 30 cüz ve 60 hizbe ayrılmıştır. Mekke'de inen surelerde daha çok iman esasları, Medine'de inenlerde toplum ve hukukla ilgili hükümler öne çıkar. Sureler iniş sırasına göre değil, Hz. Peygamber'in öğrettiği tilâvet sırasına göre dizilmiştir."],
["Okuma âdâbı","Kur'an okumadan önce temiz olmak, «Eûzü besmele» ile başlamak âdâbdandır. Kur'an, ağır ağır ve tecvidle, anlamını düşünerek okunmasını öğütler (73:4)."],
["Bu baskı hakkında","Arapça metin: Hafs rivayetiyle Osmanî hat (Medine mushafı, 604 sayfa). Moğolca meal, Arapça metnin yerini tutmaz; âyetlerin anlamını kavramaya yardımcı bir tercümedir. Altı yerde iki âyet birlikte tercüme edilmiştir (11:96–97, 15:92–93, 20:29–30, 26:47–48, 40:30–31, 52:11–12)."]],
en:[["What is the Qur'an","The Holy Qur'an is the final revealed scripture, sent down by God to the Prophet Muhammad (peace be upon him) in parts over 23 years, between 610 and 632. «Qur'an» means «that which is recited». Muslims believe it is the word of God and take it as the guide of life."],
["Revelation and compilation","Verses were written down under the Prophet's supervision as they were revealed and memorised by many companions. Under Abu Bakr (633), Zayd ibn Thabit compiled them into a single mushaf; under Uthman (c. 650) official copies were made and sent to the major cities. All mushafs today descend from these."],
["Structure","The Qur'an has 114 surahs and 6236 verses, divided into 30 juz and 60 hizb for reading. Meccan surahs focus mainly on faith; Medinan surahs also address community life and law. The surahs follow the order taught by the Prophet, not the order of revelation."],
["Etiquette of reading","It is customary to be in a state of purity and to begin with the ta'awwudh and the basmala. The Qur'an itself asks to be recited slowly and thoughtfully (73:4)."],
["About this edition","Arabic text: Hafs, Uthmani script (Madinah mushaf, 604 pages). The Mongolian translation of meanings does not replace the Arabic text. In six places two verses are translated together (11:96–97, 15:92–93, 20:29–30, 26:47–48, 40:30–31, 52:11–12)."]]
};
/* Mongolian meal colophon (from the printed edition) */
const KUNYE={title:L3("Монгол утга агуулгын тухай","Moğolca meal künyesi","About the Mongolian translation"),
lines:[["Хэвлэл","Түрк Улсын Шашны Хэрэг Эрхлэх Газар (Diyanet İşleri Başkanlığı), №1715, 1-р хэвлэл, Анкара, 2020"],["ISBN","978-625-7137-06-5"],["Монгол орчуулгыг бэлтгэсэн","Мархабагийн Салих (шашин судлалын магистр, араб хэл-уран зохиолын багш); Бэжээгийн Баттогтох (ислам судлаач)"],["Хянан тохиолдуулж, найруулан зассан","Проф. доктор (PhD) Таукейн Султан"],["Компьютерийн эх","Чойсүрэндоржийн Эрдэнэбулган"],["Ерөнхий зохион байгуулагч","Проф. док. Хуриe Марти"],["Хэвлэлийг хариуцсан эрхлэгч","Проф. док. Фатих Курт"],["Зохион байгуулагч","Юнус Иүксел"],["Зохиогчийн эрх","© Diyanet İşleri Başkanlığı"]]};
/* Ses: yalnızca kullanım izni açıkça belirtilmiş kayıtlar. Kaynak: Islamic Network CDN (alquran.cloud) —
   kullanım şartları: kayıtlar hafızlar/vârisleri tarafından ücretsiz, ticari olmayan yeniden dağıtım için lisanslı.
   [edition, MN, TR, EN, bitrate, kfc] — kfc=1: Kral Fahd Kur'an Kompleksi'nin Hafs tilavet listesinde yer alan hafız (listede önce gelir). */
const RECITERS=[
['ar.hudhaify',"Али аль-Хузайфи","Ali el-Huzeyfî","Ali Al-Hudhaify",128,1],
['ar.muhammadayyoub',"Мухаммед Аюуб","Muhammed Eyyûb","Muhammad Ayyoub",128,1],
['ar.ibrahimakhbar',"Ибрахим аль-Ахдар","İbrâhim el-Ahdar","Ibrahim Al-Akhdar",32,1],
['ar.abdullahbasfar',"Абдулла Басфар","Abdullah Basfar","Abdullah Basfar",192],
['ar.alafasy',"Мишари Рашид аль-Афаси","Mişâri Râşid el-Afâsî","Mishary Rashid Alafasy",128],
['ar.abdulbasitmurattal',"Абдулбасит Абдуссамад (муратталь)","Abdulbâsit Abdussamed (Murattal)","Abdul Basit (Murattal)",192],
['ar.minshawi',"Мухаммед Сиддик аль-Миншави","Muhammed Sıddîk el-Minşâvî","Muhammad Siddiq al-Minshawi",128],
['ar.husary',"Махмуд Халил аль-Хусари","Mahmûd Halîl el-Husarî","Mahmoud Khalil Al-Husary",128],
['ar.saoodshuraym',"Сууд аш-Шурайм","Suud eş-Şureym","Saud Al-Shuraim",64],
['ar.abdurrahmaansudais',"Абдуррахман ас-Судайс","Abdurrahman es-Sudeys","Abdurrahman As-Sudais",192],
['ar.mahermuaiqly',"Махир аль-Муайкли","Mâhir el-Muaykılî","Maher Al-Muaiqly",128],
['ar.shaatree',"Абу Бакр аш-Шатри","Ebû Bekir eş-Şâtırî","Abu Bakr Al-Shatri",128]];
/* eski (everyayah) kayıtlı tercihler → yeni kimlik; listeden çıkarılanlar ilk hafıza düşer */
const REC_OLD={'Alafasy_128kbps':'ar.alafasy','Abdul_Basit_Murattal_192kbps':'ar.abdulbasitmurattal','Minshawy_Murattal_128kbps':'ar.minshawi','Husary_128kbps':'ar.husary','Saood_ash-Shuraym_128kbps':'ar.saoodshuraym','Abdurrahmaan_As-Sudais_192kbps':'ar.abdurrahmaansudais','MaherAlMuaiqly128kbps':'ar.mahermuaiqly','Muhammad_Ayyoub_128kbps':'ar.muhammadayyoub','Hudhaify_128kbps':'ar.hudhaify','Abu_Bakr_Ash-Shaatree_128kbps':'ar.shaatree'};
const KB={ar:["ض ص ث ق ف غ ع ه خ ح ج","ش س ي ب ل ا ت ن م ك ط","ئ ء ؤ ر ى ة و ز ظ د ذ","أ إ آ ٱ"],mn:["ф ц у ж э н г ш ү з к ъ","й ы б ө а х р о л д п","я ч ё с м и т ь в ю е щ"],tr:["e r t y u ı o p ğ ü","a s d f g h j k l ş i","z c v b n m ö ç â î û"]};
const CONTACT_EMAIL='';  /* санал хүсэлтийн и-мэйл: энд бичнэ үү / öneri e-postası buraya */
/* Elifba v8: alt sayfa adları, notlar ve görüntüleyici yazıları (Claude'un yazdığı içerik; Diyanet metni değil) */
const ELF_T={
sub:{intro:L3("Хичээлийн танилцуулга","Dersin tanımı","About the lesson"),letters:L3("Үсгүүд","Harfler","Letters"),
names:L3("Үсэг ба нэр","Harfler ve isimleri","Letters and names"),sounds:L3("Нимгэн ба зузаан","İnce ve kalın harfler","Light and heavy letters"),
shapes:L3("Үг доторх үсэг","Kelimede harfler","Letters inside words"),similar:L3("Төстэй үсгүүд","Benzer harfler","Similar letters"),
forms:L3("Хэлбэрийн хүснэгт","Şekil tablosu","Forms table"),compare:L3("Харьцуулалт","Karşılaştırma","Comparison"),
kavrama:L3("Ойлголт","Kavrama","Understanding"),words:L3("Дадлага: Кураны үгс","Uygulama: Kur'an'dan kelimeler","Practice: words from the Qur'an"),
ayat:L3("Айлдвар дээр","Âyetlerde","In verses"),rletters:L3("Шалтгаан үсгүүд","Sebep harfler","Trigger letters"),
rwords:L3("Кураны жишээ","Kur'an'dan örnekler","Examples from the Qur'an"),rw2:L3("Зузаан ба нимгэн","Kalın ve ince","Heavy and light"),
signs:L3("Тэмдгүүд","İşaretler","Signs")},
n:{letters:L3("Үсэг дээр дарж томоор харна уу. «Дарааллаар харуулах» нь үсгүүдийг нэг нэгээр нь харуулна.","Bir harfe dokunarak büyük hâlini görün. «Sırayla göster» harfleri tek tek gösterir.","Tap a letter to see it large. «Show in order» steps through the letters one by one."),
names:L3("Үсэг бүрийн доор араб нэр ба уншлага нь бий. Нэрийг нь чангаар хэлж давтана уу.","Her harfin altında Arapça adı ve okunuşu var. Adlarını yüksek sesle söyleyerek tekrar edin.","Under each letter are its Arabic name and reading. Say the names aloud."),
sounds:L3("خ ص ض غ ط ق ظ гэсэн 7 үсэг үргэлж зузаан (амны хөндий дүүрэн) уншигдана, бусад нь нимгэн. «ر», «ل» ба «ا» байрлалаасаа хамаарч зузаан эсвэл нимгэн байдаг.","خ ص ض غ ط ق ظ harfleri her zaman kalın (ağız dolusu), diğerleri ince okunur. «ر», «ل» ve «ا» bulunduğu yere göre kalın ya da ince okunur.","The seven letters خ ص ض غ ط ق ظ are always heavy; the rest are light. «ر», «ل» and «ا» are heavy or light depending on position."),
shapes:L3("Үсэг үгийн эхэнд, дунд, төгсгөлд хэрхэн бичигдэхийг Кураны үгсээс харна уу. Тухайн үсэг улаанаар тэмдэглэгдсэн; үг дээр дарвал байгаа айлдварыг нь сонсож болно.","Harfin kelimenin başında, ortasında ve sonunda nasıl yazıldığını Kur'an'daki kelimelerde görün. İlgili harf kırmızıdır; kelimeye dokununca geçtiği âyeti dinleyebilirsiniz.","See how each letter is written at the start, middle and end of words from the Qur'an. The letter is in red; tap a word to hear its verse."),
similar:L3("Хэлбэр нь төстэй үсгүүдийг цэгийн тоо, байрлалаар нь ялгана. Доод мөрөнд тухайн үсэгтэй Кураны үг байна.","Şekli benzeyen harfleri nokta sayısına ve yerine bakarak ayırt edin. Alt satırda o harfin geçtiği Kur'an kelimeleri var.","Tell similar letters apart by the number and position of dots. The lower row shows Qur'an words containing each letter."),
forms:L3("Ихэнх үсэг үгийн эхэнд, дунд, төгсгөлд өөр хэлбэртэй бичигдэнэ.","Harflerin çoğu kelimenin başında, ortasında ve sonunda farklı yazılır.","Most letters change shape at the start, middle and end of a word."),
vgrid:L3("Үсэг бүрийг ээлжлэн уншаад, дараа нь мөр бүрийг эхнээс нь дахин давтана уу.","Harfleri sırayla tek tek okuyun, sonra her satırı baştan sona tekrar edin.","Read each letter in turn, then repeat each row from the start."),
compare:L3("Богино ба урт уншлагыг харьцуулна уу: дээд мөр нь богино, доод мөр нь урт (эсвэл танвинтай).","Kısa ve uzun okunuşu karşılaştırın: üst satır kısa, alt satır uzun (ya da tenvinli).","Compare short and long: the upper row is short, the lower row long (or with tanwin)."),
kavrama:L3("Сукунтай үсгийг өмнөх үсэгтэйгээ нийлүүлж, уртасгалгүй уншина уу.","Cezimli harfi kendinden önceki harfle birleştirerek, uzatmadan okuyun.","Join the letter with sukun to the letter before it, without lengthening."),
words:L3("Эдгээр үгсийг Кураны текстээс энэ хичээлийн тэмдгээр шүүж авав. Үг дээр дарвал байгаа айлдварыг нь сонсож, Куранд нээж болно.","Bu kelimeler Kur'an metninden bu dersin işaretlerine göre seçildi. Bir kelimeye dokunup geçtiği âyeti dinleyebilir, Kur'an'da açabilirsiniz.","These words were selected from the Qur'an text by this lesson's marks. Tap a word to hear its verse or open it in the Qur'an."),
rletters:L3("Энэ дүрэмд хамаарах үсгүүд.","Bu kurala sebep olan harfler.","The letters that trigger this rule."),
rwords:L3("Кураны текстээс олдсон жишээ. Дүрэм хамаарах хэсэг улаанаар тэмдэглэгдсэн; дарвал айлдварыг сонсоно.","Kur'an metninden bulunan örnekler. Kuralın uygulandığı yer kırmızıdır; dokununca âyeti dinlersiniz.","Examples found in the Qur'an text. The part where the rule applies is in red; tap to hear the verse."),
ayat:L3("Айлдварыг хафизтай хамт уншина уу. «Дарааллаар унших» нь айлдваруудыг нэг нэгээр нь уншуулж, одоо уншиж буйг тэмдэглэнэ.","Âyetleri hâfızla birlikte okuyun. «Sırayla oku» âyetleri tek tek okutur ve okunanı işaretler.","Read along with the reciter. «Read in order» plays the verses one by one and marks the current one."),
surah:L3("Суре/айлдварыг хафизтай хамт уншина уу.","Sûreyi hâfızla birlikte okuyun.","Read the surah along with the reciter.")},
light:L3("Нимгэн үсгүүд","İnce harfler","Light letters"),heavy:L3("Зузаан үсгүүд","Kalın harfler","Heavy letters"),
thick:L3("Зузаан уншигдана","Kalın okunur","Read heavy"),thin:L3("Нимгэн уншигдана","İnce okunur","Read light"),
short:L3("богино","kısa","short"),long:L3("урт","uzun","long"),letter:L3("Үсэг","Harf","Letter"),
seqShow:L3("Дарааллаар харуулах","Sırayla göster","Show in order"),seqRead:L3("Дарааллаар унших","Sırayla oku","Read in order"),stop:L3("Зогсоох","Durdur","Stop"),
start:L3("Хичээлийг эхлэх","Derse başla","Start lesson"),lesson:L3("{n}-р хичээл","{n}. ders","Lesson {n}"),
listen:L3("Айлдварыг сонсох","Âyeti dinle","Hear the verse"),open:L3("Куранд нээх","Kur'an'da aç","Open in Qur'an"),
noAudio:L3("Үсгийн аудио бичлэг алга","Harf ses kaydı yok","No letter audio")};

/* Ek mealler (Diyanet basılı mealleri; PDF'ten ayet ayet, metne dokunulmadan). Veri: data/meal-<id>.json, seçilince yüklenir. */
const EXTRA_MEALS=[
{id:'kk',lang:'kk',name:"Қазақша аударма",label:L3("Казах орчуулга","Kazakça meal","Kazakh translation"),kunye:[["Баспа / Yayın", "Түркия Діни істер басқармасы баспалары / Diyanet İşleri Başkanlığı Yayınları: 1120; Библиографиялық кітаптар / Kaynak Eserler: 96"], ["Қазақша аудармасын дайындағандар / Çeviriyi hazırlayanlar", "Мұхаммед Шыңғыс Қажы, Ермек Мұхаммедқали"], ["Ғылыми кеңесші / Bilimsel danışman", "Ержан Қажы Малғажыұлы - Қазақстан мұсылмандары діни басқармасының төрағасы, бас мүфтиi"], ["Жоба жетекшісі / Proje başkanı", "Ораз Серікбай Қажы Сатыбалдыұлы"], ["Редакторы / Redaktör", "Имашев Болатбек Қалиұлы"], ["Құран Кәрім мәтінін зерттеу", "Құран Кәрім зерттеу және қыраат кеңесі"], ["ISBN", "978-975-19-6377-2"], ["", "1-басылым, Анкара 2015 · © Діни істер басқармасы"]]},
{id:'ky',lang:'ky',name:"Ыйык Курандын кыргызча котормосу",label:L3("Киргиз орчуулга","Kırgızca meal","Kyrgyz translation"),kunye:[["Басылма / Yayın", "Дин иштери башкармалыгынын басылмалары / Diyanet İşleri Başkanlığı Yayınları: 1289; Негизги адабияттар / Kaynak Eserler: 150"], ["Котормону даярдагандар / Meali hazırlayanlar", "Абдышүкүр Исмаилов, Дүйшөн Абдылдаев, Садыбакас Доолов, Садык Гавай"], ["Техникалык редакторлор / Son kontrol", "Доц. док. Ферхат Гөкче; Саяс. илим. канд. Козукулов Тимур; Садырбеков Марат; Бегалы уулу Заурбек"], ["ISBN", "978-975-19-6631-5"], ["", "Биринчи басылма, Стамбул 2016 · © Дин иштери башкармалыгы / Diyanet İşleri Başkanlığı"]]}];

/* Kazakça/Kırgızca: Mukaddime, harf adları (I18X'ten) */
INTRO.kk=I18X.kk.intro;INTRO.ky=I18X.ky.intro;LNAME.kk=I18X.kk.lname;LNAME.ky=I18X.ky.lname;

/* Номын сан: Diyanet'in Moğolca yayınları (dijital.diyanet.gov.tr, «Yabancı Dil ve Lehçeler»; 11.12.2026 tarandı).
   Kullanıcı isteğiyle (11.12.2026) sayfalar sitede: books/<id>/NNN.webp (PDF'ten 900px). n=sayfa sayısı, ar=yükseklik/genişlik.
   Moğolca adlar kitap kapağından. Kapaklar: Diyanet Dijital'in kapak görselleri (assets/books/<id>.webp, 360px). */
const DD='https://dijital.diyanet.gov.tr/';
const BOOKS=[
{id:6126,n:152,ar:1.6544,g:0,mn:"Ислам гэж юу вэ?",tr:"İslam Nedir",en:"What Is Islam?",by:"Проф. Др. Хурие Марты",tl:"Нурболат Изай",yr:2024,pg:152,isbn:"978-625-435-678-0",mb:.5,pdf:'6126_1.pdf',slug:'islam-nedir-mogolca',c:0},
{id:6127,n:204,ar:1.6544,g:0,mn:"Би яагаад итгэдэг вэ?",tr:"Niçin İnanıyorum",en:"Why Do I Believe?",by:"Проф. Др. Хурие Марты",tl:"Жумагүль Кулайхан",yr:2024,pg:204,isbn:"978-625-435-842-5",mb:2.5,pdf:'6127_1.pdf',slug:'nicin-inaniyorum-mogolca',c:1},
{id:4167,n:574,ar:1.5422,g:0,mn:"Куран Карим ба монгол утга агуулга",tr:"Kur'an-ı Kerim Moğolca Meali",en:"The Qur'an: Mongolian translation",yr:2020,isbn:"978-625-7137-06-5",mb:4.6,pdf:'4167_1.pdf',slug:'kuran-i-kerim-mogolca-meali',c:2,meal:1},
{id:550,n:57,ar:1.3178,g:1,mn:"Би шашинаа сурч байна",tr:"Dinimi Öğreniyorum",en:"I Am Learning My Religion",pg:57,mb:21,pdf:'dinimi_ogreniyorum_mogolca.pdf',slug:'dinimi-ogreniyorum-mogolca',c:3},
{id:551,n:81,ar:1.2956,g:1,mn:"Би залбирлуудаа сурч байна",tr:"Dualarımı Öğreniyorum",en:"I Am Learning My Prayers",mb:61,pdf:'dualarimi_ogreniyorum_mogolca.pdf',slug:'dualarimi-ogreniyorum-mogolca',c:4},
{id:552,n:83,ar:1.2956,g:1,mn:"Би судраа сурч байна",tr:"Kitabımı Öğreniyorum",en:"I Am Learning My Book",pg:83,mb:27,pdf:'kitabimi_ogreniyorum_mogolca.pdf',slug:'kitabimi-ogreniyorum-mogolca',c:0},
{id:553,n:81,ar:1.2956,g:1,mn:"Би элчийнхээ талаар суралцаж байна",tr:"Peygamberimi Öğreniyorum",en:"I Am Learning About My Prophet",mb:163,pdf:'553_1.pdf',slug:'peygamberimi-ogreniyorum-mogolca',c:1}];
const BK_T={
books:{mn:"Номын сан",tr:"Kütüphane",en:"Library",kk:"Кітапхана",ky:"Китепкана"},
intro:{mn:"Турк Улсын Шашны хэрэг эрхлэх газрын (Diyanet) монгол хэл дээрх ном, товхимлууд. Номууд тус газрын албан ёсны «Diyanet Dijital» сайтаас PDF хэлбэрээр нээгдэнэ; интернэт шаардлагатай.",
 tr:"Diyanet İşleri Başkanlığı'nın Moğolca kitap ve kitapçıkları. Kitaplar Başkanlığın resmî «Diyanet Dijital» sitesinden PDF olarak açılır; internet bağlantısı gerekir.",
 en:"Mongolian-language books and booklets of Türkiye's Presidency of Religious Affairs (Diyanet). They open as PDF from Diyanet's official “Diyanet Dijital” site; an internet connection is needed.",
 kk:"Түркия Діни істер басқармасының (Diyanet) моңғол тіліндегі кітаптары мен кітапшалары. Кітаптар басқарманың ресми «Diyanet Dijital» сайтынан PDF түрінде ашылады; интернет қажет.",
 ky:"Түркия Дин иштери башкармалыгынын (Diyanet) монгол тилиндеги китептери жана китепчелери. Китептер башкармалыктын расмий «Diyanet Dijital» сайтынан PDF түрүндө ачылат; интернет керек."},
g0:{mn:"Ном",tr:"Kitaplar",en:"Books",kk:"Кітаптар",ky:"Китептер"},
g1:{mn:"Хүүхдэд зориулсан цуврал",tr:"Çocuklar için dizi",en:"Series for children",kk:"Балаларға арналған топтама",ky:"Балдар үчүн топтом"},
pdf:{mn:"PDF унших",tr:"PDF oku",en:"Read PDF",kk:"PDF оқу",ky:"PDF окуу"},
page:{mn:"Diyanet Dijital хуудас",tr:"Diyanet Dijital sayfası",en:"Diyanet Dijital page",kk:"Diyanet Dijital беті",ky:"Diyanet Dijital барагы"},
pg:{mn:"хуудас",tr:"sayfa",en:"pages",kk:"бет",ky:"бет"},
by:{mn:"Бэлтгэсэн",tr:"Hazırlayan",en:"Prepared by",kk:"Дайындаған",ky:"Даярдаган"},
tl:{mn:"Орчуулсан",tr:"Çeviri",en:"Translated by",kk:"Аударған",ky:"Которгон"},
meal:{mn:"Энэ сайтын орчуулгын эх сурвалж",tr:"Bu sitedeki mealin kaynağı",en:"Source of this site's translation",kk:"Осы сайттағы аударманың дереккөзі",ky:"Бул сайттагы котормонун булагы"},
big:{mn:"Том файл — Wi-Fi-аар татахыг зөвлөж байна",tr:"Büyük dosya — Wi-Fi ile açmanız önerilir",en:"Large file — Wi-Fi recommended",kk:"Үлкен файл — Wi-Fi арқылы ашқан жөн",ky:"Чоң файл — Wi-Fi аркылуу ачуу сунушталат"},
read:{mn:"Унших",tr:"Oku",en:"Read",kk:"Оқу",ky:"Окуу"},
newtab:{mn:"Шинэ цонхонд нээх",tr:"Yeni sekmede aç",en:"Open in new tab",kk:"Жаңа бетте ашу",ky:"Жаңы өтмөктө ачуу"},
load:{mn:"Ном Diyanet-ийн сайтаас ачаалж байна…",tr:"Kitap Diyanet'in sitesinden yükleniyor…",en:"Loading the book from Diyanet's site…",kk:"Кітап Diyanet сайтынан жүктелуде…",ky:"Китеп Diyanet сайтынан жүктөлүүдө…"},
cont:{mn:"Үргэлжлүүлэх",tr:"Devam et",en:"Continue",kk:"Жалғастыру",ky:"Улантуу"},
dbl:{mn:"Хоёр хуудас",tr:"Çift sayfa",en:"Two pages",kk:"Екі бет",ky:"Эки бет"},
zoom:{mn:"Томруулах",tr:"Büyüt",en:"Zoom",kk:"Үлкейту",ky:"Чоңойтуу"},
all:{mn:"Бүх ном",tr:"Tüm kitaplar",en:"All books",kk:"Барлық кітаптар",ky:"Бардык китептер"}};
