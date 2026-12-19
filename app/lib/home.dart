// Ana sayfa (sitedeki renderHome)
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'g.dart';
import 'lists.dart';
import 'misc.dart';
import 'player.dart';
import 'read.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';
import 'vakit.dart';

Color get goldInk => pal.dark ? gold2 : const Color(0xFFA8842E);

/// Osmanlı hattı sure adı (beyaz maske → yazı rengi); Medine seçiliyse Amiri Quran metni
Widget snA(int s, double h, Color c) {
  if (isTR() && TRM!['sn'] != null) {
    return Image.asset('assets/img/sn/$s.webp', height: h, color: c, colorBlendMode: BlendMode.srcIn, semanticLabel: Dan[s - 1]);
  }
  return Text(Dan[s - 1], textDirection: TextDirection.rtl, style: TextStyle(fontFamily: fAr, fontSize: h * .6, height: 1.6, color: c));
}

Widget bsmA(double h, Color c) {
  if (isTR() && TRM!['bsm'] != null) {
    return Image.asset('assets/img/bsm.webp', height: h, color: c, colorBlendMode: BlendMode.srcIn, semanticLabel: BISM);
  }
  return Text(BISM, textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: TextStyle(fontFamily: fAr, fontSize: h * .55, height: 2, color: c));
}

/// Günün âyeti: Osmanlı mushaf sayfasından satır parçaları kırpılır (sitedeki trCrop)
Widget? trCrop(int vi) {
  if (!isTR()) return null;
  final p = P[vi];
  final ks = p == 1 ? [1, 2, 3] : [p + 1, p + 2];
  final ar = (TRM!['ar'] as num).toDouble();
  final parts = <Widget>[];
  for (final k in ks) {
    final d = (TRM!['pg'] as Map)['$k'];
    if (d == null) continue;
    for (final e in d['a'] as List) {
      if (e[0] != vi) continue;
      for (final r0 in e[1] as List) {
        final r = [for (final x in r0) (x as num).toDouble()];
        final w = r[2] - r[0], hh = r[3] - r[1];
        parts.add(FractionallySizedBox(
          widthFactor: (w / 69.2).clamp(0, 1).toDouble(),
          child: AspectRatio(
            aspectRatio: w / (hh * ar),
            child: LayoutBuilder(builder: (c, b) {
              final iw = b.maxWidth * 100 / w, ih = iw * ar;
              return ClipRect(
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  Positioned(
                    left: -r[0] / 100 * iw, top: -r[1] / 100 * ih, width: iw, height: ih,
                    child: CachedNetworkImage(imageUrl: trImgURL(k), fit: BoxFit.fill, fadeInDuration: Duration.zero),
                  ),
                ]),
              );
            }),
          ),
        ));
      }
    }
  }
  if (parts.isEmpty) return null;
  return Container(
    margin: const EdgeInsets.fromLTRB(0, 14, 0, 8),
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    decoration: BoxDecoration(color: const Color(0xFFFFF8DB), borderRadius: BorderRadius.circular(10)),
    child: Column(children: parts),
  );
}

int votdIdx() {
  final d = DateTime.now();
  final seed = ((d.year * 372 + (d.month - 1) * 31 + d.day) * 2654435761) % 4294967296;
  return seed % N;
}

class HomeView extends StatelessWidget {
  HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w < 760) return _phone(context);
    final m = w < 760;
    final vi = votdIdx();
    final vx = sa(vi);
    final n = hatimCount();
    final li = PFIRST[LAST.clamp(1, 604)];
    final ls = li >= 0 ? SUR[li] + 1 : 1;
    final vt = mealTxt(vi);
    final sq = TextEditingController();

    final hero = Container(
      padding: EdgeInsets.fromLTRB(m ? 18 : 34, m ? 22 : 30, m ? 18 : 34, m ? 22 : 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const RadialGradient(center: Alignment(.7, -1), radius: 1.3, colors: [Color(0xA62B4E91), night], stops: [0, .6]),
        color: night,
        boxShadow: const [BoxShadow(color: Color(0x40101A33), blurRadius: 30, offset: Offset(0, 12), spreadRadius: -12)],
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 46, height: 1, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, gold2]))),
          const SizedBox(width: 14),
          Text((lang == 'en' ? 'Kuran Sudar' : 'Куран Судар').toUpperCase(),
              style: const TextStyle(fontFamily: fDisp, fontWeight: FontWeight.w600, fontSize: 15, letterSpacing: 4.8, color: gold2)),
          const SizedBox(width: 14),
          Container(width: 46, height: 1, decoration: const BoxDecoration(gradient: LinearGradient(colors: [gold2, Colors.transparent]))),
        ]),
        Padding(padding: const EdgeInsets.fromLTRB(0, 14, 0, 18), child: bsmA(m ? 64 : 92, gold2)),
        Text(t('welcome'), textAlign: TextAlign.center, style: ui(15.5, FontWeight.w400, const Color(0xFFC9D3EA))),
        const SizedBox(height: 20),
        Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
          _heroBtn('${t('cont')} · ${t('page')} $LAST', null, () => goPage(LAST)),
          if (BM != null) _heroBtn('${t('bmGo')} · ${BM!['p']}', 'bm', () => goAyah(BM!['i'] as int), ghost: true),
        ]),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: sq,
                style: ui(15, FontWeight.w400, night),
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  SQ = v;
                  show('search');
                },
                decoration: InputDecoration(
                  hintText: t('searchPh'),
                  hintStyle: ui(15, FontWeight.w400, const Color(0xFF6A7486)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: .96),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: gold,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  SQ = sq.text;
                  show('search');
                },
                child: const SizedBox(width: 48, height: 48, child: Center(child: Ic('search', color: night))),
              ),
            ),
          ]),
        ),
      ]),
    );

    const cards = [['read', 'book', 'quran'], ['meal', 'note', 'meal'], ['surahs', 'list', 'surahs'], ['juz', 'layers', 'juzs'], ['elifba', 'abc', 'elifba'], ['topics', 'tag', 'topics']];
    final c6 = GridView.count(
      crossAxisCount: m ? 3 : 6, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: m ? 1.05 : 1.15,
      children: [
        for (final c in cards)
          CardBox(
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
            onTap: () {
              if (c[0] == 'meal') {
                S['view'] = 'meal';
                saveS();
                goPage(PAGE);
              } else if (c[0] == 'read') {
                goPage(PAGE);
              } else {
                show(c[0]);
              }
            },
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle, color: pal.gold.withValues(alpha: .16)),
                child: Center(child: Ic(c[1], size: 24, color: goldInk)),
              ),
              const SizedBox(height: 8),
              Text(t(c[2]), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: ui(14, FontWeight.w500, pal.ink2)),
            ]),
          ),
      ],
    );

    final cont = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.line),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [pal.card, Color.alphaBlend(pal.gold.withValues(alpha: .09), pal.card)]),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle, color: night,
              border: Border.all(color: pal.gold.withValues(alpha: .7), width: 2),
            ),
            child: Center(child: Text('$ls', style: ui(21, FontWeight.w600, gold2))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('cont').toUpperCase(), style: ui(12, FontWeight.w500, pal.muted).copyWith(letterSpacing: 1)),
              Text(sn(ls), style: disp(24).copyWith(height: 1.15), overflow: TextOverflow.ellipsis),
              Text('${t('page')} $LAST · ${t('juz')} ${li >= 0 ? J[li] : 1}', style: ui(13, FontWeight.w400, pal.muted)),
            ]),
          ),
          snA(ls, 50, goldInk),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Text(t('hatim'), style: ui(13, FontWeight.w400, pal.ink2)),
          const Spacer(),
          Text('$n / 604', style: ui(13, FontWeight.w400, pal.ink2)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: n / 604, minHeight: 8, color: gold, backgroundColor: pal.line)),
        const SizedBox(height: 14),
        Align(alignment: Alignment.centerLeft, child: Btn(icon: 'book', label: t('read'), onTap: () => goPage(LAST))),
      ]),
    );

    final vid = CardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Ic('yt', size: 30, color: Color(0xFFE62117)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('vid'), style: ui(16, FontWeight.w700)),
              Text(t('vidSub'), style: ui(13, FontWeight.w400, pal.muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerLeft, child: Btn(icon: 'play', label: t('vidAll'), onTap: () => ytModal(0))),
        const SizedBox(height: 12),
        SocRow(),
      ]),
    );

    Widget vact(String icon, String l, VoidCallback f) => Material(
          color: pal.paper2,
          shape: StadiumBorder(side: BorderSide(color: pal.line)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: f,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Row(mainAxisSize: MainAxisSize.min, children: [Ic(icon, size: 16, color: goldInk), const SizedBox(width: 6), Text(l, style: ui(13.5))]),
            ),
          ),
        );
    final crop = trCrop(vi);
    final votd = CardBox(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      onTap: () => goAyah(vi),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: pal.gold.withValues(alpha: .35)))),
          child: Row(children: [
            Text('✦ ', style: TextStyle(color: pal.gold)),
            Text(t('votd'), style: disp(21)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: pal.line)),
              child: Text('${sn(vx[0])} ${vx[0]}:${vx[1]}', style: ui(12.5, FontWeight.w400, pal.muted)),
            ),
          ]),
        ),
        crop ??
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
              child: Text.rich(
                TextSpan(children: [TextSpan(text: '${Dt[vi]} '), TextSpan(text: arD(vx[1]), style: const TextStyle(color: gold2))]),
                textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: ar(arFs * .86, null, 2.3),
              ),
            ),
        if (vt.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: pal.gold.withValues(alpha: .3)))),
            child: Text(vt, textAlign: TextAlign.center, style: book(mFs, pal.ink2).copyWith(height: 1.75)),
          ),
        const SizedBox(height: 16),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          vact('play', t('play'), () => PL.playFrom(vi)),
          vact('img', t('img'), () => ayImg([vi])),
          vact('share', t('share'), () => doShare('${Dt[vi]}\n$vt\n— ${sn(vx[0])} ${vx[0]}:${vx[1]}', 'a-${vx[0]}-${vx[1]}')),
        ]),
      ]),
    );

    final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cont, const SizedBox(height: 12), HomeVk(), vid]);
    final two = m
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cont, const SizedBox(height: 12), votd, const SizedBox(height: 12), HomeVk(), vid])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 14), Expanded(child: votd)]);

    const qs = [36, 67, 18, 55, 56, 1, 2, 112];
    final qgrid = GridView.count(
      crossAxisCount: m ? 2 : 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: m ? 1.35 : 1.5,
      children: [
        for (final s in qs)
          Material(
            color: pal.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: pal.line)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => goAyah(START[s - 1]),
              child: Stack(children: [
                Positioned(top: 0, left: 0, right: 0, child: Container(height: 3, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, pal.gold.withValues(alpha: .7), Colors.transparent])))),
                Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(height: 50, child: Center(child: snA(s, 46, goldInk))),
                    const SizedBox(height: 4),
                    Text(sn(s), style: ui(15, FontWeight.w600), overflow: TextOverflow.ellipsis),
                    Text('$s · ${C[s - 1]} ${t('ayahs')}', style: ui(12, FontWeight.w400, pal.muted)),
                  ]),
                ),
              ]),
            ),
          ),
      ],
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(m ? 12 : 24, 14, m ? 12 : 24, 120),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              hero,
              const SizedBox(height: 18),
              c6,
              const SizedBox(height: 18),
              two,
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: h3(t('quick'))),
                TextButton(
                  onPressed: () => show('surahs'),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [Text(t('surahs'), style: ui(14, FontWeight.w600, pal.pri)), Ic('cr', size: 14, color: pal.pri)]),
                ),
              ]),
              qgrid,
              HomeShelf(),
            ]),
          ),
        ),
      ],
    );
  }

  // ---------- telefon ana ekranı: vakitler, kaldığı âyet, kısayollar ----------
  Widget _phone(BuildContext context) {
    final li = LASTA;
    final lx = sa(li);
    final n = hatimCount();
    final lm = mealTxt(li);
    final cont = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: pal.card,
        border: Border.all(color: pal.line),
        boxShadow: const [BoxShadow(color: Color(0x14101A33), blurRadius: 18, offset: Offset(0, 6), spreadRadius: -6)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => goAyah(li),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Ic('book', size: 16, color: goldInk),
                const SizedBox(width: 6),
                Expanded(child: Text(hT('last').toUpperCase(), style: ui(11.5, FontWeight.w600, goldInk).copyWith(letterSpacing: .8))),
                Text('${t('page')} ${P[li]} · ${t('juz')} ${J[li]}', style: ui(12, FontWeight.w400, pal.muted)),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: night, border: Border.all(color: pal.gold.withValues(alpha: .7), width: 2)),
                  child: Center(child: Text('${lx[0]}', style: ui(16, FontWeight.w600, gold2))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(sn(lx[0]), style: disp(22).copyWith(height: 1.1), overflow: TextOverflow.ellipsis),
                    Text('${t('ayah')} ${lx[1]} / ${C[lx[0] - 1]}', style: ui(13, FontWeight.w400, pal.muted)),
                  ]),
                ),
                snA(lx[0], 40, goldInk),
              ]),
              const SizedBox(height: 10),
              Text(Dt[li], maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                  style: ar(23, pal.ink, 1.9)),
              if (lm.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(lm, maxLines: 2, overflow: TextOverflow.ellipsis, style: book(14, pal.ink2).copyWith(height: 1.5)),
                ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Btn(icon: 'book', label: t('cont'), onTap: () => goAyah(li))),
                const SizedBox(width: 8),
                Material(
                  color: pal.paper2,
                  shape: CircleBorder(side: BorderSide(color: pal.line)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => PL.playFrom(li),
                    child: SizedBox(width: 44, height: 44, child: Center(child: Ic('play', size: 18, color: goldInk))),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Text(t('hatim'), style: ui(12, FontWeight.w400, pal.muted)),
                const SizedBox(width: 8),
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: n / 604, minHeight: 5, color: gold, backgroundColor: pal.line))),
                const SizedBox(width: 8),
                Text('$n / 604', style: ui(12, FontWeight.w500, pal.ink2)),
              ]),
              if (BM != null) ...[
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => goAyah(BM!['i'] as int),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Ic('bm', size: 15, color: goldInk),
                      const SizedBox(width: 6),
                      Expanded(child: Text('${t('bmGo')} · ${sn(sa(BM!['i'] as int)[0])} ${sa(BM!['i'] as int)[0]}:${sa(BM!['i'] as int)[1]}',
                          style: ui(13, FontWeight.w500, pal.pri), overflow: TextOverflow.ellipsis)),
                      Ic('cr', size: 13, color: pal.pri),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );

    const qk = [
      ['read', 'book', 'quran'], ['surahs', 'list', 'surahs'], ['juz', 'layers', 'juzs'], ['elifba', 'abc', 'elifba'],
      ['topics', 'tag', 'topics'], ['books', 'lib', 'books'], ['saved', 'star', 'saved'], ['notes', 'note', 'notes'],
    ];
    final grid = GridView.count(
      crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: .9,
      children: [
        for (final c in qk)
          Material(
            color: pal.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: pal.line)),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => c[0] == 'read' ? goPage(PAGE) : show(c[0]),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: pal.gold.withValues(alpha: .16)),
                    child: Center(child: Ic(c[1], size: 21, color: goldInk)),
                  ),
                  const SizedBox(height: 6),
                  Text(hT('q_${c[0]}'), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: ui(12, FontWeight.w500, pal.ink2)),
                ]),
              ),
            ),
          ),
      ],
    );

    const qs = [36, 67, 18, 55, 56, 1, 2, 112];
    final pop = SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: qs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (c, k) {
          final s = qs[k];
          return SizedBox(
            width: 122,
            child: Material(
              color: pal.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: pal.line)),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => goAyah(START[s - 1]),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox(height: 44, child: Center(child: snA(s, 40, goldInk))),
                  const SizedBox(height: 4),
                  Text(sn(s), style: ui(13.5, FontWeight.w600), overflow: TextOverflow.ellipsis),
                  Text('$s · ${C[s - 1]} ${t('ayahs')}', style: ui(11, FontWeight.w400, pal.muted)),
                ]),
              ),
            ),
          );
        },
      ),
    );

    final vi = votdIdx();
    final vx = sa(vi);
    final vt = mealTxt(vi);
    final crop = trCrop(vi);
    final votd = CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => goAyah(vi),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('✦ ', style: TextStyle(color: pal.gold)),
          Expanded(child: Text(t('votd'), style: disp(19))),
          Text('${sn(vx[0])} ${vx[0]}:${vx[1]}', style: ui(12, FontWeight.w400, pal.muted)),
        ]),
        crop ??
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
              child: Text(Dt[vi], textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: ar(arFs * .8, null, 2.2)),
            ),
        if (vt.isNotEmpty) Text(vt, textAlign: TextAlign.center, style: book(14.5, pal.ink2).copyWith(height: 1.65)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IBtn('play', tip: t('play'), color: goldInk, onTap: () => PL.playFrom(vi)),
          IBtn('img', tip: t('img'), color: goldInk, onTap: () => ayImg([vi])),
          IBtn('share', tip: t('share'), color: goldInk,
              onTap: () => doShare('${Dt[vi]}\n$vt\n— ${sn(vx[0])} ${vx[0]}:${vx[1]}', 'a-${vx[0]}-${vx[1]}')),
        ]),
      ]),
    );

    Widget head(String l, [String? v]) => Padding(
          padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
          child: Row(children: [
            Expanded(child: Text(l, style: disp(20))),
            if (v != null)
              InkWell(
                onTap: () => show(v),
                child: Row(mainAxisSize: MainAxisSize.min, children: [Text(t('more'), style: ui(13, FontWeight.w600, pal.pri)), Ic('cr', size: 13, color: pal.pri)]),
              ),
          ]),
        );

    return ListView(
      padding: EdgeInsets.fromLTRB(12, 12, 12, 100 + MediaQuery.of(context).padding.bottom),
      children: [
        HomeVk(hero: true),
        const SizedBox(height: 12),
        cont,
        const SizedBox(height: 12),
        grid,
        const SizedBox(height: 12),
        votd,
        head(t('quick'), 'surahs'),
        pop,
        const SizedBox(height: 14),
        CardBox(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Ic('yt', size: 26, color: Color(0xFFE62117)),
              const SizedBox(width: 10),
              Expanded(child: Text(t('vid'), style: ui(15, FontWeight.w700))),
              Btn(icon: 'play', label: t('vidAll'), small: true, onTap: () => ytModal(0)),
            ]),
            const SizedBox(height: 10),
            SocRow(),
          ]),
        ),
        HomeShelf(),
      ],
    );
  }

  Widget _heroBtn(String l, String? icon, VoidCallback f, {bool ghost = false}) => Material(
        color: ghost ? Colors.white.withValues(alpha: .1) : gold,
        shape: StadiumBorder(side: ghost ? BorderSide(color: Colors.white.withValues(alpha: .25)) : BorderSide.none),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: f,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Ic(icon, size: 16, color: ghost ? Colors.white : night), const SizedBox(width: 8)],
              Text(l, style: ui(15, FontWeight.w600, ghost ? Colors.white : night)),
            ]),
          ),
        ),
      );
}

// telefon ana ekranı ve alt menü yazıları (4 dil)
const _HT = {
  'mn': {'last': 'Сүүлд уншсан айлдвар', 'q_read': 'Куран', 'q_surahs': 'Суре', 'q_juz': 'Жуз', 'q_elifba': 'Элифба', 'q_topics': 'Сэдэв',
    'q_books': 'Номын сан', 'q_saved': 'Хадгалсан', 'q_notes': 'Тэмдэглэл', 'n_home': 'Нүүр', 'n_read': 'Куран', 'n_vakit': 'Мөргөл', 'n_search': 'Хайлт', 'n_menu': 'Цэс'},
  'en': {'last': 'Last read verse', 'q_read': "Qur'an", 'q_surahs': 'Surahs', 'q_juz': 'Juz', 'q_elifba': 'Alphabet', 'q_topics': 'Topics',
    'q_books': 'Library', 'q_saved': 'Saved', 'q_notes': 'Notes', 'n_home': 'Home', 'n_read': "Qur'an", 'n_vakit': 'Prayer', 'n_search': 'Search', 'n_menu': 'Menu'},
  'kk': {'last': 'Соңғы оқылған аят', 'q_read': 'Құран', 'q_surahs': 'Сүрелер', 'q_juz': 'Пәра', 'q_elifba': 'Әліппе', 'q_topics': 'Тақырып',
    'q_books': 'Кітапхана', 'q_saved': 'Сақталған', 'q_notes': 'Жазбалар', 'n_home': 'Басты', 'n_read': 'Құран', 'n_vakit': 'Намаз', 'n_search': 'Іздеу', 'n_menu': 'Мәзір'},
  'ky': {'last': 'Акыркы окулган аят', 'q_read': 'Куран', 'q_surahs': 'Сүрөлөр', 'q_juz': 'Паара', 'q_elifba': 'Алиппе', 'q_topics': 'Темалар',
    'q_books': 'Китепкана', 'q_saved': 'Сакталган', 'q_notes': 'Эскертме', 'n_home': 'Башкы', 'n_read': 'Куран', 'n_vakit': 'Намаз', 'n_search': 'Издөө', 'n_menu': 'Меню'},
};
String hT(String k) => (_HT[lang] ?? _HT['mn']!)[k] ?? _HT['mn']![k] ?? k;

class SocRow extends StatelessWidget {
  SocRow({super.key});
  @override
  Widget build(BuildContext context) {
    Widget a(String u, String icon, String l, Color c) => Material(
          color: pal.paper2,
          shape: StadiumBorder(side: BorderSide(color: pal.line)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => openURL(u),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [Ic(icon, size: 20, color: c), const SizedBox(width: 8), Text(l, style: ui(14))]),
            ),
          ),
        );
    return Wrap(spacing: 8, runSpacing: 8, children: [
      a(SOC['yt'], 'yt', 'YouTube', const Color(0xFFE62117)),
      a(SOC['fb'], 'fb', 'Facebook', const Color(0xFF1877F2)),
      a(SOC['ig'], 'ig', 'Instagram', const Color(0xFFD62976)),
    ]);
  }
}
