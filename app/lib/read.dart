// Okuma ekranı: Osmanlı hattı sayfa resmi, Medine QCF sayfası, akan metin, meal listesi (sitedeki pageBody/renderPage)
import 'dart:ui' as dui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'g.dart';
import 'player.dart';
import 'qcf.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';

Map<String, dynamic> get YTV => CT['YTV'] as Map<String, dynamic>;
bool hasYT(int s) => YTV['$s'] != null;

// ---------- âyet dokunuşu (sitedeki click mantığı) ----------
void ayahTap(int i) {
  setLastA(i);
  if (S['hifz'] == true && MSEL == null && !REV.contains(i)) {
    REV.add(i);
    bus.ping();
    return;
  }
  if (MSEL != null) {
    toggleMulti(i);
    return;
  }
  openSheet(i);
}

void ayahLong(int i) {
  if (MSEL == null) {
    startMulti(i);
  } else {
    final from = LASTMS >= 0 ? LASTMS : i;
    for (int x = from < i ? from : i; x <= (from < i ? i : from); x++) {
      MSEL!.add(x);
    }
    LASTMS = i;
    bus.ping();
  }
}

/// Âyet vurgusu rengi (sel / ms / pl)
Color? hlColor(int i, {bool flow = false}) {
  if (MSEL != null && MSEL!.contains(i)) return pal.pri.withValues(alpha: .16);
  if (i == SEL) return pal.hl;
  if (PL.cur == i && !PL.inBism) return flow ? null : tile.withValues(alpha: .20);
  return null;
}

class ReadView extends StatefulWidget {
  ReadView({super.key});
  @override
  State<ReadView> createState() => _ReadViewState();
}

class _ReadViewState extends State<ReadView> {
  final sc = ScrollController();
  final Map<int, GlobalKey> keys = {};
  final List<TapGestureRecognizer> _recs = [];
  final Map<GlobalKey, List<List<int>>> _flowOff = {}; // RichText → [âyet, başlangıç, bitiş]
  double _dx = 0;

  @override
  void initState() {
    super.initState();
    scrollTopReq.addListener(_top);
    scrollToAyah.addListener(_toAyah);
    sc.addListener(_userScroll);
    if (SEL >= 0) WidgetsBinding.instance.addPostFrameCallback((_) => _ensure(SEL));
  }

  @override
  void dispose() {
    scrollTopReq.removeListener(_top);
    scrollToAyah.removeListener(_toAyah);
    for (final r in _recs) {
      r.dispose();
    }
    sc.dispose();
    super.dispose();
  }

  void _top() {
    if (sc.hasClients) sc.jumpTo(0);
  }

  bool _auto = false;
  void _userScroll() {
    if (_auto || !PL.playing || S['follow'] != true) return;
    if (sc.position.userScrollDirection != ScrollDirection.idle && !PL.fpause) {
      PL.fpause = true;
      PL.ping();
    }
  }

  void _toAyah() {
    final i = scrollToAyah.value;
    if (i < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensure(i, onlyIfHidden: PL.cur == i));
  }

  void _ensure(int i, {bool onlyIfHidden = false, int tries = 0}) {
    if (!mounted || !sc.hasClients) return;
    final k = keys[i];
    RenderObject? ro = k?.currentContext?.findRenderObject();
    Rect? box;
    if (ro is RenderBox && ro.attached) {
      box = ro.localToGlobal(Offset.zero) & ro.size;
    } else {
      for (final e in _flowOff.entries) {
        final r = e.key.currentContext?.findRenderObject();
        if (r is! RenderParagraph) continue;
        for (final o in e.value) {
          if (o[0] != i) continue;
          final bs = r.getBoxesForSelection(TextSelection(baseOffset: o[1], extentOffset: o[2]));
          if (bs.isEmpty) continue;
          final tl = r.localToGlobal(Offset(0, bs.first.top));
          box = Rect.fromLTWH(tl.dx, tl.dy, r.size.width, bs.last.bottom - bs.first.top);
          ro = r;
        }
      }
    }
    if (box == null) {
      if (tries < 8) Future.delayed(const Duration(milliseconds: 150), () => _ensure(i, onlyIfHidden: onlyIfHidden, tries: tries + 1));
      return;
    }
    final vp = MediaQuery.of(context).size.height;
    final bottomLim = vp - (PL.open ? 220 : 140);
    if (onlyIfHidden && box.top > 90 && box.bottom < bottomLim) return;
    final target = (sc.offset + box.center.dy - vp * .42).clamp(0.0, sc.position.maxScrollExtent);
    _auto = true;
    sc.animateTo(target, duration: const Duration(milliseconds: 350), curve: Curves.easeOut).whenComplete(() => _auto = false);
  }

  GlobalKey _k(int i) => keys.putIfAbsent(i, () => GlobalKey());

  TapGestureRecognizer _rec(int i) {
    final r = TapGestureRecognizer()
      ..onTap = () => ayahTap(i);
    _recs.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([PL, bus]),
      builder: (context, _) {
        for (final r in _recs) {
          r.dispose();
        }
        _recs.clear();
        _flowOff.clear();
        keys.clear();
        final w = MediaQuery.of(context).size.width;
        final body = _pageBody(PAGE, w);
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => _dx = 0,
          onHorizontalDragUpdate: (d) => _dx += d.delta.dx,
          onHorizontalDragEnd: (d) {
            if (_dx.abs() > 70 || (d.primaryVelocity ?? 0).abs() > 600) {
              final dir = (_dx != 0 ? _dx : (d.primaryVelocity ?? 0)) > 0 ? 1 : -1;
              goPage(PAGE + dir);
            }
          },
          child: Stack(children: [
            NotificationListener<UserScrollNotification>(
              onNotification: (n) {
                if (n.direction != ScrollDirection.idle && PL.playing && S['follow'] == true && !_auto && !PL.fpause) {
                  PL.fpause = true;
                  PL.ping();
                }
                return false;
              },
              child: SingleChildScrollView(
                controller: sc,
                padding: EdgeInsets.fromLTRB(w <= 700 ? 8 : 20, 10, w <= 700 ? 8 : 20, PL.open ? 200 : 120),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (S['hifz'] == true) _hzBar(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (c, a) {
                          final d = FLIPDIR.toDouble();
                          return FadeTransition(
                              opacity: a,
                              child: SlideTransition(position: Tween(begin: Offset(d * -.06, 0), end: Offset.zero).animate(a), child: c));
                        },
                        child: KeyedSubtree(key: ValueKey('pg$PAGE-${S['view']}-${isTR()}'), child: body),
                      ),
                      _foot(),
                    ]),
                  ),
                ),
              ),
            ),
            if (PL.fpause && PL.playing && S['follow'] == true)
              Positioned(
                top: 8, left: 0, right: 0,
                child: Center(
                  child: Material(
                    color: pal.pri, shape: const StadiumBorder(), elevation: 4,
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () {
                        PL.fpause = false;
                        PL.ping();
                        if (PL.cur >= 0) {
                          if (!onPage(PL.cur)) {
                            goPage(P[PL.cur], null, true);
                          } else {
                            _ensure(PL.cur);
                          }
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Ic('head', size: 16, color: Colors.white), const SizedBox(width: 6),
                          Text(t('backToCur'), style: ui(14, FontWeight.w600, Colors.white)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }

  // ---------- ezber çubuğu ----------
  Widget _hzBar() {
    final all = hzIds().every(REV.contains);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: Color.alphaBlend(pal.gold.withValues(alpha: .16), pal.card),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: pal.gold.withValues(alpha: .45))),
      child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [
        Ic('hz', size: 18, color: pal.gold),
        Text.rich(TextSpan(children: [
          TextSpan(text: t('hzOn'), style: ui(14, FontWeight.w700)),
          TextSpan(text: ' · ${t('hzHint')}', style: ui(14)),
        ])),
        Chip2(
            label: all ? t('hzHide') : t('hzAll'),
            sm: true,
            onTap: () {
              REV.clear();
              if (!all) REV.addAll(hzIds());
              bus.ping();
            }),
        Chip2(
            label: t('hzOff'),
            sm: true,
            onTap: () {
              S['hifz'] = false;
              REV.clear();
              saveS();
              bus.ping();
            }),
      ]),
    );
  }

  // ---------- sayfa altı ----------
  Widget _foot() {
    final rd = isRead(PAGE);
    final s = SUR[PFIRST[PAGE]] + 1;
    final chips = <Widget>[
      Chip2(icon: 'check', label: rd ? t('isRead') : t('markRead'), on: rd, onTap: () => setRead(PAGE, !rd)),
      Chip2(icon: 'bm', label: t('bmHere'), on: BM != null && BM!['p'] == PAGE, onTap: () {
        setBM(SEL >= 0 && onPage(SEL) ? SEL : PFIRST[PAGE]);
        toast(context, t('bmSet'));
      }),
      Chip2(icon: 'sel', label: t('multi'), on: MSEL != null, onTap: () => MSEL != null ? endMulti() : startMulti()),
      Chip2(icon: 'star', label: t('saveT'), onTap: saveMenu),
      Chip2(icon: 'hz', label: t('hz'), on: S['hifz'] == true, onTap: toggleHifz),
      if (hasYT(s)) Chip2(icon: 'yt', label: '${t('vid')} · ${sn(s)}', onTap: () => ytModal(s)),
      Chip2(icon: 'book', label: isTR() ? t('musMed') : t('musTr'), onTap: () async {
        if (!await setMus(isTR() ? 'med' : 'tr')) toast(context, t('musErr'));
      }),
    ];
    final w = MediaQuery.of(context).size.width;
    final info = Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Expanded(child: Container(height: 1, margin: const EdgeInsets.only(left: 40, right: 10), color: pal.gold.withValues(alpha: .45))),
        Text('${t('page')} $PAGE ${t('of')} 604 · ${t('juz')} ${J[PFIRST[PAGE]]}', style: ui(13, FontWeight.w400, pal.muted)),
        Expanded(child: Container(height: 1, margin: const EdgeInsets.only(left: 10, right: 40), color: pal.gold.withValues(alpha: .45))),
      ]),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(children: [
        info,
        if (w <= 700)
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 7, crossAxisSpacing: 7, childAspectRatio: (w - 30) / 2 / 46,
            children: chips,
          )
        else
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: chips),
      ]),
    );
  }

  // ---------- sayfa gövdesi ----------
  Widget _pageBody(int pg, double w) {
    if (S['view'] == 'quran' && isTR()) return _trPage(pg, w);
    final a = PFIRST[pg], b = PFIRST[pg + 1];
    Widget body;
    if (S['view'] == 'quran' && useQCF() && !isTR()) {
      body = QcfPage(pg: pg, keyOf: _k);
    } else if (S['view'] == 'quran') {
      body = _flow(a, b);
    } else {
      body = _mealList(a, b);
    }
    final s0 = SUR[a] + 1;
    return _frame(
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.only(bottom: 6),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: pal.line2))),
          child: Row(children: [
            Text(Dan[s0 - 1], style: TextStyle(fontFamily: fAmiri, fontSize: 19, color: gold3)),
            const Spacer(),
            IBtn('cl', color: gold3, onTap: () => goPage(PAGE + 1)),
            Text(arD(pg), style: TextStyle(fontFamily: fAmiri, fontSize: 19, color: pal.ink2)),
            IBtn('cr', color: gold3, onTap: () => goPage(PAGE - 1)),
            const Spacer(),
            Text('الجزء ${arD(J[a])}', style: TextStyle(fontFamily: fAmiri, fontSize: 19, color: gold3)),
          ]),
        ),
        body,
      ]),
      w,
    );
  }

  Widget _frame(Widget child, double w) {
    final m = w <= 700;
    return Container(
      decoration: BoxDecoration(
        color: pal.paper,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [BoxShadow(color: const Color(0x40101A33), blurRadius: 40, offset: const Offset(0, 18), spreadRadius: -18)],
      ),
      padding: EdgeInsets.all(m ? 10 : 20),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: Color.lerp(lapis, pal.gold, .4)!, width: 1)),
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: pal.gold, width: 1)),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(border: Border.all(color: pal.gold, width: 1)),
            padding: EdgeInsets.fromLTRB(m ? 10 : 24, m ? 12 : 20, m ? 10 : 24, m ? 16 : 24),
            child: child,
          ),
        ),
      ),
    );
  }

  // ---------- Osmanlı hattı: sayfa resmi + âyet alanları ----------
  Widget _trPage(int pg, double w) {
    final ks = pg == 1 ? [1, 2] : [pg + 1];
    final m = w <= 700;
    for (final x in [pg + 1, pg - 1]) {
      if (x >= 1 && x <= 604) {
        for (final k in (x == 1 ? [1, 2] : [x + 1])) {
          precacheImage(CachedNetworkImageProvider(trImgURL(k)), context);
        }
      }
    }
    if (ks.length > 1 && !m) {
      return Row(textDirection: TextDirection.rtl, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final k in ks) ...[Expanded(child: _trImg(k, false)), if (k == 1) const SizedBox(width: 6)],
      ]);
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(children: [for (final k in ks) Padding(padding: const EdgeInsets.only(bottom: 6), child: _trImg(k, m && k > 2))]),
      ),
    );
  }

  Widget _trImg(int k, bool crop) {
    final d = (TRM!['pg'] as Map)['$k'] as Map;
    final ar = (TRM!['ar'] as num).toDouble();
    return LayoutBuilder(builder: (context, c) {
      final W = c.maxWidth;
      final bw = W, bh = crop ? W * ar * .965 / .82 : W * ar;
      final iw = crop ? W / .82 : W, ih = crop ? bh / .965 : bh;
      final il = crop ? -W * .09 / .82 : 0.0, it = crop ? -bh * .006 / .965 : 0.0;
      final hz = S['hifz'] == true;
      final word = PL.word.value;
      final kids = <Widget>[
        Positioned.fill(
          child: CachedNetworkImage(
            imageUrl: trImgURL(k),
            fit: BoxFit.fill,
            color: pal.dark ? const Color(0xFFE0E0E0) : null,
            colorBlendMode: pal.dark ? BlendMode.modulate : null,
            placeholder: (_, _) => Center(child: Text(t('loading'), style: ui(14, FontWeight.w400, const Color(0xFF8A7650)))),
            errorWidget: (_, _, _) => Center(child: Text(t('audioErr').split('.').first, style: ui(13, FontWeight.w400, danger))),
          ),
        ),
      ];
      Rect rp(List r, [int o = 0]) {
        final x0 = (r[o] as num) / 100 * iw, y0 = (r[o + 1] as num) / 100 * ih;
        final x1 = (r[o + 2] as num) / 100 * iw, y1 = (r[o + 3] as num) / 100 * ih;
        return Rect.fromLTRB(x0, y0, x1, y1);
      }

      for (final e in d['a'] as List) {
        final g = e[0] as int;
        bool first = true;
        for (final r in e[1] as List) {
          final rc = rp(r);
          final pl = PL.cur == g && !PL.inBism;
          final rv = REV.contains(g);
          Color? bg;
          if (hz && !rv) {
            bg = pl ? const Color(0xFFF3E2B5) : const Color(0xFFFFF1D1);
          } else if (MSEL != null && MSEL!.contains(g)) {
            bg = const Color(0x381F4EA0);
          } else if (g == SEL) {
            bg = const Color(0x291F4EA0);
          } else if (pl) {
            bg = const Color(0x3DC99628);
          }
          kids.add(Positioned.fromRect(
            rect: rc,
            child: GestureDetector(
              key: first ? _k(g) : null,
              behavior: HitTestBehavior.opaque,
              onTap: () => ayahTap(g),
              onLongPress: () => ayahLong(g),
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(5),
                  border: pl && !(hz && !rv) ? const Border(bottom: BorderSide(color: Color(0xBFB07814), width: 3)) : null,
                ),
              ),
            ),
          ));
          first = false;
        }
      }
      if (d['w'] != null && word >= 0 && PL.cur >= 0 && !hz) {
        for (final e in d['w'] as List) {
          if (e[0] != PL.cur) continue;
          final ws = e[1] as List;
          if (word < ws.length) {
            kids.add(Positioned.fromRect(
              rect: rp(ws[word]),
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0x4DD66018),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xA6D66018), width: 2),
                  ),
                ),
              ),
            ));
          }
        }
      }
      for (final b in d['b'] as List) {
        final on = PL.inBism && PL.cur >= 0 && SUR[PL.cur] + 1 == b[0];
        if (!on) continue;
        kids.add(Positioned.fromRect(
          rect: rp(b, 1),
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x3DC99628),
                borderRadius: BorderRadius.circular(5),
                border: const Border(bottom: BorderSide(color: Color(0xBFB07814), width: 3)),
              ),
            ),
          ),
        ));
      }
      return Container(
        width: bw,
        height: bh,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1D1),
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [BoxShadow(color: Color(0x240F1B38), blurRadius: 14, offset: Offset(0, 2))],
        ),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: il, top: it, width: iw, height: ih, child: Stack(children: kids)),
        ]),
      );
    });
  }

  // ---------- sure başı (akan metin ve meal görünümü) ----------
  Widget _surahHead(int s) {
    final m = curMeal();
    final mv = S['view'] != 'quran';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SurahBanner(s),
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 4),
        child: Dots([
          '$s. ${sn(s)}', '${C[s - 1]} ${t('ayahs')}', placeName(s), if (ORD.isNotEmpty && ORD[s - 1] > 0) '${ORD[s - 1]} ${t('revOrd')}',
        ], center: true),
      ),
      if (mv && m != null && m.lang == 'mn')
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('${Dr[s - 1] == 'M' ? 'Мекке' : 'Мадина'}-д илгээгдсэн. ${C[s - 1]} айлдвар.',
              textAlign: TextAlign.center, style: book(15, pal.muted).copyWith(fontStyle: FontStyle.italic)),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
          Chip2(icon: 'play', label: t('listenSurah'), sm: true, onTap: () {
            if (S['range'] == 'page') {
              S['range'] = 'surah';
              saveS();
            }
            PL.playFrom(START[s - 1]);
          }),
          if (hasYT(s)) Chip2(icon: 'yt', label: t('vid'), sm: true, onTap: () => ytModal(s)),
        ]),
      ),
      if (s != 1 && s != 9) ...[
        _bism(),
        if (mv && m != null && m.bism.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(m.bism, textAlign: TextAlign.center, style: book(mFs * .95, pal.ink2).copyWith(height: 1.5)),
          ),
      ],
    ]);
  }

  Widget _bism() {
    final on = PL.inBism && PL.cur >= 0;
    final c = on ? tile : gold3;
    if (useQF()) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 6),
        child: Text('#"!', textAlign: TextAlign.center, textDirection: TextDirection.ltr,
            style: TextStyle(fontFamily: 'QCFBS', fontSize: arFs * 1.05, height: 2.15, color: c)),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 6),
      child: Text(BISM, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: ar(arFs * .95, c, 2.15)),
    );
  }

  // ---------- akan metin ----------
  Widget _flow(int a, int b) {
    final out = <Widget>[];
    var spans = <InlineSpan>[];
    var offs = <List<int>>[];
    var len = 0;
    final qf = useQF();
    if (qf) {
      final ready = [for (int i = a; i < b; i++) i].every((i) => QW[i] != null && qfReady.contains(PMED[i]));
      if (!ready) {
        prepFlow([for (int i = a; i < b; i++) i]).then((_) {
          if (mounted) setState(() {});
        });
      }
    }
    void flush() {
      if (spans.isEmpty) return;
      final k = GlobalKey();
      _flowOff[k] = offs;
      out.add(Text.rich(TextSpan(children: spans),
          key: k, textAlign: TextAlign.justify, textDirection: TextDirection.rtl, style: ar(arFs * 1.12, null, arLh * .95)));
      spans = [];
      offs = [];
      len = 0;
    }

    for (int i = a; i < b; i++) {
      final x = sa(i);
      if (x[1] == 1) {
        flush();
        out.add(_surahHead(x[0]));
      }
      final hz = S['hifz'] == true && !REV.contains(i);
      final bg = hlColor(i, flow: true);
      final pl = PL.cur == i && !PL.inBism;
      final rec = _rec(i);
      final start = len;
      final base = TextStyle(
        background: bg == null ? null : (Paint()..color = bg),
        color: hz ? pal.ink.withValues(alpha: .08) : (pl && qf ? tile : null),
        shadows: hz ? [Shadow(color: pal.ink.withValues(alpha: .5), blurRadius: 9)] : null,
      );
      final ws = qf ? QW[i] : null;
      if (ws != null && ws.isNotEmpty && ws.every((w) => qfReady.contains(w[0]))) {
        int k = 0;
        for (final w in ws) {
          final g = w[1] as String;
          final isW = pl && PL.word.value == k;
          spans.add(TextSpan(
            text: '$g ',
            recognizer: rec,
            style: base.merge(TextStyle(
              fontFamily: 'QCF${w[0]}',
              fontFamilyFallback: const [],
              color: isW ? (pal.dark ? const Color(0xFFFFB38A) : danger) : null,
              background: isW ? (Paint()..color = pal.gold.withValues(alpha: .3)) : null,
            )),
          ));
          len += g.length + 1;
          k++;
        }
      } else {
        spans.add(TextSpan(text: '${Dt[i]} ', recognizer: rec, style: base));
        spans.add(TextSpan(text: '${arD(x[1])} ', recognizer: rec, style: base.merge(const TextStyle(color: gold2))));
        len += Dt[i].length + arD(x[1]).length + 2;
      }
      offs.add([i, start, len - 1]);
    }
    flush();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  // ---------- meal listesi ----------
  Widget _mealList(int a, int b) {
    final out = <Widget>[];
    final both = S['view'] == 'both';
    final qf = useQF();
    if (both && qf) {
      final ready = [for (int i = a; i < b; i++) i].every((i) => QW[i] != null && QW[i]!.every((w) => qfReady.contains(w[0])));
      if (!ready) {
        prepFlow([for (int i = a; i < b; i++) i]).then((_) {
          if (mounted) setState(() {});
        });
      }
    }
    for (int i = a; i < b; i++) {
      final x = sa(i);
      if (x[1] == 1) out.add(_surahHead(x[0]));
      final bg = hlColor(i);
      final hz = S['hifz'] == true && !REV.contains(i);
      Widget arw = const SizedBox();
      if (both) {
        final pl = PL.cur == i && !PL.inBism;
        final ws = qf ? QW[i] : null;
        List<InlineSpan> sp;
        if (ws != null && ws.isNotEmpty && ws.every((w) => qfReady.contains(w[0]))) {
          int k = 0;
          sp = [
            for (final w in ws)
              TextSpan(
                text: '${w[1]} ',
                style: TextStyle(
                  fontFamily: 'QCF${w[0]}',
                  color: pl && PL.word.value == k++ ? (pal.dark ? const Color(0xFFFFB38A) : danger) : null,
                ),
              ),
          ];
        } else {
          sp = [TextSpan(text: '${Dt[i]} '), TextSpan(text: arD(x[1]), style: const TextStyle(color: gold2))];
        }
        arw = Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: hz
              ? ImageFiltered(
                  imageFilter: blurF,
                  child: Opacity(opacity: .6, child: Text.rich(TextSpan(children: sp), textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: ar(arFs * 1.12, null, arLh * .95))))
              : Text.rich(TextSpan(children: sp), textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: ar(arFs * 1.12, null, arLh * .95)),
        );
      }
      out.add(InkWell(
        key: _k(i),
        borderRadius: BorderRadius.circular(8),
        onTap: () => ayahTap(i),
        onLongPress: () => ayahLong(i),
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: MSEL != null && MSEL!.contains(i) ? Border.all(color: pal.pri.withValues(alpha: .4), width: 2) : null,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: pal.line2))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              arw,
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                NumBadge(both ? '${x[0]}:${x[1]}' : '${x[1]}'),
                const SizedBox(width: 14),
                Expanded(child: MealText(i)),
              ]),
            ]),
          ),
        ),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }
}

String trImgURL(int k) => '${BASE}mushaf/tr/${pad3(k)}.webp';

void toggleHifz() {
  S['hifz'] = !(S['hifz'] == true);
  REV.clear();
  saveS();
  if (S['hifz'] == true && VIEW != 'read') {
    goPage(PAGE);
  } else {
    bus.ping();
  }
}

final blurF = dui.ImageFilter.blur(sigmaX: 6, sigmaY: 6);

/// Âyet no yuvarlağı (.num)
class NumBadge extends StatelessWidget {
  final String txt;
  const NumBadge(this.txt, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 36),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: pal.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: pal.gold)),
        child: Text(txt, style: ui(13, FontWeight.w600, gold3)),
      );
}

/// Meal metni (sitedeki mealOf: birleşik âyet, basılı mealde olmayan, dipnotlar)
class MealText extends StatelessWidget {
  final int i;
  final double? size;
  const MealText(this.i, {super.key, this.size});
  @override
  Widget build(BuildContext context) {
    final m = curMeal();
    final st = book(size ?? mFs).copyWith(height: 1.75);
    if (m == null) return Text(t('loading'), style: st.copyWith(color: pal.muted, fontStyle: FontStyle.italic));
    final g = m.mg[i];
    if (g != null) return Text('↑ ${g[0]}:${g[1]}–${g[2]}', style: ui(14, FontWeight.w400, pal.muted).copyWith(fontStyle: FontStyle.italic));
    if (m.miss.contains(i)) return const SizedBox();
    final x = mealTxt(i, m);
    if (x.isEmpty) return Text(t('noMeal'), style: st.copyWith(color: pal.muted, fontStyle: FontStyle.italic));
    final fn = m.notes[i];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SelectableText(x, style: st),
      if (fn != null && fn.isNotEmpty)
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            dense: true,
            title: Text('${t('fnotes')} (${fn.length})', style: ui(13, FontWeight.w500, pal.muted)),
            children: [
              for (int k = 0; k < fn.length; k++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 22, child: Text('${k + 1}.', style: ui(13, FontWeight.w400, pal.muted))),
                    Expanded(child: Text(fn[k], style: book(13.5, pal.ink2))),
                  ]),
                ),
            ],
          ),
        ),
    ]);
  }
}

/// Noktalı ayraçlı satır (.smeta / .mt2): ayraç önceki öğeye bağlı
class Dots extends StatelessWidget {
  final List<String> items;
  final bool center;
  final double size;
  const Dots(this.items, {super.key, this.center = false, this.size = 13.5});
  @override
  Widget build(BuildContext context) {
    final st = ui(size, FontWeight.w400, pal.muted);
    return Wrap(
      alignment: center ? WrapAlignment.center : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 2,
      children: [
        for (int k = 0; k < items.length; k++)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(items[k], style: st),
            if (k < items.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9),
                child: Transform.rotate(angle: .785, child: Container(width: 5, height: 5, color: pal.gold)),
              ),
          ]),
      ],
    );
  }
}

/// Sure kartuşu (.sban)
class SurahBanner extends StatelessWidget {
  final int s;
  final bool playing;
  const SurahBanner(this.s, {super.key, this.playing = false});
  @override
  Widget build(BuildContext context) {
    final m = MediaQuery.of(context).size.width <= 700;
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 10, 0, 4),
      constraints: BoxConstraints(minHeight: m ? 64 : 76),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [night2, lapis, night2]),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: pal.gold, width: 1.2),
        boxShadow: [BoxShadow(color: pal.gold.withValues(alpha: .35), spreadRadius: 3)],
      ),
      child: Stack(alignment: Alignment.center, children: [
        Positioned(right: 12, child: Logo(size: m ? 34 : 44, color: gold.withValues(alpha: .9))),
        Positioned(left: 12, child: Logo(size: m ? 34 : 44, color: gold.withValues(alpha: .9))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: m ? 56 : 80),
          child: Text('سُورَةُ ${Dan[s - 1]}',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: fAmiri, fontSize: m ? 24 : 30, height: 2.1, color: gold2,
                  shadows: const [Shadow(color: Color(0x40000000), offset: Offset(0, 1))])),
        ),
      ]),
    );
  }
}

/// Medine mushafı QCF sayfası (15 satır, sayfa fontu, kelime kelime)
class QcfPage extends StatefulWidget {
  final int pg;
  final GlobalKey Function(int) keyOf;
  const QcfPage({super.key, required this.pg, required this.keyOf});
  @override
  State<QcfPage> createState() => _QcfPageState();
}

class _QcfPageState extends State<QcfPage> {
  bool? ok;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(QcfPage o) {
    super.didUpdateWidget(o);
    if (o.pg != widget.pg) _load();
  }

  void _load() {
    final pg = widget.pg;
    ok = qfReady.contains(pg) && qPageSync(pg) != null ? true : null;
    if (ok == true) return;
    Future.wait([loadQCFPage(pg), if (pg > 1) qPages()]).then((r) {
      if (!mounted || widget.pg != pg) return;
      if (r[0] != true) {
        QCF_FAIL = true;
        bus.ping();
      }
      setState(() => ok = r[0] == true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pg = widget.pg;
    if (ok != true) {
      return Padding(padding: const EdgeInsets.all(40), child: Center(child: Text(t('loading'), style: ui(15, FontWeight.w400, pal.muted))));
    }
    final L = qPageSync(pg)!;
    final widx = qWordIdx(pg);
    return LayoutBuilder(builder: (context, c) {
      final W = c.maxWidth;
      final fam = 'QCF$pg';
      // en geniş satıra göre yazı boyu (sitedeki fitQCF)
      double mx = 0;
      for (final l in L) {
        if (l[0] != 't') continue;
        final tp = TextPainter(
          text: TextSpan(text: (l[1] as List).map((w) => w[1]).join(' '), style: TextStyle(fontFamily: fam, fontSize: 40)),
          textDirection: TextDirection.rtl,
        )..layout();
        final n = (l[1] as List).length;
        final gaps = pg < 3 ? n * 40 * .38 : n * 40 * .04 + (n - 1) * 40 * .22;
        mx = mx < tp.width + gaps ? tp.width + gaps : mx;
      }
      final fs = mx == 0 ? 30.0 : (40 * W / mx * .985).clamp(10.0, 54.0);
      int wi = 0;
      final hz = S['hifz'] == true;
      final out = <Widget>[];
      for (final l in L) {
        if (l[0] == 'h') {
          out.add(SurahBanner(l[1] as int));
          continue;
        }
        if (l[0] == 'b') {
          final on = PL.inBism && PL.cur >= 0;
          out.add(Text('#"!', textAlign: TextAlign.center, textDirection: TextDirection.ltr,
              style: TextStyle(fontFamily: 'QCFBS', fontSize: fs * 1.02, height: 1.9, color: on ? tile : pal.ink)));
          continue;
        }
        final words = <Widget>[];
        int? lastI;
        for (final w in l[1] as List) {
          final i = w[0] as int;
          final k = widx[wi++][1];
          final pl = PL.cur == i && !PL.inBism;
          final isW = pl && PL.word.value == k;
          final rv = REV.contains(i);
          Color? bg = isW ? pal.gold.withValues(alpha: .3) : (pl ? null : hlColor(i));
          Widget word = Text(w[1] as String,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                  fontFamily: fam, fontSize: fs, height: 1.9,
                  color: isW ? (pal.dark ? const Color(0xFFFFB38A) : danger) : pl ? tile : pal.ink));
          if (hz && !rv) word = ImageFiltered(imageFilter: blurF, child: Opacity(opacity: .6, child: word));
          words.add(GestureDetector(
            key: lastI != i ? widget.keyOf(i) : null,
            behavior: HitTestBehavior.opaque,
            onTap: () => ayahTap(i),
            onLongPress: () => ayahLong(i),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: fs * .02),
              decoration: bg == null ? null : BoxDecoration(color: bg, borderRadius: BorderRadius.circular(fs * .2)),
              child: word,
            ),
          ));
          lastI = i;
        }
        final row = Row(
          textDirection: TextDirection.rtl,
          mainAxisSize: pg < 3 ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: pg < 3 ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
          children: pg < 3 ? [for (final x in words) Padding(padding: EdgeInsets.symmetric(horizontal: fs * .17), child: x)] : words,
        );
        out.add(pg < 3 ? Center(child: FittedBox(fit: BoxFit.scaleDown, child: row)) : row);
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
    });
  }
}
