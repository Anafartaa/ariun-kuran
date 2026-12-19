// Yardım, giriş (mukaddime), fihrist, kütüphane ve kitap okuyucu
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'g.dart';
import 'home.dart';
import 'lists.dart';
import 'player.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';

/// Metin içindeki Arapça parçaları Kur'an fontuyla (sitedeki arIn)
final AR_RUN = RegExp(
    '[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF](?:[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF\u200c\u200d ]*[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF])?');
TextSpan arIn(String s, TextStyle st) {
  final sp = <InlineSpan>[];
  int last = 0;
  for (final m in AR_RUN.allMatches(s)) {
    if (m.start > last) sp.add(TextSpan(text: s.substring(last, m.start)));
    sp.add(TextSpan(text: m[0], style: TextStyle(fontFamily: fAr, fontFamilyFallback: const [fSch], fontSize: (st.fontSize ?? 15) * 1.25, height: 1.2)));
    last = m.end;
  }
  if (last < s.length) sp.add(TextSpan(text: s.substring(last)));
  return TextSpan(style: st, children: sp);
}

Widget bullets(List<String> l, {double size = 13, Color? c}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final x in l)
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('•  ', style: ui(size, FontWeight.w400, c ?? pal.muted)),
            Expanded(child: Text(x, style: ui(size, FontWeight.w400, c ?? pal.muted))),
          ]),
        ),
    ]);

// ---------- yardım ----------
class HelpView extends StatelessWidget {
  HelpView({super.key});
  @override
  Widget build(BuildContext context) {
    final fq = tv('faqL') as List;
    final mail = (CT['CONTACT_EMAIL'] ?? '') as String;
    return pageWrap(context, [
      h2(t('help')),
      CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('about'), style: ui(16, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(t('aboutTx'), style: book(mFs).copyWith(height: 1.75)),
      ])),
      h3(t('follow2')),
      CardBox(child: SocRow()),
      h3(t('usage')),
      CardBox(child: bullets(tl('helpTx'), size: 14.5, c: pal.ink)),
      h3(t('faq')),
      CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: Column(children: [
            for (final q in fq)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(q[0], style: ui(15, FontWeight.w600)),
                childrenPadding: const EdgeInsets.only(bottom: 12),
                children: [Text(q[1], style: book(mFs).copyWith(height: 1.75))],
              ),
          ]),
        ),
      ),
      h3(t('readers')),
      CardBox(child: Column(children: [
        for (final r in RECITERS)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [Ic('head', size: 16, color: pal.gold), const SizedBox(width: 10), Expanded(child: Text(recLbl(r as List), style: ui(14.5)))]),
          ),
      ])),
      h3(t('meals')),
      CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(MEALS.isEmpty ? t('noMeal') : MEALS.map((m) => m.name).join(', '), style: book(mFs)),
        const SizedBox(height: 10),
        Btn(icon: 'sv', label: t('backup'), secondary: true, onTap: backupModal),
      ])),
      h3(t('src')),
      CardBox(child: bullets(tl('srcList'))),
      h3(t('priv')),
      CardBox(child: bullets(tl('privL'))),
      h3(t('contact')),
      CardBox(
        child: mail.isNotEmpty
            ? InkWell(onTap: () => openURL('mailto:$mail'), child: Text(mail, style: ui(15, FontWeight.w500, pal.pri)))
            : Text(t('contactNone'), style: ui(14, FontWeight.w400, pal.muted)),
      ),
      const SizedBox(height: 16),
      Align(alignment: Alignment.centerLeft, child: Btn(icon: 'trash', label: t('wipe'), bg: danger, fg: Colors.white, onTap: wipeModal)),
    ]);
  }
}

// ---------- mukaddime ----------
Widget signsList() {
  final sg = CT['SIGNS'] as List;
  return Column(children: [
    for (final s in sg)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: pal.paper2, borderRadius: BorderRadius.circular(10)),
            child: Text(s[0] == '۩' || s[0] == '۞' ? s[0] : '\u00A0${s[0]}',
                textDirection: TextDirection.rtl, style: TextStyle(fontFamily: fAr, fontSize: 26, height: 1.6, color: danger)),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(L(s[1]), style: ui(14.5))),
        ]),
      ),
  ]);
}

class IntroView extends StatelessWidget {
  IntroView({super.key});
  @override
  Widget build(BuildContext context) {
    final it = CT['INTRO'] as Map;
    final tx = (it[lang] ?? it['mn']) as List;
    return pageWrap(context, [
      h2(t('intro')),
      CardBox(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(BISM, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: ar(34, pal.pri, 2.2)),
        for (final p in tx) ...[
          Padding(padding: const EdgeInsets.fromLTRB(0, 16, 0, 6), child: Text(p[0], style: disp(21))),
          Text.rich(arIn(p[1], book(mFs).copyWith(height: 1.75))),
        ],
      ])),
      h3(L({'mn': 'Мусхаф дахь тэмдгүүд', 'tr': 'Mushaftaki işaretler', 'en': 'Signs in the mushaf', 'kk': 'Мұсхафтағы белгілер', 'ky': 'Мусхафтагы белгилер'})),
      CardBox(child: signsList()),
      h3(t('src')),
      CardBox(child: bullets(tl('srcList'))),
      h3(t('priv')),
      CardBox(child: bullets(tl('privL'))),
    ]);
  }
}

// ---------- fihrist ----------
List<int> refIdx(String spec) {
  final out = <int>[];
  for (final part in spec.split(',')) {
    final m = RegExp(r'^(\d+):(\d+)(?:-(\d+))?$').firstMatch(part.trim());
    if (m == null) continue;
    final s = int.parse(m[1]!), a = int.parse(m[2]!), b = m[3] != null ? int.parse(m[3]!) : a;
    for (int x = a; x <= (b < C[s - 1] ? b : C[s - 1]); x++) {
      out.add(gi(s, x));
    }
  }
  return out;
}

String refLabel(String spec) => spec.split(',').map((p) {
      final m = RegExp(r'^(\d+):(.*)$').firstMatch(p);
      return m != null ? '${sn(int.parse(m[1]!))} $p' : p;
    }).join(' · ');

String tName(List tp) {
  if (lang == 'kk' || lang == 'ky') {
    final m = ((CT['I18X'] as Map)[lang]?['topics'] as Map?);
    return (m?[tp[1]] ?? tp[2]) as String;
  }
  return tp[lang == 'en' ? 2 : 0];
}

class TopicsView extends StatefulWidget {
  TopicsView({super.key});
  @override
  State<TopicsView> createState() => _TopicsViewState();
}

class _TopicsViewState extends State<TopicsView> {
  late final tc = TextEditingController(text: SF['tq'] ?? '');
  @override
  Widget build(BuildContext context) {
    final TOPICS = CT['TOPICS'] as List;
    if (TOPIC == null) {
      final q = nLat(SF['tq'] ?? '');
      final kids = <Widget>[];
      for (int ci = 0; ci < TOPICS.length; ci++) {
        final cat = TOPICS[ci];
        final items = <List>[];
        final tl0 = cat['t'] as List;
        for (int k = 0; k < tl0.length; k++) {
          final tp = tl0[k] as List;
          if (q.isEmpty || nLat('${tp[0]} ${tp[1]} ${tp[2]} ${tName(tp)}').contains(q)) items.add([tp, k]);
        }
        if (items.isEmpty) continue;
        kids.add(Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 10),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: L(cat['c']), style: disp(23)),
            TextSpan(text: '  (${items.length})', style: ui(14, FontWeight.w400, pal.muted)),
          ])),
        ));
        kids.add(grid(context, [
          for (final x in items)
            CardBox(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              onTap: () => subNav(() => TOPIC = [ci, x[1]]),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tName(x[0]), style: ui(15, FontWeight.w600)),
                    Text('${refIdx(x[0][3]).length} ${t('ayahs')}', style: ui(12.5, FontWeight.w400, pal.muted)),
                  ]),
                ),
                Ic('cr', size: 16, color: pal.muted),
              ]),
            ),
        ]));
      }
      return pageWrap(context, [
        h2(t('topics')),
        TextField(
          controller: tc,
          onChanged: (v) => setState(() => SF['tq'] = v),
          decoration: InputDecoration(
            hintText: '${t('search')}…', isDense: true, filled: true, fillColor: pal.card,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: pal.line)),
          ),
        ),
        if (kids.isEmpty) emptyBox(t('noRes')) else ...kids,
      ]);
    }
    final ci = TOPIC![0], k = TOPIC![1];
    final tp = (TOPICS[ci]['t'] as List)[k] as List;
    final ids = refIdx(tp[3]);
    return pageWrap(context, [
      Align(alignment: Alignment.centerLeft, child: Chip2(icon: 'cl', label: t('back'), onTap: () => subNav(() => TOPIC = null))),
      const SizedBox(height: 12),
      Text(L(TOPICS[ci]['c']), style: ui(13, FontWeight.w400, pal.muted)),
      Text(tName(tp), style: disp(34)),
      const SizedBox(height: 6),
      Text(refLabel(tp[3]), style: ui(14, FontWeight.w400, pal.muted)),
      const SizedBox(height: 12),
      Align(alignment: Alignment.centerLeft, child: Btn(icon: 'play', label: t('play'), secondary: true, onTap: () => PL.playQueue(ids))),
      const SizedBox(height: 12),
      for (final i in ids) Padding(padding: const EdgeInsets.only(bottom: 10), child: ResItem(i)),
    ]);
  }
}

// ---------- kütüphane ----------
List<dynamic> get BOOKS => CT['BOOKS'] as List;
String bkT(String k) => L((CT['BK_T'] as Map)[k]);
String bkTitle(Map b) => (b['nm'] ?? b['mn'] ?? b['en'] ?? '') as String;
String bkLang(Map b) => (b['lg'] ?? 'mn') as String;
String? BKLG;
bool _bkInit = false;
String bkCur() {
  if (!_bkInit) {
    BKLG = LS.get('bklg', null) as String?;
    _bkInit = true;
  }
  return ['mn', 'kk', 'ky'].contains(BKLG) ? BKLG! : (lang == 'kk' || lang == 'ky' ? lang : 'mn');
}

List<String> bkLangs() {
  final f = lang == 'kk' || lang == 'ky' ? lang : 'mn';
  return [f, ...['mn', 'kk', 'ky'].where((x) => x != f)];
}

String bkSub(Map b) {
  final o = lang == 'mn' && bkLang(b) == 'mn' ? '' : (b['en'] ?? '') as String;
  return o.isNotEmpty && o != bkTitle(b) ? o : '';
}

String bkMeta(Map b) => [if (b['yr'] != null) '${b['yr']}', if ((b['n'] ?? b['pg']) != null) '${b['n'] ?? b['pg']} ${bkT('pg')}'].join(' · ');
bool bkHas(Map b) => b['n'] != null && b['n'] != 0;
Map<String, dynamic> get BKPOS => Map<String, dynamic>.from(LS.get('bkpos', {}) as Map);
String bkSrc(Map b, int p) => '${BASE}books/${b['id']}/${p.toString().padLeft(3, '0')}.webp';

void openBook(int id, [int? p]) {
  final b = BOOKS.firstWhere((x) => x['id'] == id, orElse: () => null);
  if (b == null || !bkHas(b)) return;
  BKR['id'] = id;
  BKR['p'] = (p ?? (BKPOS['$id'] as num?)?.toInt() ?? 1).clamp(1, b['n'] as int);
  BKR['zoom'] = false;
  show('bread');
}

Widget bkCover(Map b, {double w = 150}) => GestureDetector(
      onTap: () => bkHas(b) ? openBook(b['id']) : null,
      child: Container(
        width: w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [BoxShadow(color: Color(0x40101A33), blurRadius: 14, offset: Offset(0, 6))],
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(aspectRatio: 360 / 532, child: Image.asset('assets/img/books/${b['id']}.webp', fit: BoxFit.cover)),
      ),
    );

Widget bookInfo(Map b) {
  final sub = bkSub(b);
  final at = (BKPOS['${b['id']}'] as num?)?.toInt() ?? 0;
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(bkTitle(b), style: disp(22).copyWith(height: 1.2)),
    if (sub.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub, style: ui(13.5, FontWeight.w400, pal.muted))),
    if (b['meal'] == true || b['meal'] == 1)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Ic('check', size: 14, color: tile), const SizedBox(width: 4), Text(bkT('meal'), style: ui(13, FontWeight.w500, tile))]),
      ),
    Padding(padding: const EdgeInsets.only(top: 6), child: Text(bkMeta(b), style: ui(13, FontWeight.w400, pal.muted))),
    if (b['by'] != null) Text.rich(TextSpan(children: [TextSpan(text: '${bkT('by')}: ', style: ui(13, FontWeight.w400, pal.muted)), TextSpan(text: b['by'], style: ui(13))])),
    if (b['tl'] != null) Text.rich(TextSpan(children: [TextSpan(text: '${bkT('tl')}: ', style: ui(13, FontWeight.w400, pal.muted)), TextSpan(text: b['tl'], style: ui(13))])),
    if (bkHas(b))
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Btn(icon: 'book', label: at > 1 ? '${bkT('cont')} · $at' : bkT('read'), small: true, onTap: () => openBook(b['id'])),
      ),
  ]);
}

class BooksView extends StatelessWidget {
  BooksView({super.key});
  @override
  Widget build(BuildContext context) {
    final cur = bkCur();
    final m = MediaQuery.of(context).size.width < 760;
    return pageWrap(context, [
      h2(t('books')),
      Text(bkT('intro'), style: book(mFs).copyWith(height: 1.75)),
      const SizedBox(height: 14),
      Seg(
        items: [for (final l in bkLangs()) [l, '${bkT('lg_$l')} ${BOOKS.where((b) => bkLang(b) == l).length}']],
        value: cur,
        onTap: (l) {
          BKLG = l;
          LS.set('bklg', l);
          bus.ping();
        },
      ),
      for (final g in [0, 1])
        if (BOOKS.any((b) => bkLang(b) == cur && b['g'] == g)) ...[
          h3(bkT('g$g')),
          grid(context, [
            for (final b in BOOKS.where((b) => bkLang(b) == cur && b['g'] == g))
              CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  bkCover(b, w: m ? 100 : 120),
                  const SizedBox(width: 16),
                  Expanded(child: bookInfo(b)),
                ]),
              ),
          ]),
        ],
    ]);
  }
}

class HomeShelf extends StatelessWidget {
  HomeShelf({super.key});
  @override
  Widget build(BuildContext context) {
    final bs = BOOKS.where((b) => bkLang(b) == bkCur()).take(7).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: h3(t('books'))),
        TextButton(
          onPressed: () => show('books'),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Text(bkT('all'), style: ui(14, FontWeight.w600, pal.pri)), Ic('cr', size: 14, color: pal.pri)]),
        ),
      ]),
      SizedBox(
        height: 210,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: bs.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (c, k) => SizedBox(
            width: 112,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              bkCover(bs[k], w: 112),
              const SizedBox(height: 6),
              Text(bkTitle(bs[k]), maxLines: 2, overflow: TextOverflow.ellipsis, style: ui(12.5, FontWeight.w500)),
            ]),
          ),
        ),
      ),
    ]);
  }
}

// ---------- kitap okuyucu ----------
class BookReader extends StatefulWidget {
  BookReader({super.key});
  @override
  State<BookReader> createState() => _BookReaderState();
}

class _BookReaderState extends State<BookReader> {
  late Map b;
  late PageController pc;
  bool dbl = true;
  final tcs = TransformationController();
  bool zoomed = false;

  @override
  void initState() {
    super.initState();
    b = BOOKS.firstWhere((x) => x['id'] == BKR['id']);
    dbl = LS.get('bkdbl', null) != false;
    pc = PageController(initialPage: 0);
    tcs.addListener(() {
      final z = tcs.value.getMaxScaleOnAxis() > 1.01;
      if (z != zoomed) setState(() => zoomed = z);
    });
  }

  bool _wide(BuildContext c) {
    final s = MediaQuery.of(c).size;
    return s.width >= 1000 && s.width > s.height * 1.15;
  }

  /// görünen sayfa grupları: 1 tek, sonra 2–3, 4–5…
  List<List<int>> _spreads(bool d) {
    final n = b['n'] as int;
    if (!d) return [for (int p = 1; p <= n; p++) [p]];
    final out = <List<int>>[[1]];
    for (int a = 2; a <= n; a += 2) {
      out.add(a + 1 <= n ? [a, a + 1] : [a]);
    }
    return out;
  }

  void _save(int p) {
    BKR['p'] = p;
    final x = BKPOS;
    x['${b['id']}'] = p;
    LS.set('bkpos', x);
  }

  @override
  Widget build(BuildContext context) {
    final d = _wide(context) && dbl && BKR['zoom'] != true;
    final sp = _spreads(d);
    int cur = sp.indexWhere((x) => x.contains(BKR['p']));
    if (cur < 0) cur = 0;
    if (pc.hasClients && pc.page?.round() != cur) {
      WidgetsBinding.instance.addPostFrameCallback((_) => pc.jumpToPage(cur));
    } else if (!pc.hasClients) {
      pc = PageController(initialPage: cur);
    }
    final n = b['n'] as int;
    final ar = (b['ar'] as num?)?.toDouble() ?? 1.48;
    final lab = '${sp[cur].join('–')} / $n';
    return Container(
      color: const Color(0xFF1B2236),
      child: SafeArea(
        child: Column(children: [
          Container(
            color: night,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(children: [
              IBtn('x', color: Colors.white, onTap: () => show('books')),
              Expanded(child: Text(bkTitle(b), overflow: TextOverflow.ellipsis, style: ui(15, FontWeight.w600, Colors.white))),
              if (_wide(context) && BKR['zoom'] != true)
                IBtn('dbl', color: Colors.white, on: d, tip: bkT('dbl'), onTap: () {
                  dbl = !d;
                  LS.set('bkdbl', dbl);
                  setState(() {});
                }),
              IBtn('zoom', color: Colors.white, on: BKR['zoom'] == true, tip: bkT('zoom'), onTap: () {
                BKR['zoom'] = !(BKR['zoom'] == true);
                tcs.value = Matrix4.identity();
                setState(() {});
              }),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: pc,
              physics: zoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
              itemCount: sp.length,
              onPageChanged: (k) {
                _save(sp[k][0]);
                tcs.value = Matrix4.identity();
                setState(() {});
                for (int q = 1; q <= 3; q++) {
                  final x = sp[k].last + q;
                  if (x <= n) precacheImage(CachedNetworkImageProvider(bkSrc(b, x)), context);
                }
              },
              itemBuilder: (c, k) {
                final pages = sp[k];
                Widget img(int p) => CachedNetworkImage(
                      imageUrl: bkSrc(b, p),
                      fit: BoxFit.contain,
                      placeholder: (_, _) => AspectRatio(aspectRatio: 1 / ar, child: Container(color: const Color(0xFF2A3350))),
                      errorWidget: (_, _, _) => AspectRatio(aspectRatio: 1 / ar, child: Container(color: const Color(0xFF2A3350), child: const Center(child: Ic('x', color: Colors.white54)))),
                    );
                if (BKR['zoom'] == true) {
                  return LayoutBuilder(builder: (c, box) {
                    final w = box.maxWidth * (MediaQuery.of(c).size.width < 700 ? 1.8 : 1);
                    return SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(width: w, height: w * ar, child: img(pages[0])),
                      ),
                    );
                  });
                }
                return InteractiveViewer(
                  transformationController: tcs,
                  maxScale: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Center(
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        for (final p in pages) Flexible(child: img(p)),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: night,
            padding: const EdgeInsets.fromLTRB(8, 2, 16, 6),
            child: Row(children: [
              IBtn('cl', color: Colors.white, onTap: cur > 0 ? () => pc.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut) : null),
              Expanded(
                child: Slider(
                  value: BKR['p'].toDouble().clamp(1, n.toDouble()),
                  min: 1, max: n.toDouble(), divisions: n > 1 ? n - 1 : null,
                  activeColor: gold, inactiveColor: Colors.white24,
                  label: '${BKR['p']}',
                  onChanged: (v) => setState(() => BKR['p'] = v.round()),
                  onChangeEnd: (v) {
                    _save(v.round());
                    final k = sp.indexWhere((x) => x.contains(v.round()));
                    if (k >= 0) pc.jumpToPage(k);
                  },
                ),
              ),
              IBtn('cr', color: Colors.white, onTap: cur < sp.length - 1 ? () => pc.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut) : null),
              Text(lab, style: ui(13, FontWeight.w500, Colors.white70)),
            ]),
          ),
        ]),
      ),
    );
  }
}
