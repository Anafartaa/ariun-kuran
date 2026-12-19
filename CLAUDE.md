# Ариун Куръан — proje notları (Claude için)

Kullanıcıyla **Türkçe** konuş. Uygulamanın varsayılan arayüz dili **Moğolca** (MN); diğerleri English, Қазақша, Кыргызча.
**Türkçe arayüz 18.12.2026'da kaldırıldı** (kullanıcı: sitede Diyanet/Türkiye'yi andıran hiçbir şey olmasın; yalnız hafız adları kalsın).

## Amaç
kuran.diyanet.gov.tr'deki Kur'an okuma deneyimini örnek alan, Moğolca konuşan kullanıcılar için bir Kur'an okuma sitesi.
Birebir kopya değil, daha iyisi isteniyor. Diyanet logosu ve adı kullanılmıyor; kendi markası **«Куран Судар»** (18.12.2026'ya kadar «Ариун Куран»; alan adıyla uyum için değişti, kullanıcı isteği). İngilizce arayüzde «Kuran Sudar»; en/kk/ky başlıktaki `app` genel ad (The Holy Qur'an / Құран Кәрім / Ыйык Куран) olarak kaldı. content.js Fihrist metnindeki «Ариун Куран бол…» marka değil, kalır.

## Şu anki durum (v4, 11.11.2026)
`python3 build.py` → `site/` (yayın, ~53 MB, mushaf fontları dahil) + `preview/index.html` (tek dosya önizleme).
- **Tasarım (v4):** lacivert (Moğol göğü / tezhip lacivert) + altın; okuma sayfası parşömen; fontlar: Cormorant Garamond (başlık),
  Golos Text (arayüz), Literata (meal), Amiri Quran (Arapça). Tezhipli sayfa çerçevesi ve sure kartuşu imza öğesi. Stil: `src/style.css`.
- **Basılı Medine mushafı görünümü:** "Куран" görünümü gerçek sitede Kral Fahd Kompleksi QCF V1 sayfa fontlarıyla 15 satırlık birebir sayfa çizer
  (`mushaf/fonts/QCF_PNNN.woff2` + `mushaf/pages/NNN.json`). Ayarlardan kapatılabilir; önizlemede (claude.ai) akan metne döner.
- Ses: **cdn.islamic.network** (alquran.cloud), 12 hafız — ayrıntı aşağıda "Ses ve izinler". Kaydetme, not dışa aktarma, paylaş, arama filtreleri, PWA: v3'teki gibi.
- Meal **yalnızca** kullanıcının verdiği PDF'ten: `data/meals.json`. Birleşik 6 ayette ikinci ayete metin eklenmez, sadece "↑ 11:96–97" gösterilir.
- **Kaldırılanlar (kullanıcı isteği):** meal yükleme, meal karşılaştırma, Kur'an Sözlüğü / kelime kelime (Moğolca anlam verisi yok).
- Sure adları SABİT: Moğolca meal PDF'indeki adlar. Kullanıcı değiştirilmesini istemiyor.

## v5 düzeltmeleri (10.11.2026)
- Okuma genişliği: okurken `.wrap` 1560px'e kadar; tek sayfa en fazla 920px; QCF yazı boyu üst sınırı 54px.
  Çift sayfa artık ≥1500px ekranda (`isDbl`); daha dar ekranda tek, geniş sayfa. Üst çubuk ≥1480px'te tek satır.
- Üst üste binmeler: sure kartuşu (`.sban` min-height + line-height 2.1), Besmele (`.bsm` line-height 2.15),
  ana sayfa başlığı (`.hero .ttl` line-height 2). Ana sayfa kartları eşit uzamıyor (`.two` align-items:start).
- Ayraç noktaları önceki öğeye bağlı (`.smeta`, `.mt2`): satır başında yalnız nokta kalmıyor.
- Çalan ayet vurgusu sade dolgu (kenar çizgisi yok); mushaf (QCF) görünümünde kutu yerine yazı rengi (`.qw.pl`). Telefon: alt çubuk okumada değilken ortalı; görünüm seçici 118px.
- Ses yerelde/gerçek sitede çalışıyor (cdn.islamic.network, 206). claude.ai artifact'ında CSP yüzünden çalmaz.
- Yayın: GitHub Pages (`.github/workflows/pages.yml`, `site/` yayınlanır). Site herkese açık adreste olur;
  arama motorlarına kapalı (`robots.txt`, `noindex`). PDF depoya konmaz (.gitignore).

## v6: oynatıcı (10.11.2026)
- Oynatıcı küçültülebilir (`S.plMin`, ⌄ düğmesi): sağ altta ince çubuk (ayet, önceki/oynat/sonraki, alt yazı, kapat); ⌃ ile büyür.
- Meal alt yazısı (`S.cap`, varsayılan açık; `#plcap`, `renderCap`): çalan ayetin meali altta, sesle eşzamanlı; Besmele çalarken `m.bism`.
  Metin yalnız `mealTxt` (meals.json) — yeni metin yok. Telefonda büyük oynatıcı açıkken gizli. Takip kaydırması şeridin üstünde durur.
- **Akan metinde mushaf hattı** (`S.font='qcf'`, varsayılan; ayarda "Mushaf (KFGQPC)"): her kelime `mushaf/pages` + QCF sayfa fontundaki
  basılı glifle (`upgradeFlow`, `qfHTML`, `QW`); ayet sonraki sayfaya taşarsa iki sayfa fontu birlikte. Besmele QCF_BSML. Önizlemede (INL) yok → Amiri Quran.
- Varsayılan tek sayfa (`dbl:false`); çift sayfa ayardan açılır. `setV<2` olan kayıtlı ayarlar bir kez qcf + tek sayfaya geçirildi.
- Diğer Kur'an fontları: Amiri Quran, Scheherazade New, Amiri. **Noto Naskh Arabic çıkarıldı**: Tanzil Osmanî metinde
  iklab mimini (U+06E2) üstünle tek işarete birleştiriyor (ör. 3:49 طَيۡرَۢا tenvin gibi görünüyor). Kayıtlı 'naskh' → 'sch' (`FONTS_OK`).

## v7: Elifba ve masaüstü taraması (11.11.2026)
- Elifba harf tablosu: harf `.lg .gl` kendi yüksekliğinde (kuyruklu ج ح خ ع غ م ي ada binmiyor; mürekkep ölçümü ≥5,5px boşluk).
- Metin içi Arapça (`arIn`, `.arin`): ders açıklamalarındaki Arapça örnekler Kur'an fontuyla (önce noktalı daireye düşüyordu).
- Vakf işaretleri NBSP üstünde (`.sgn .s .mk`), tatvil/noktalı daire yok.
- Ayet kartları (`.res`, `.votd`): Arapça satır aralığı 2.3 + meal ile arasında boşluk/çizgi.
- Liste kartları (`.sc .mt2`): sayfa bilgisi her zaman ikinci satırda. Bozuk kayıtlı `sv` verisi sayfayı çökertmez.
- Tarama araçları: Elifba 33 dersin hepsi telefon + 1366 masaüstünde; diğer görünümler 1366 ve 1920'de.

## v8: Elifba yeniden (11.11.2026) — Diyanet'in Elifba yapısı örnek alındı, içeriği kopyalanmadı
- Kod: `src/elifba.js` (build.py `/*@ELIFBA@*/` işaretine app.js içine ekler). Metinler: `content.js` → `ELF_T`; dersler `ELIFBA[].x` anahtarıyla.
- Müfredat: bölüm → ders → alt sayfa (`subsOf`): intro (ders girişi + adımlar + ✓), letters, names (Arapça harf adları), sounds (ince/kalın),
  shapes (başta/ortada/sonda), similar (benzer harfler), forms, vgrid, compare, kavrama, words, rletters, rwords, rw2, signs, ayat, surah:k.
- Sağda görüntüleyici (`viewerHTML`): büyük öğe, n/N, önceki/sonraki (Arapça sırası: sonraki solda), Sırayla göster (1,7 sn) /
  Sırayla oku (âyet sesi, `elfSync` ile işaret), slayt, Âyeti dinle, Kur'an'da aç. Telefonda öğeye dokununca pencere.
- Örnekler Kur'an metninden program ile (`vowelWords`, `ruleItems`): sık geçen kelimeler, her biri ilk geçtiği âyete bağlı; kural yeri kırmızı (`.hlr`).
  İhfâ/izhar/idğam/iklab/mim kuralları Medine imlasındaki işaretlere dayanır (sükûnsuz nûn/mîm, ۢ, ۡ). «الله» bitişik çizildiği için kelimenin tamamı boyanır.
- Harf/kelime ses kaydı YOK (lisanslı kaynak bulunmadı); görüntüleyici bunu açıkça yazar. İlerleme: LS `elf`, konum: LS `elfpos`.

## Geri hareketi (11.11.2026)
- `setHash` artık geçmişe kayıt ekler (`pushState`): ekran, fihrist konusu, Elifba ders/alt sayfa; okurken sayfa çevirme eklemez (replace).
- Pencere/alt menü/yan menü açılınca `ovOpened` bir kayıt ekler; geri hareketi önce onu kapatır. X ile kapatılınca `ovClosed` kaydı geri alır
  (aynı adımda başka ekrana geçilirse kayıt yeni ekranla değiştirilir). `popstate` durumu (`navState`) geri yükler.

## Takip kaydırması (11.11.2026)
- Ses çalarken kullanıcı kaydırırsa (`touchmove`/`wheel`/tuş) takip durur (`FPAUSE`); okunan âyet ekranda kalıyorsa sürer.
  Üstte «Okunan âyete dön» düğmesi (`#fback`) takibi yeniden açar. `resize` yalnız genişlik değişince yeniden çizer (adres çubuğu atlatmasın).

## GİZLİ MOD (11.11.2026 açıldı, 13.11.2026 kullanıcı isteğiyle kapatıldı: site yeniden yayında)
- Kökte `KAPALI` dosyası varken iş akışı siteyi `kapali/` (boş sayfa + önbellek temizleyen sw.js) ile değiştirir. Yeniden açmak: `KAPALI`'yı sil, push.
- Depo GitHub'da herkese açıktı (meals.json dahil); gizli yapmak kullanıcının adımı (Settings → Change visibility → Private).

## v9: Kazakça ve Kırgızca meal (13.11.2026)
- Kaynak: kullanıcının verdiği Diyanet PDF'leri — Kazakça (Ankara 2015, ISBN 978-975-19-6377-2), Kırgızca (İstanbul 2016, ISBN 978-975-19-6631-5).
  PDF'ler depoya konmaz. Veri: `data/meal-kk.json`, `data/meal-ky.json` ({arr, bism, merged, miss, notes, kunye}); seçilince yüklenir (`loadMeal`).
  Künye ve etiketler `content.js` → `EXTRA_MEALS`. Ayarlarda «Meal» seçici (`#mealSel`, `S.meal`).
- Birleşik/eksik/dipnot her meale ayrı (`m.mg`, `m.miss`, `m.notes`; eski global `MERGED` kaldırıldı). Kırgızca 4590 dipnot ayet altında `details.fnd`.
- Ayrıştırma (scratchpad betikleri, depoda değil): PyMuPDF; metin 8.4–9.6 pt, ayet no satır başı + sekme, dipnot işareti <6.2 pt (ayıklanır),
  heceleme tiresi: kelime başka yerde satır ortasında tireli geçmiyorsa birleştirilir.
- Kazakça PDF dizgi hataları (metin eklenmedi): 12:23 ve 54:6 iki kez basılmış (ikincisi atıldı); 21:23 "22." basılmış; 21:58 "558." basılmış;
  7:199 numarası cümle içinde; 96:3, 106:3, 108:3 "З."; 5:28 ve 26:144 numarası yok (metni önceki ayette, birleşik gösterilir);
  **77:15 basılı mealde yok** (`miss`, «basılı mealde yok» yazar). PDF'te 69 birlikte çevrilmiş ayet grubu (N-M. / N-M-K.).

## v10: Kazakça ve Kırgızca arayüz (13.11.2026)
- Arayüz dilleri: mn, tr, en, **kk, ky** (`LANGS`, `LANGN`). Çeviriler `i18n/kk.json`, `i18n/ky.json` (Claude'un çevirisi; anadili konuşanın gözden geçirmesi önerilir):
  `T` (arayüz anahtarları), `L3` (content.js Türkçe metni → çeviri), `topics` (Türkçe konu adı → çeviri), `intro`, `recit`, `lname`, `sn` (sure adları).
  build.py bunları `const I18X=` olarak content.js'in başına gömer; `L3` kk/ky alanlarını I18X'ten doldurur; eksikte İngilizceye düşer.
- Sure adları kk/ky: o dilin Diyanet meal PDF'indeki başlıklardan (Kırgızca 6. sure PDF'te Latin harflerle dizilmiş, Kiril'e çevrildi).
- Arayüz kk/ky iken meal seçilmemişse o dilin meali gelir (`curMeal`). Kazakça 77:15 (basılı mealde yok) boş gösterilir.

## v11: Номын сан / Kütüphane (11.12.2026)
- Diyanet Dijital'in Moğolca yayınları (dijital.diyanet.gov.tr → Kitaplık → «Yabancı Dil ve Lehçeler»; `/Kitaplik/mogolca` sayfası sunucuda hata veriyor):
  Moğolca 7 kitap — İslam Nedir (6126), Niçin İnanıyorum (6127), Moğolca Meal (4167), çocuk dizisi Dinimi/Dualarımı/Kitabımı/Peygamberimi Öğreniyorum (550–553).
- Veri `content.js` → `BOOKS`, metinler `BK_T` (5 dil). Moğolca adlar Diyanet kapak görsellerinden.
- Kapaklar: Diyanet Dijital'in kapak görselleri → `assets/books/<id>.webp` (360px); build `site/icons/books/`e kopyalar, önizlemede `INL.covers` (base64).
- Ana sayfanın altında kapaklı raf (`homeShelf`); kapağa tıklayınca kitap doğrudan site içi okuyucuda açılır.
- **Sayfalar sitede (kullanıcı isteği, 11.12.2026: «direk ekle koy»)**: `books/<id>/NNN.webp` — Diyanet PDF'lerinden PyMuPDF ile 900px, WebP q62
  (betik scratchpad'de; depoda değil). `BOOKS[].n` sayfa sayısı, `.ar` yükseklik/genişlik. build `books/`ı `site/books/`a kopyalar.
- Okuyucu: ekran `bread`, adres `#b-<id>-<sayfa>` (sayfa çevirme geçmişe eklenmez). Ok tuşları/Boşluk, kenar okları, kaydırma çubuğu,
  telefonda parmakla kaydırma (yakınlaştırılmışken çevirmez). Geniş yatay ekranda çift sayfa (1 tek, sonra 2–3, 4–5…; ⧉ ile kapatılır, LS `bkdbl`).
  Büyüt: sayfa genişliğine göre dikey kaydırma (telefonda %180). Kaldığı sayfa LS `bkpos` («Үргэлжлүүлэх · N»). Kartta Унших + PDF (Diyanet sayfası düğmesi kullanıcı isteğiyle kaldırıldı).
  Service worker sayfaları `ak-books` önbelleğinde tutar (sürüm değişince silinmez; okunan sayfalar çevrimdışı açılır). Önizlemede (INL) sayfa yok → Diyanet PDF'i.
- **Kazakça (5) ve Kırgızca (10) kitaplar da eklendi** (kullanıcı isteği): `BOOKS[].lg` ('mn' varsayılan, 'kk', 'ky'), yerel ad `nm` (kapaktan).
  Kütüphane dile göre ayrılır (kullanıcı isteği): üstte dil sekmeleri, aynı anda tek dilin kitapları (`bkCur`; seçim LS `bklg`, yoksa arayüz dili kk/ky, yoksa Moğolca); ana sayfa rafı seçili dilin ilk 7 kitabı.
  Yıl/ISBN yalnız kitapta açıkça okunanlar (538'in Diyanet'teki ISBN'i eksik → yok). Toplam 22 kitap, ~4000 sayfa; site ~475 MB (Pages sınırı 1 GB).

## v12: Diyanet hafızları, kelime takibi, Elif-Ba sesleri (11.12.2026) — kullanıcı Diyanet'ten izin aldığını bildirdi
- kuran.diyanet.gov.tr (yeni portal, React). **API (`/api/v2/…`: sayfa metni, fontlar, hafız listesi) AES ile şifreli → çözülmüyor**;
  Diyanet yazısı/sayfa düzeni/fontları ancak Diyanet'ten dosya olarak gelirse eklenir.
- Şifresiz olanlar: âyet sesleri `https://webdosya.diyanet.gov.tr/kuran/kuranikerim/Sound/{klasör}/{sure}_{âyet}.mp3` (Besmele `{sure}_0`),
  kelime zamanlaması `kuran.diyanet.gov.tr/wordTrack/{klasör}/sc/{sayfa}.xml` (`<a s a><t s=ms k=kelime>`), Elif-Ba sesleri `/elifba/data/sound/{part}/{chapter}/{lesson}/{ad}.mp3`.
- Hafızlar: Osman Şahin (`ar_osmanSahin`), Mehmet Çevik (`ar_mehmetcevik`), Abdullah el-Cüheynî (`ar_cuheyni`) → `RECITERS` sonunda, `r[6]`=klasör;
  seçicide Kral Fahd hafızlarından sonra. Ses kullanıcının tarayıcısından doğrudan Diyanet'ten çalınır (`ayURL`, `bismURL`).
- Kelime takibi: `data/wt/<klasör>.json` (âyet indeksi → kelime başlangıç ms) varsa `wordSync` o an okunan kelimeye `.qwp` koyar.
  Mushaf sayfasında `.qw[data-i][data-w]`, akan metinde `.qwf[data-i][data-w]` (QCF kelimeleri; âyet önceki sayfada başladıysa sayım oradan sürer).
  Amiri vb. düz metin görünümünde kelime vurgusu yok.
- Diyanet sunucusu çok istekte 403 veriyor (WAF); indirme yavaş ve aralıklı yapılır, engel aşılmaya çalışılmaz.

## v13: Diyanet Elif-Ba birebir + kelime takibi yedeği (11.12.2026) — kullanıcı Diyanet'ten izin aldığını bildirdi
- `src/elifba.js` yeniden yazıldı (v8 modülü silindi; content.js'teki eski `ELIFBA`/`ELF_T` artık kullanılmıyor). Veri `data/elifba.json`
  = Diyanet portalının Elif-Ba ders tanımları (91 ders: Ön Söz/Giriş, Elif-Ba 13 bölüm, Tecvid 17 bölüm, Ekler; 73 ders PDF'i).
- Metinler ve anlatım sesleri Diyanet'in Türkçesi (çevrilmedi); çerçeve yazıları 5 dilde (`EB_T`). Ders: başlık sesi, açıklama + hoparlör,
  gruplar (ince/kalın başlıkları, «Ritmik Usulle Oku» = satır `ritmikSound`), harf kutuları (`{}` kırmızı), gri satırlar, âyet grupları,
  «Sırayla Oku», altta büyük harf paneli (önceki/sonraki Arapça yönünde, oynat, ilerleme, n/N), önceki/sonraki ders, ders PDF'i (Diyanet).
- Sesler/resimler kullanıcının tarayıcısından doğrudan `kuran.diyanet.gov.tr/elifba/data/sound|img/…` (`EBD`); siteye indirilmedi (sunucu 403).
  build.py `elifba/` klasörü varsa kopyalar (ileride yerel kopya için). İlerleme LS `elf2`, konum `elfpos2`.
- Kelime takibi: `data/wt/<klasör>.json` yoksa tarayıcı okunan sayfanın `kuran.diyanet.gov.tr/wordTrack/<klasör>/sc/<sayfa>.xml`'ini alır (`wtPage`).
  Diyanet CORS izni vermezse kelime vurgusu olmaz (âyet vurgusu sürer). Sahte sesle test edildi: 2:1→2:2 kelime kelime ilerliyor.

## Sade görünüm (18.12.2026, kullanıcı isteği)
- Sitenin görünen yüzünde (kütüphane girişi, kitap kartı, Elif-Ba notu, ses hata uyarısı) Diyanet/Türkiye geçmez.
  Kaynak ve telif bilgisi yalnız Hakkında → «Эх сурвалж» ve künye bölümünde kalır (kaldırılmadı).
- **Kitaplar temizlendi (18.12.2026, kullanıcı: «Telif sorun değil kitap bize ait onaylı»)**: kapaklardan (sayfa + `assets/books`) Diyanet logosu/yayıncı yazısı,
  iç kapak yayıncı satırları, çocuk kitaplarında künye sütunu ve önsöz imzası, arka kapak yayıncı yazısı/barkodu silindi (OpenCV inpaint/dolgu; betikler scratchpad'de).
  Künye sayfaları çıkarıldı, sonraki sayfalar yeniden numaralandı, `BOOKS[].n` güncellendi (535,536,537,538,539,540,542,544,4048,4133,4137,4167,4180,6126,6127).
  Dokunulmayan: kaynakçalar, önsöz paragraflarındaki anmalar, metin içindeki yer adları. Kart ve okuyucudaki PDF düğmesi (orijinal Diyanet PDF'i) ve ISBN kaldırıldı.
  SW kitap önbelleği `ak-books2` (eski sayfalar silinsin diye).

## Diyanet/Türkiye izleri tamamen kaldırıldı (18.12.2026, kullanıcı: «Hepsini kaldır tek hoca adları kalsın»)
- Arayüz dili `tr` çıkarıldı (`LANGS`, `T.tr` silindi; kayıtlı `lang:'tr'` → `mn`). content.js'teki `L3(mn,tr,en)` Türkçe argümanları kod içi anahtar olarak duruyor (ekranda görünmez).
- Hakkında: `KUNYE` ve `EXTRA_MEALS[].kunye`, meal-kk/ky.json `kunye`, `srcList`'teki meal satırları silindi. Meal kaynağı sitede yazmıyor.
- Elif-Ba: v13 (Diyanet kopyası, `data/elifba.json`) kaldırıldı; **v8 kendi Elif-Ba'mız geri geldi** (`src/elifba.js` = eb4309f sürümü). Diyanet wordTrack yedeği (`wtPage`) silindi.
- Kitaplar: kaynakça sayfaları da çıkarıldı (4048, 4133, 4137, 4180); önsöz, dipnot ve kaynakçalardaki Diyanet/yayınevi ifadeleri, Diyanet URL'leri ve
  yayın yeri (Анкара/Стамбул + yıl) PDF kelime konumlarından kelime kelime silindi (~70 sayfa). Tarihî/coğrafi anmalar (ör. «Стамбулда каза болгон», ülke listelerinde Түркия) bilerek bırakıldı.
  BOOKS'tan `tr`, `isbn`, `pdf`, `slug`, `mb` alanları ve `DD` (dijital.diyanet.gov.tr) silindi; önizlemede sayfa yoksa kitap açılmaz.
- Yayına açıklama gitmez: build.py `tools_strip.py` ile JS/CSS/HTML açıklamalarını siler (kaynakta kalır). netlify.toml/vercel.json artık site/'a kopyalanmıyor.
- Kalan tek dış iz: Türk hafızların sesleri webdosya.diyanet.gov.tr'den çalınır (`DIB_SND`; tarayıcı ağ sekmesinde görünür). Hafız adları kullanıcı isteğiyle kalır.
- Depo GitHub'da herkese açık; notlar/geçmiş orada görünür → gizli yapmak kullanıcının adımı.

## Cloudflare Pages + arama motorları (18.12.2026, kullanıcı: «Cloudflare olsun, arama motorları kısmını sen yap»)
- Yayın: `.github/workflows/cloudflare.yml` (Codex ekledi; wrangler `pages deploy site`, proje `ariun-kuran`, derleme `env -u GITHUB_ACTIONS SITE_URL=https://kuransudar.com`).
  GitHub secrets `CLOUDFLARE_API_TOKEN` + `CLOUDFLARE_ACCOUNT_ID` yoksa yayın adımları atlanır (`HAS_CF`). Alan adı Cloudflare panelinde Pages → Custom domains'ten bağlanır.
- Alan adı: **kuransudar.com** (kullanıcı seçti 18.12.2026; «Куран судар» = Moğolca mealin başlığındaki ve metnindeki en yaygın ad). Cloudflare Registrar'dan (~11,17 $/yıl).
  Arama: başlık «Куран Судар — Ариун Куран монгол хэлээр», açıklamada «Коран» yazımı ve «Quran in Mongolian»; JSON-LD alternateName; ana sayfa <noscript> içinde 114 sure bağlantısı;
  sure sayfası başlığı «N. Ad суре — Куран монгол хэлээр | Куран Судар».
  Sure sayfalarında ses (18.12.2026): altta yapışkan çubuk «Сонсох» + hafız seçici (15 hafız, uygulamadaki sırayla; seçim `qk_set.rec` ile uygulamayla ortak),
  her âyet kartında ▶; Besmele (1 ve 9 hariç) sonra âyet âyet ilerler, okunan kart altın çerçeve + ekrana kaydırılır; kilit ekranı kontrolleri (MediaSession).
  Kod `tools_seo.py` → `P_JS` → `site/s/p.js`; hafızlar build.py'de content.js RECITERS'tan okunur. Âyet no bağlantısı uygulamada o âyeti açar. BreadcrumbList JSON-LD.
  Google Search Console: alan adı mülkü DNS TXT (google-site-verification) ile doğrulandı (18.12.2026).
  `SITE_URL`=https://kuransudar.com (tools_seo.py varsayılanı + cloudflare.yml).
  Alan adı alındı (18.12.2026, NS Cloudflare). İş akışının son adımı API ile kuransudar.com + www'yi Pages projesine bağlar ve CNAME (proxied) açar;
  anahtar izinleri: Account·Cloudflare Pages·Edit, Zone·Zone·Read, Zone·DNS·Edit.
- Cloudflare Pages ayarı (kullanıcı kurar): proje adı `ariun-kuran`, derleme komutu `python3 build.py`, çıktı klasörü `site`, ortam değişkeni `PYTHON_VERSION=3.12`.
  Proje adı farklı olursa veya alan adı alınınca `SITE_URL` ortam değişkeni (ya da `tools_seo.py` varsayılanı) değiştirilir.
- build.py: `GITHUB_ACTIONS` varsa (GitHub Pages kopyası) eskisi gibi `robots: Disallow` + `noindex`; yoksa (Cloudflare/yerel) `tools_seo.build`:
  `s/<n>/index.html` (114 sure: Arapça + Moğolca meal, yalnız quran.json/meals.json; birleşik âyette «↑ s:a–b»), `s/index.html` liste, `sitemap.xml`,
  `robots.txt` (Allow + Sitemap), ana sayfada canonical + og etiketleri. + JSON-LD WebSite; `<noscript>` içinde `s/` bağlantısı.
- Yardım/Hakkında'da «Нууцлал» (gizlilik) kartı 4 dilde (`priv`, `privL`; kk/ky i18n). `_headers`: books/mushaf/icons/s önbellek süreleri, nosniff, no-referrer.
- Temiz kopyadan `python3 -S build.py` ile denendi: ek paket gerekmez; 5.756 dosya (Cloudflare sınırı 20.000, dosya başına 25 MiB). Paylaşım görseli `assets/og.jpg` (1200×630). Sure sayfalarında bağlantılar göreli; «Унших» → `../../#a-<s>-1`.

## Osmanlı hattı mushaf (19.12.2026; kullanıcı izin aldığını bildirdi, PDF'i kendisi verdi)
- Kaynak: kullanıcının yüklediği rahle boy mushaf PDF'i (InDesign, vektör, 616 sayfa; PDF depoya konmaz). Ayarlar → «Мусхаф»: Мадина / «Осман хэв маяг»
  (en Ottoman style; kk Осман үлгісі; ky Осмон үлгүсү). Sitede Diyanet/Türkiye adı geçmez; kapak (PDF s.0), dualar (606–614) ve künye (615) alınmadı.
- Sayfalar `mushaf/tr/NNN.webp` (NNN = PDF sayfa indeksi 1–605, 1200px, WebP q68, ~68 MB). Uygulama sayfa no: açılış çifti (PDF 1 Fâtiha + 2 Bakara başı) = sayfa 1,
  PDF k (k≥3) = sayfa k−1 → basılı numarayla aynı, 1–604. Sayfa 1 iki resim yan yana (telefonda alt alta).
- `data/trm.json`: `p` (âyet indeksi → sayfa), `ar` (yükseklik/genişlik), `pg[NNN]` = `a:[[âyet, [[x0,y0,x1,y1]%…]]…]`, `b:[[sure, x0,y0,x1,y1]]` (Besmele satırı).
  Üretim (scratchpad `tm/seq.py`, `seg.py`): âyet durakları PDF'te 86 öğeli vektör gül (tam 6236 adet); okuma sırasına dizilip içlerindeki rakam çizimleri
  beklenen âyet no ile karşılaştırıldı — 6236/6236 hane sayısı tutuyor, 13 rakam şekli her biri tek rakama denk (çelişki 0). Satır ızgarası 93+42.857k pt (15 satır),
  açılış sayfalarında 36 pt; sure başlığı = 70–90 pt yükseklikte renkli dolgu (2 satır); Besmele başlıktan sonraki satır (9. sure hariç). Her satır tam kaplanıyor (boşluk/çakışma yok;
  s.452 son satırı tek satırlık başlık, âyet yok). Âyet bölgesi = önceki duraktan bu durağa (durak dahil).
- Kod: `isTR()`, `loadTRM`, `applyMus` (P/PFIRST seçili mushafa göre; `PMED` Medine), `trPage/trImg` (resim + `.ts[data-i]` alanları, `.tb` Besmele), `trBism`, `setMus`.
  `.ts` mevcut `data-i` tıklama/seçim/`.pl` çalan âyet mantığını kullanır; fare üstünde tüm âyet `.hv`. Çift sayfa kapalı (`isDbl` tr'de false). Telefonda (≤700px) kenarlar kırpılır.
  Mushaf değişince sayfa numaralı kayıtlar ayrı tutulur: `SV.p`↔`SV.px`, LS `read`↔`readx`, `BM.p=P[BM.i]`, sayfa aynı âyete çevrilir. Önizlemede (INL) seçenek yok.
- Kelime kelime vurgu yok (PDF metni özel glif kodlu; Medine kelime sırasıyla eşleme yapılmadı).
- **18.12.2026: Osmanlı hattı varsayılan** (kullanıcı «Hala eski yazı var»). `S.mus` hiç seçilmemişse açılışta 'tr' olur; eski kullanıcının sayfa numaralı
  kayıtları setMus'taki takasla çevrilir (`last` âyet üzerinden: Medine 300 → 299). trm.json yüklenemezse seçim silinmez, o oturum Medine gösterir.
  Sayfa altında tek dokunuşla geçiş çipi (`musT`). Sayfa altı çipleri: telefonda 2 sütun ızgara, üstte çizgili sayfa bilgisi (`.pinf`); üst çubuk seçicileri yuvarlak, oklu.

## Kelime takibi + YouTube/sosyal (18.12.2026, kullanıcı isteği)
- Kelime zamanlaması `data/wt/<edition>.json` (6236 uzunluk; âyet başına kelime başlangıç ms veya null): quran.com API v4
  `recitations/{id}/by_chapter/{s}?fields=segments` (curl; urllib 403). Yalnız ses dosyası quran.com'unkiyle aynı çıkan 5 hafız (`WTREC`):
  Afâsî, Minşâvî, Abdulbâsit murattal, Sudeys, Şâtırî (40 rastgele âyette dosya boyu birebir). Husarî ve Şureym farklı → yok.
  QCF kelime sayısı tutmayan 10:1, 13:1, 37:130, 50:34 null. Betik scratchpad `wt/dl.py`.
- Osmanlı mushafta kelime alanları `trm.json` `pg[].w` (5424 âyet): kelime sayısı Medine ile eşit VE her kelimenin genişlik/harf payı oranı 0,4–2,6.
  Kalan âyetlerde yalnız âyet vurgusu. `.tw[data-i][data-w]`; çalan âyet `.ts.pl` altın dolgu + alt çizgi, okunan kelime turuncu çerçeve.
- YouTube/Facebook/Instagram: `content.js` → `SOC`, `YTV` (sure → video id; 1–99 var, 100–114 yok; yeni video yüklenince elle eklenir).
  Ana sayfada video kartı + sosyal düğmeler, Yardım'da «Биднийг дагаарай», sure başında ve sayfa altında «Видео» çipi → `ytModal` (youtube-nocookie;
  açılınca okuma durur; kapanınca `killYT` iframe'i siler). Sure sayfalarında (`tools_seo`) tıklayınca yüklenen video kutusu (`.ytf`), altbilgide sosyal bağlantılar,
  JSON-LD `sameAs`. Gizlilik listesine YouTube satırı. Kanalda yinelenen yüklemeler: 87, 90, 93 (×3), 95, 96 (ilk geçen kullanıldı).
- Sure sayfası düzeltmesi: «Аудио тоглуулж чадсангүй» uyarısı CSS önceliği yüzünden hep görünüyordu (`#bar #er`).

## Ayet görseli + ezber modu (18.12.2026, kullanıcı isteği)
- Ayet görseli (`ayImg`, `drawImg`, `imgSave`): âyet menüsünde «Зураг», çoklu seçimde de (en çok 12 âyet, yalnız ilk surenin âyetleri).
  Canvas 1080 geniş; boy 1:1 / 4:5 / 9:16; renk navy/paper/green (`IMGST`, seçim LS `imgo`). Arapça Amiri Quran + ﴿no﴾, altında seçili meal (`mealTxt`,
  aynı birleşik metin bir kez), altta «Куран Судар · kuransudar.com». Yazı boyu sığana kadar küçülür/büyür. Paylaş: `navigator.share` dosya, yoksa PNG indirir.
- Ezber modu (`S.hifz`, body `.hz`): okuma ekranında Arapça bulanık (Medine `.qw`/`.ay`/`.it .ar`); Osmanlı mushafta `.ts` alanları parşömen rengiyle örtülür.
  Dokununca âyet açılır (`REV`, `.rv`), açık âyete dokununca normal menü. Üstte `.hzb` çubuğu: Бүгдийг нээх / Дахин нуух (`hzIds` = sayfadaki âyetler), Хаах.
  Aç/kapa: sayfa altı çipi ve «…» menüsü (`hzT`). Osmanlı mushafta âyete dokununca artık menü açılıyor (`.ts` tıklama listesine eklendi).

## Ana sayfa yenilendi (18.12.2026, kullanıcı: «Ana sayfayı da güzelleştir»)
- Hero üstünde «КУРАН СУДАР» başlık çizgisi (`.eyb`). Altında sol sütun (`.col`): «kaldığın yer» kartı (`.ccard`: sure no yuvarlağı, ad, sayfa/cüz, Arapça ad,
  hatim çubuğu, Унших) + video/sosyal kartı; sağda günün âyeti (`.votd`: başlık çizgisi, ortalı Arapça + meal, Сонсох / Зураг / Хуваалцах).
  Telefonda tek sütun, sıra: kaldığın yer → günün âyeti → video. Popüler sureler kompakt kartlar (`.qgrid .qs`, 4/2 sütun) + «Сурегийн жагсаалт ›».
- **Ana sayfada Osmanlı hattı** (18.12.2026, kullanıcı: «Ana ekrandaki Arapça eski»): `isTR()` iken hero Besmele `mushaf/tr/bsm.webp`, sure adları
  (devam kartı `.ccar`, popüler sure kartları `.qs .qa`) `mushaf/tr/sn/<s>.webp` — beyaz RGBA, alfa = mürekkep, CSS mask + currentColor (`snA`, `bsmA`, `.sni`, `.bsi`).
  Oranlar `trm.json` → `sn` (114 genişlik/yükseklik), `bsm`. Günün âyeti sayfa resminden satır satır kırpılır (`trCrop`, `.trc`; satır tam genişliği ≈69,2%).
  Medine seçiliyse veya önizlemede eski Amiri metni. Sure adları PDF'teki kartuşlardan çıkarıldı (scratchpad `hm/names13.py`, `txtonly.py`:
  yalnız metin çizimi × görünürlük maskesi; kartuş altındaki gizli metin atılır), Besmele PDF s.50'den.

## Ses ve izinler (10.11.2026)
- Kural: yalnızca kullanım izni açıkça yazılı kayıtlar. Dayanak: alquran.cloud şartları §IV (son güncelleme 14.06.2026):
  kayıtlar hafızlar/vârislerince ücretsiz, ticari olmayan yeniden dağıtım için lisanslı; akış/gömme/indirme serbest.
- Adres: `https://cdn.islamic.network/quran/audio/{bitrate}/{edition}/{global ayet no}.mp3` (`ayURL`, `RECITERS[i][4]`=bitrate).
- Kalan 12: Huzeyfî, Eyyûb, Ahdar (Kompleks'in Hafs listesinde; listede önce; varsayılan Huzeyfî), Basfar, Afâsî,
  Abdulbâsit murattal, Minşâvî, Husarî, Şureym, Sudeys, Muaykılî, Şâtırî.
- Çıkarılan (yalnız everyayah.com'da; sitede lisans metni yok): Abdulbâsit mücevved, Husarî muallim, Gâmidî, Devserî.
  Cuhenî eklenmedi (aynı sebep; everyayah klasörü `Abdullaah_3awwaad_Al-Juhaynee_128kbps`).
- Kompleks'in ses sayfası (arşiv 09.09.2025, kullanıcı yapıştırdı) — Hafs: Huzeyfî, Muaykılî, Eyyûb, Hâlid el-Muhennâ, Ahdar;
  Şu'be ve Kālûn: Huzeyfî; Sûsî: Osman es-Sıddîkī; Dûrî: Cuhenî. Basfar listede YOK. Cuhenî'nin Kompleks kaydı Dûrî
  rivayeti (Hafs metniyle kullanılamaz). CDN'deki Muaykılî dosyasının Kompleks kaydı olduğu teyitsiz; Muhennâ ayet ayet yok.
- DOĞRULANAMADI: qurancomplex.gov.sa yenilendi (deneme yayını, "Sesli tilavetler — yakında"); eski izin sayfası 404,
  audio.qurancomplex.gov.sa kapalı. Kompleks'in "uygulama/yayın/web sitelerinde ücretsiz genel kullanım" ifadesi yalnız
  arama sonucu özetinde görüldü. Kesinlik için info@qurancomplex.gov.sa'ya yazılabilir.
- Eski kayıtlı tercihler `REC_OLD` ile yeni kimliklere çevrilir.

## Alınan kararlar
- Tefsir yok; Moğolca tefsir bulunmadığı için bilerek atlandı.
- Meal sadece PDF'ten; Claude meal metni yazmaz/çevirmez. Başka meal yok.
- Arapça metin Medine mushafı (Kral Fahd Kompleksi, Hafs). Sayfa bölümleri de Medine mushafına göre.
- Fihrist ve Mukaddime metinleri Claude'un yazdığı içerik; Diyanet'in metinleri değil.

## Kalan işler (kullanıcı adımı / dış veri gerekenler)
- [ ] **Yayın izni**: Moğolca meal © Diyanet İşleri Başkanlığı — Dini Yayınlar GM, Yabancı Dil ve Lehçelerde Yayınlar Daire Bşk.
- [x] **Yayına alma**: GitHub Pages — https://anafartaa.github.io/ariun-kuran/ (Anafartaa/ariun-kuran, `main`'e push → otomatik yayın).
- [ ] `CONTACT_EMAIL` (src/content.js).
- [x] **Osmanlı hattı mushaf**: kullanıcının verdiği PDF'ten eklendi (19.12.2026) — aşağıda «Osmanlı hattı mushaf».
- [ ] Moğolca meal sesi, kelime takibi, Elifba sesleri: ses kaydı/zamanlama verisi yok.
- [x] Kütüphane: Diyanet'in Moğolca kitaplarına bağlantılı «Номын сан» (v11). Aşr-ı Şerif, Mukabele videoları: içerik Diyanet'e ait.
- [ ] Tefsir: bilerek yok.

## Yapı
- `src/template.html`, `src/style.css`: HTML ve stiller
- `src/app.js`: uygulama mantığı (veriyi `data/*.json`'dan yükler; önizlemede `window.__INLINE__`)
- `src/content.js`: Fihrist, Elifba, Mukaddime, künye, hafızlar, klavye, `CONTACT_EMAIL`
- `src/sw.js`: service worker
- `data/quran.json` (t,c,r,p,j,sj,an,o=nüzul,en=İng. adlar), `data/meals.json` (arr, bism, merged)
- `mushaf/fonts/` (604 QCF sayfa fontu + QCF_BSML), `mushaf/pages/NNN.json` (satır → [ayet indeksi, glif])
- `build.py` → `site/` + `preview/index.html`

## Мөргөлийн цаг / namaz vakitleri (19.12.2026, kullanıcı: «diyanetten Moğolistan ve illeri için ezan vakitleri»)
- Kaynak: namazvakitleri.diyanet.gov.tr, ülke 60 (MOGOLISTAN), 67 yer. Sayfada o yılın tamamı + bugünden 30 gün. Sitede kaynak adı geçmez.
- `tools_vakit.py` → `data/vakit/<id>.json` ({d0, t: günlük 24 hane HHMM×6, h: "gün.ay.yıl" hicri}) + `index.json` (ad mn/en, aymag, enlem/boylam, tz).
  Yalnız doğrulanan 35 yer: vakitlerden çıkan güneş doğuş/öğle/batış gerçek koordinatla ≤0,2 dk tutuyor (temkin −7/+5/+7 dk, scratchpad `nvs/geo.py`).
  Atılanlar: adı belirsiz Bayan-Ölgii köyleri, kopyalar, yanlış saat dilimli kayıtlar (Beleu, Jirgalant, Uliast… UTC+8 verilmiş).
  Saat dilimi tzdata'ya göre (Asia/Hovd = Bayan-Ölgii, Hovd, Uvs → +7; gerisi +8). Diyanet Altay'ı (Govi-Altay) +7 vermiş → +60 dk ile +8. Vakit değerleri değiştirilmez.
  Diyanet'in kıble açısı kullanılmadı (Öndörhaan'da yanlış; diğerleri büyük daire hesabından ~4° farklı).
- Yenileme: `.github/workflows/vakit.yml` her pazartesi; değişiklik varsa commit + `gh workflow run cloudflare.yml` (GITHUB_TOKEN push'u başka iş akışını tetiklemez).
  Ocakta yıllık sekme yeni yılın tamamını verir. Veri biterse ekran «мэдээлэл алга» yazar.
- Uygulama: ekran `vakit` (nav ⏰), `renderVakit`, ana sayfa kartı `#hvk` (`homeVk`), seçim LS `vkid` (vars. Ulaanbaatar), «Ойрын байршил» (geolocation → en yakın yer, km).
  Saat yerin kendi diliminde hesaplanır (`vkNow(tz)`), cihazın saat diliminden bağımsız. Geri sayım her saniye; vakit geçince yeniden çizilir.
  Adlar: Фажр/Нар мандах/Зухр/Аср/Магриб/Иша (kk Таң…Құптан, ky Багымдат…Куптан); meal'deki «уншлага мөргөл», «Рамазан» yazımlarına uygun. Ezan bildirimi yok (mobil uygulamada yapılabilir).

## Mobil uygulama — Flutter (19.12.2026, kullanıcı: «Fluter ile mobil uygulamasını yap her özellik olsun birebir»)
- Klasör `app/` (Flutter 3.50, Dart 3.14; Material ayrı paket `material_ui`). Kod `app/lib/`: g.dart (veri, ayar, LS, i18n), state.dart (ekran/geçmiş/seçim),
  player.dart (just_audio + just_audio_background; hafızlar, kelime takibi), qcf.dart, read.dart (Osmanlı sayfa resmi + âyet alanları, Medine QCF sayfa, akan metin, meal),
  sheets.dart (âyet menüsü, ayarlar, kopyala/dışa aktar, yedek, âyet görseli, video), shell.dart (üst çubuk, yan menü, oynatıcı), home/lists/misc/elifba/vakit.dart.
  Adlar sitedeki app.js ile aynı (S, SV, NOTES, BM, LAST, P, PAGE…); davranış site ile birebir hedeflendi.
- Varlıklar: `node app/tool/export.js` → `app/assets/data` (content.json = src/content.js + app.js T/NM/IC + i18n; quran/meals/trm/vakit/wt/qcf_pages) ve `assets/img`
  (depoda yok, .gitignore; iş akışı üretir). Yazı tipleri `assets/fonts` depoda.
- Büyük dosyalar siteden (`BASE`=https://kuransudar.com/): Osmanlı sayfaları `mushaf/tr/NNN.webp`, Medine QCF `mushaf/ttf/QCF_PNNN.ttf`
  (build.py woff2→ttf çevirir; fonttools gerekir, cloudflare.yml kurar), kitap sayfaları, `data/vakit` (yoksa uygulama içindeki kopya). Önbelleğe alınır.
- **Telefon düzeni (19.12.2026, kullanıcı: «mobile uyumlu olsun ana ekranda ezan vakitleri olsun kaldığı ayetten devam…»)**: genişlik <760'ta
  ana ekran `HomeView._phone`: üstte koyu vakit kartı (`HomeVk(hero:true)`: ad, yer, tarih+hicri, sıradaki vakit + geri sayım, 6 vakit), «Сүүлд уншсан айлдвар»
  kartı (`LASTA` = kaldığı âyet, LS `lasta`; âyete dokunma, çalan âyet, sayfa değişimi günceller; Arapça + meal, Үргэлжлүүлэн унших / ▶), 8 kısayol,
  günün âyeti, popüler sureler (yatay), video, kütüphane. Alt gezinme çubuğu (Нүүр/Куран/Мөргөл/Хайлт/Цэс; okurken sayfa çubuğu), okuma dışında sade üst çubuk.
  Yazılar `home.dart` → `_HT`/`hT` (4 dil).
- Namaz vakti bildirimi (flutter_local_notifications, 7 gün × 5 vakit, ayarlı yerin saat dilimi). Ekranda açık kalma okurken (wakelock).
- Siteden farklar: sesli arama yok; yedek geri yükleme yapıştırılan metinle; telefonda çift sayfa yok; görsel «indir» yerine paylaş.
- Android: compileSdk 37, desugaring, `com.kuransudar.app`, MainActivity = AudioServiceActivity. İmza `android/key.properties` + `upload.jks` (depoda yok);
  iş akışında GitHub secrets `ANDROID_KEYSTORE_B64` + `ANDROID_KEY_PASSWORD` (alias `kuransudar`) yoksa hata ayıklama anahtarı (güncellemeler üst üste kurulamaz).
- `.github/workflows/app.yml`: app/ değişince APK'lar (arm64/arm32/x86_64 + evrensel) → GitHub Releases «app» etiketi.
  iOS (19.12.2026, kullanıcı «Gerçek app yap»): paket kimliği `com.kuransudar.app`; her derlemede imzasız `kuran-sudar-ios.ipa` → Releases (Sideloadly/AltStore ile
  ücretsiz Apple ID'yle kurulur, 7 günde bir yenilenir). Secrets `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_B64` (App Store Connect API .p8, base64), `APPLE_TEAM_ID`
  girilince imzalı arşiv + TestFlight'a yükleme (`ios/ExportOptions.plist`, otomatik imza, `-allowProvisioningUpdates`). Önce App Store Connect'te uygulama kaydı (New App) gerekir.
  `ITSAppUsesNonExemptEncryption=false`.
- **Web sürümü kuransudar.com/app/** (19.12.2026, kullanıcı iPhone'dan kontrol etmek istedi): cloudflare.yml Flutter kurar, `flutter build web --release --base-href /app/ --dart-define=BASE=/`
  → `site/app`. noindex; `_headers` /app/* no-cache; site sw.js /app/'e karışmaz. iPhone: Safari → Paylaş → Ana Ekrana Ekle (bildirim yok).
- Test: `flutter build web --profile --base-href /app/ --dart-define=BASE=/`, `site/app` → `app/build/web` bağlantısı, Playwright (scratchpad `ft/steps.js`). Emülatör yok (KVM yok).
