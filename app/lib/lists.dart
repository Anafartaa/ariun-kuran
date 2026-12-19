// Sure listesi, cüzler, arama, kaydedilenler, notlar
import 'package:material_ui/material_ui.dart';

import 'g.dart';
import 'read.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';

String SQ = '';
String STAB = 'all';
Map<String, dynamic> SADV = {'s': 0, 'j': 0, 'r': '', 'w': false};
Map<String, dynamic> SF = {'q': '', 'r': '', 'j': 0, 'so': 'm'};
String SVTAB = 'a';

List<String> _nm(String l) {
  final v = (CT['NM'] as Map)[l];
  if (v is List) return List<String>.from(v.map((x) => x ?? ''));
  if (v is String) return v.split('|');
  return List.filled(114, '');
}

final _arRe = RegExp('[\u064B-\u0670\u065F\u06D6-\u08F0\u06ED-\u08F2\u0640\u200F\u200E]');
String nAr(String s) => s
    .replaceAll(_arRe, '')
    .replaceAll(RegExp('[ٱأإآ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll(RegExp(r'\s+'), ' ');

const _dia = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a', 'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'ı': 'i', 'ñ': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ş': 's', 'ğ': 'g', 'ḥ': 'h', 'ṣ': 's', 'ḍ': 'd', 'ṭ': 't', 'ẓ': 'z', 'й': 'и', 'ё': 'е',
};
final _latRe = RegExp("['’ʼ\\-]");
String nLat(String s) {
  final b = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final c = String.fromCharCode(r);
    b.write(_dia[c] ?? c);
  }
  return b.toString().replaceAll(_latRe, '');
}

int surPages(int s) {
  final a = START[s - 1], b = a + C[s - 1] - 1;
  return P[b] - P[a] + 1;
}

Widget _wrap(BuildContext context, List<Widget> kids, {ScrollController? sc}) {
  final m = MediaQuery.of(context).size.width < 760;
  return ListView(
    controller: sc,
    padding: EdgeInsets.fromLTRB(m ? 12 : 24, 14, m ? 12 : 24, 120),
    children: [
      Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids))),
    ],
  );
}

Widget pageWrap(BuildContext context, List<Widget> kids) => _wrap(context, kids);

/// Kart ızgarası (sitedeki .grid)
Widget grid(BuildContext context, List<Widget> kids) {
  final w = MediaQuery.of(context).size.width;
  final cols = w >= 1300 ? 3 : w >= 760 ? 2 : 1;
  if (cols == 1) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final k in kids) Padding(padding: const EdgeInsets.only(bottom: 10), child: k)]);
  final rows = <Widget>[];
  for (int i = 0; i < kids.length; i += cols) {
    rows.add(Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (int k = 0; k < cols; k++) ...[
            if (k > 0) const SizedBox(width: 10),
            Expanded(child: i + k < kids.length ? kids[i + k] : const SizedBox()),
          ],
        ]),
      ),
    ));
  }
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
}

/// Sure / cüz kartı (.sc)
class SCard extends StatelessWidget {
  final String num, title, ar;
  final List<String> sub;
  final VoidCallback onTap;
  final Widget? trailing;
  const SCard({super.key, required this.num, required this.title, required this.sub, required this.ar, required this.onTap, this.trailing});
  @override
  Widget build(BuildContext context) => CardBox(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        onTap: onTap,
        child: Row(children: [
          Transform.rotate(
            angle: .785,
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(color: pal.paper, border: Border.all(color: pal.gold), borderRadius: BorderRadius.circular(6)),
              child: Transform.rotate(angle: -.785, child: Center(child: Text(num, style: ui(13, FontWeight.w600, gold3)))),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: ui(15.5, FontWeight.w600), overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Dots(sub, size: 12.5),
            ]),
          ),
          if (ar.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(ar, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: fAmiri, fontSize: 21, color: gold3)),
            ),
          if (trailing != null) trailing!,
        ]),
      );
}

Widget sCard(int s, {String extra = ''}) => SCard(
      num: '$s',
      title: sn(s),
      sub: ['${C[s - 1]} ${t('ayahs')}', placeName(s), '${t('page')} ${P[START[s - 1]]}', if (extra.isNotEmpty) extra],
      ar: Dan[s - 1],
      onTap: () => goAyah(START[s - 1]),
    );

/// Arama/kayıt sonucu (.res)
class ResItem extends StatelessWidget {
  final int i;
  final String? prefixIcon;
  final RegExp? mark;
  final Widget? trailing;
  final String? note;
  const ResItem(this.i, {super.key, this.prefixIcon, this.mark, this.trailing, this.note});
  @override
  Widget build(BuildContext context) {
    final x = sa(i);
    final mt = mealTxt(i);
    final st = book(14).copyWith(height: 1.7);
    Widget meal;
    if (mark != null && mt.isNotEmpty) {
      final sp = <TextSpan>[];
      int last = 0;
      for (final m in mark!.allMatches(mt)) {
        if (m.start > last) sp.add(TextSpan(text: mt.substring(last, m.start)));
        sp.add(TextSpan(text: m[0], style: TextStyle(backgroundColor: pal.gold.withValues(alpha: .35))));
        last = m.end;
      }
      if (last < mt.length) sp.add(TextSpan(text: mt.substring(last)));
      meal = Text.rich(TextSpan(children: sp), style: st);
    } else {
      meal = Text(mt, style: st);
    }
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      onTap: () => openSheet(i),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (prefixIcon != null) ...[Ic(prefixIcon!, size: 14, color: pal.gold), const SizedBox(width: 6)],
          Expanded(child: Dots(['${sn(x[0])} ${x[0]}:${x[1]}', '${t('page')} ${P[i]}'], size: 13)),
          if (trailing != null) trailing!,
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(Dt[i], textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: ar(note != null ? 20 : 24, null, 2.3)),
        ),
        if (note != null)
          Container(
            padding: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(border: Border(left: BorderSide(color: pal.gold, width: 3))),
            child: Text(note!, style: book(14)),
          )
        else if (mt.isNotEmpty)
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: pal.line2))),
            child: meal,
          ),
      ]),
    );
  }
}

Widget emptyBox(String s) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Text(s, textAlign: TextAlign.center, style: ui(15, FontWeight.w400, pal.muted)),
    );

// ---------- sure listesi ----------
class SurahsView extends StatefulWidget {
  SurahsView({super.key});
  @override
  State<SurahsView> createState() => _SurahsViewState();
}

class _SurahsViewState extends State<SurahsView> {
  late final tc = TextEditingController(text: SF['q']);
  @override
  Widget build(BuildContext context) {
    final q = nLat(SF['q']);
    final mn = _nm('mn'), en = _nm('en');
    var list = <int>[];
    for (int s = 1; s <= 114; s++) {
      if (SF['r'] != '' && Dr[s - 1] != SF['r']) continue;
      if (SF['j'] != 0) {
        final j = SF['j'] as int, a = START[s - 1], b = a + C[s - 1] - 1;
        if (J[a] > j || J[b] < j) continue;
      }
      if (q.isNotEmpty && !(nLat('${mn[s - 1]} ${en[s - 1]} ${sn(s)}').contains(q) || '$s' == q)) continue;
      list.add(s);
    }
    final so = SF['so'];
    int cmp(int a, int b) => switch (so) {
          'o' => ORD[a - 1] - ORD[b - 1],
          'n' => sn(a).toLowerCase().compareTo(sn(b).toLowerCase()),
          'a' => Dan[a - 1].compareTo(Dan[b - 1]),
          'c' => C[b - 1] - C[a - 1],
          'p' => surPages(b) - surPages(a),
          _ => a - b,
        };
    list.sort(cmp);
    return _wrap(context, [
      h2(t('surahs')),
      Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SizedBox(
          width: 260,
          child: TextField(
            controller: tc,
            onChanged: (v) => setState(() => SF['q'] = v),
            decoration: InputDecoration(
              hintText: t('filter'), isDense: true, filled: true, fillColor: pal.card,
              prefixIcon: Padding(padding: const EdgeInsets.all(12), child: Ic('search', size: 18, color: pal.muted)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: pal.line)),
            ),
          ),
        ),
        SizedBox(width: 300, child: Seg(items: [['', t('all')], ['M', t('mecca')], ['D', t('medina')]], value: SF['r'], onTap: (v) => setState(() => SF['r'] = v))),
        SizedBox(
          width: 180,
          child: dropdown<int>(SF['j'], [[0, '${t('juzs')}: ${t('all')}'], for (int j = 1; j <= 30; j++) [j, '${t('juz')} $j']], (v) => setState(() => SF['j'] = v)),
        ),
        SizedBox(
          width: 240,
          child: dropdown<String>(SF['so'], [
            for (final o in [['m', 'soMushaf'], ['o', 'soRev'], ['n', 'soName'], ['a', 'soAr'], ['c', 'soAy'], ['p', 'soPg']]) [o[0], '${t('sort')}: ${t(o[1])}']
          ], (v) => setState(() => SF['so'] = v)),
        ),
      ]),
      const SizedBox(height: 14),
      if (list.isEmpty)
        emptyBox(t('noRes'))
      else
        grid(context, [
          for (final s in list)
            sCard(s, extra: so == 'o' ? '${ORD[s - 1]} ${t('revOrd')}' : so == 'p' ? '${surPages(s)} ${t('pages')}' : ''),
        ]),
    ]);
  }
}

// ---------- cüzler ----------
class JuzView extends StatelessWidget {
  JuzView({super.key});
  @override
  Widget build(BuildContext context) => _wrap(context, [
        h2(t('juzs')),
        grid(context, [
          for (int j = 1; j <= 30; j++)
            () {
              final i = JFIRST[j];
              final x = sa(i);
              return SCard(
                num: '$j',
                title: '${t('juz')} $j',
                sub: ['${t('starts')}: ${sn(x[0])} ${x[0]}:${x[1]}', '${t('page')} ${P[i]}'],
                ar: 'الجزء ${arD(j)}',
                onTap: () => goAyah(i),
              );
            }(),
        ]),
      ]);
}

// ---------- arama ----------
List<String>? _IAR;
final Map<String, List<String>> _IML = {};

class SearchView extends StatefulWidget {
  SearchView({super.key});
  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late final tc = TextEditingController(text: SQ);
  bool kb = false, adv = false;
  String kbl = 'ar';

  @override
  void initState() {
    super.initState();
    kbl = STAB == 'ar' ? 'ar' : lang == 'mn' ? 'mn' : 'ar';
  }

  bool inFilter(int i) {
    final s = SUR[i] + 1;
    if (SADV['s'] != 0 && s != SADV['s']) return false;
    if (SADV['j'] != 0 && J[i] != SADV['j']) return false;
    if (SADV['r'] != '' && Dr[s - 1] != SADV['r']) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final res = <Widget>[];
    final q = SQ.trim();
    if (q.length < 2 && !RegExp(r'^\d+$').hasMatch(q)) {
      if (q.isNotEmpty) res.add(Text(t('minCh'), style: ui(14, FontWeight.w400, pal.muted)));
    } else {
      final isA = RegExp('[\u0600-\u06FF]').hasMatch(q);
      final hits = <int>[];
      const LIM = 400;
      String wrap(String x) => SADV['w'] == true ? ' $x ' : x;
      List<int> ss = [];
      if (STAB == 'all' || STAB == 'sur') {
        if (!isA) {
          final qq = nLat(q);
          final mn = _nm('mn'), en = _nm('en');
          for (int s = 1; s <= 114; s++) {
            if (nLat('${mn[s - 1]} ${en[s - 1]} ${sn(s)}').contains(qq) || '$s' == q) ss.add(s);
          }
        } else {
          final nq = nAr(q);
          for (int s = 1; s <= 114; s++) {
            if (nAr(Dan[s - 1]).contains(nq)) ss.add(s);
          }
        }
      }
      if (ss.isNotEmpty) {
        res.add(grid(context, [for (final s in ss.take(30)) sCard(s)]));
        res.add(const SizedBox(height: 12));
      }
      if (STAB != 'sur') {
        if (isA && (STAB == 'all' || STAB == 'ar')) {
          _IAR ??= Dt.map((x) => ' ${nAr(x)} ').toList();
          final nq = wrap(nAr(q));
          for (int i = 0; i < N && hits.length < LIM; i++) {
            if (inFilter(i) && _IAR![i].contains(nq)) hits.add(i);
          }
        } else if (!isA && STAB != 'ar') {
          final m = RegExp(r'^(\d{1,3})\s*[:.\s]\s*(\d{1,3})$').firstMatch(q);
          if (m != null) {
            final s = int.parse(m[1]!), a = int.parse(m[2]!);
            if (s >= 1 && s <= 114 && a >= 1 && a <= C[s - 1]) hits.add(gi(s, a));
          }
          final nq = nLat(q);
          if (nq.length >= 2) {
            for (final ml in MEALS) {
              final ix = _IML[ml.id] ??= ml.arr.map((x) => ' ${nLat(x).replaceAll(RegExp(r'[.,;:!?“”"«»()\[\]]'), ' ')} ').toList();
              final w = wrap(nq);
              for (int i = 0; i < N && hits.length < LIM; i++) {
                if (inFilter(i) && ix[i].contains(w) && !hits.contains(i)) hits.add(i);
              }
            }
          }
        }
        final re = !isA && q.length >= 2 ? RegExp(RegExp.escape(q), caseSensitive: false) : null;
        res.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('${hits.length}${hits.length >= LIM ? '+' : ''} ${t('results')}', style: ui(14, FontWeight.w400, pal.muted)),
        ));
        for (final i in hits) {
          res.add(Padding(padding: const EdgeInsets.only(bottom: 10), child: ResItem(i, mark: re)));
        }
        if (hits.isEmpty && ss.isEmpty) res.add(emptyBox(t('noRes')));
      } else if (ss.isEmpty) {
        res.add(emptyBox(t('noRes')));
      }
    }
    return _wrap(context, [
      h2(t('search')),
      Seg(items: [['all', t('tAll')], ['ar', t('tAr')], ['meal', t('tMeal')], ['sur', t('tSur')]], value: STAB, onTap: (v) => setState(() => STAB = v)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
          child: TextField(
            controller: tc,
            onChanged: (v) => setState(() => SQ = v),
            textInputAction: TextInputAction.search,
            style: ui(16),
            decoration: InputDecoration(
              hintText: t('searchPh'), filled: true, fillColor: pal.card, isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: pal.line)),
            ),
          ),
        ),
        IBtn('kb', tip: t('kb'), on: kb, onTap: () => setState(() => kb = !kb)),
      ]),
      if (kb) _keyboard(),
      Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: adv,
          onExpansionChanged: (v) => adv = v,
          tilePadding: EdgeInsets.zero,
          title: Text(t('adv'), style: ui(14, FontWeight.w600, pal.ink2)),
          children: [
            Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
              SizedBox(width: 240, child: dropdown<int>(SADV['s'], [[0, '${t('surah')}: ${t('all')}'], for (int s = 1; s <= 114; s++) [s, '$s. ${sn(s)}']], (v) => setState(() => SADV['s'] = v))),
              SizedBox(width: 160, child: dropdown<int>(SADV['j'], [[0, '${t('juz')}: ${t('all')}'], for (int j = 1; j <= 30; j++) [j, '${t('juz')} $j']], (v) => setState(() => SADV['j'] = v))),
              SizedBox(width: 200, child: dropdown<String>(SADV['r'], [['', '${t('mecca')} / ${t('medina')}'], ['M', t('mecca')], ['D', t('medina')]], (v) => setState(() => SADV['r'] = v))),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Checkbox(value: SADV['w'] == true, onChanged: (v) => setState(() => SADV['w'] = v == true)),
                Text(t('whole'), style: ui(14)),
              ]),
            ]),
            const SizedBox(height: 8),
          ],
        ),
      ),
      ...res,
    ]);
  }

  Widget _keyboard() {
    final rows = List<String>.from((CT['KB'] as Map)[kbl]);
    Widget key(String k, {int flex = 1, VoidCallback? f}) => Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Material(
              color: pal.card,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: f ??
                    () {
                      tc.text += k;
                      setState(() => SQ = tc.text);
                    },
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: pal.line)),
                  child: Text(k, style: kbl == 'ar' ? TextStyle(fontFamily: fAmiri, fontSize: 20, color: pal.ink) : ui(15)),
                ),
              ),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: pal.paper2, borderRadius: BorderRadius.circular(12), border: Border.all(color: pal.line)),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Seg(items: [['ar', 'عربي'], ['mn', 'Кирилл'], ['tr', 'Latin']], value: kbl, onTap: (v) => setState(() => kbl = v)),
          ),
          IBtn('x', size: 16, onTap: () => setState(() => kb = false)),
        ]),
        const SizedBox(height: 6),
        for (final r in rows)
          Row(textDirection: kbl == 'ar' ? TextDirection.rtl : TextDirection.ltr, children: [for (final k in r.split(' ')) key(k)]),
        Row(children: [
          key('␣', flex: 4, f: () {
            tc.text += ' ';
            setState(() => SQ = tc.text);
          }),
          key('⌫', f: () {
            if (tc.text.isNotEmpty) tc.text = tc.text.substring(0, tc.text.length - 1);
            setState(() => SQ = tc.text);
          }),
          key('✕', f: () {
            tc.text = '';
            setState(() => SQ = '');
          }),
        ]),
      ]),
    );
  }
}

// ---------- kaydedilenler ----------
class SavedView extends StatelessWidget {
  SavedView({super.key});
  @override
  Widget build(BuildContext context) {
    final list = List<int>.from(SV[SVTAB] as List)..sort();
    void del(int x) {
      (SV[SVTAB] as List).remove(x);
      saveSV();
      bus.ping();
    }

    Widget body;
    if (list.isEmpty) {
      body = emptyBox(t('emSaved'));
    } else if (SVTAB == 'a') {
      body = Column(children: [
        for (final i in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ResItem(i, prefixIcon: 'star', trailing: IBtn('trash', size: 16, tip: t('del'), onTap: () => del(i))),
          ),
      ]);
    } else {
      body = grid(context, [
        for (final x in list)
          () {
            String lab, sub;
            VoidCallback go;
            if (SVTAB == 'p') {
              final y = sa(PFIRST[x]);
              lab = '${t('page')} $x';
              sub = '${sn(y[0])} ${y[0]}:${y[1]}';
              go = () => goPage(x);
            } else if (SVTAB == 's') {
              lab = '$x. ${sn(x)}';
              sub = '${C[x - 1]} ${t('ayahs')}';
              go = () => goAyah(START[x - 1]);
            } else {
              final y = sa(JFIRST[x]);
              lab = '${t('juz')} $x';
              sub = '${sn(y[0])} ${y[0]}:${y[1]}';
              go = () => goAyah(JFIRST[x]);
            }
            return CardBox(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              onTap: go,
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(lab, style: ui(15.5, FontWeight.w600)),
                    Text(sub, style: ui(12.5, FontWeight.w400, pal.muted)),
                  ]),
                ),
                IBtn('trash', size: 16, onTap: () => del(x)),
              ]),
            );
          }(),
      ]);
    }
    return _wrap(context, [
      h2(t('saved')),
      Seg(
        items: [for (final x in [['a', 'tAyahs'], ['p', 'tPages'], ['s', 'tSurahs'], ['j', 'tJuzs']]) [x[0], '${t(x[1])} (${(SV[x[0]] as List).length})']],
        value: SVTAB,
        onTap: (v) {
          SVTAB = v;
          bus.ping();
        },
      ),
      const SizedBox(height: 12),
      body,
      const SizedBox(height: 14),
      Align(alignment: Alignment.centerLeft, child: Btn(icon: 'sv', label: t('backup'), secondary: true, onTap: backupModal)),
    ]);
  }
}

// ---------- notlar ----------
class NotesView extends StatelessWidget {
  NotesView({super.key});
  @override
  Widget build(BuildContext context) {
    final ks = NOTES.keys.map(int.parse).toList()..sort();
    return _wrap(context, [
      h2(t('notes')),
      if (ks.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            Btn(icon: 'dl', label: t('exWord'), secondary: true, onTap: () => doExport('notes', 'word')),
            Btn(icon: 'dl', label: t('exExcel'), secondary: true, onTap: () => doExport('notes', 'csv')),
          ]),
        ),
      if (ks.isEmpty) emptyBox(t('emNotes')),
      for (final i in ks) Padding(padding: const EdgeInsets.only(bottom: 10), child: ResItem(i, prefixIcon: 'note', note: NOTES['$i'])),
      const SizedBox(height: 14),
      Align(alignment: Alignment.centerLeft, child: Btn(icon: 'sv', label: t('backup'), secondary: true, onTap: backupModal)),
    ]);
  }
}
