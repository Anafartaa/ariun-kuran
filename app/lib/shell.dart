// Uygulama iskeleti: yan menü, üst çubuk, alt çubuk, oynatıcı, alt yazı, çoklu seçim çubuğu
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'elifba.dart';
import 'g.dart';
import 'home.dart';
import 'lists.dart';
import 'misc.dart';
import 'player.dart';
import 'read.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';
import 'vakit.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final skey = GlobalKey<ScaffoldState>();

  Widget _view() {
    switch (VIEW) {
      case 'read':
        return ReadView();
      case 'surahs':
        return SurahsView();
      case 'juz':
        return JuzView();
      case 'search':
        return SearchView();
      case 'saved':
        return SavedView();
      case 'notes':
        return NotesView();
      case 'help':
        return HelpView();
      case 'elifba':
        return ElifbaView();
      case 'topics':
        return TopicsView();
      case 'intro':
        return IntroView();
      case 'books':
        return BooksView();
      case 'bread':
        return BookReader();
      case 'vakit':
        return VakitView();
      default:
        return HomeView();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: bus, builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    final rd = VIEW == 'read';
    final w = MediaQuery.of(context).size.width;
    final wide = w >= 1100;
    final phone = w < 760;
    final body = Column(children: [
      if (VIEW != 'bread' && !(phone && VIEW == 'home')) (phone && !rd ? _ptop(context) : _top(context, rd, wide)),
      Expanded(child: KeyedSubtree(key: ValueKey(VIEW), child: _view())),
    ]);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (did) return;
        if (skey.currentState?.isDrawerOpen == true) {
          skey.currentState!.closeDrawer();
          return;
        }
        if (MSEL != null) {
          endMulti();
          return;
        }
        if (!goBack()) {
          if (VIEW != 'home') {
            show('home');
            HIST.clear();
          } else {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        key: skey,
        backgroundColor: pal.bg,
        drawer: wide ? null : Drawer(backgroundColor: pal.side, width: 290, child: SideNav()),
        body: SafeArea(
          bottom: false,
          child: Row(children: [
            if (wide) SizedBox(width: 270, child: SideNav()),
            Expanded(
              child: Stack(children: [
                Positioned.fill(child: body),
                Positioned(left: 0, right: 0, bottom: 0, child: _bottom(context, rd)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  // ---------- telefon: sade üst çubuk (okuma dışı) ----------
  Widget _ptop(BuildContext context) => Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: pal.card, border: Border(bottom: BorderSide(color: pal.line))),
        child: Row(children: [
          IBtn('menu', onTap: () => skey.currentState?.openDrawer()),
          const SizedBox(width: 4),
          const Logo(size: 26),
          const SizedBox(width: 8),
          Expanded(child: Text(t('app'), style: disp(19), overflow: TextOverflow.ellipsis)),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setLang(LANGS[(LANGS.indexOf(lang) + 1) % LANGS.length]),
            child: Container(width: 40, height: 40, alignment: Alignment.center, child: Text(LANGL[lang]!, style: ui(13, FontWeight.w700, pal.pri))),
          ),
          IBtn('set', tip: t('settings'), onTap: settingsModal),
        ]),
      );

  // ---------- telefon: alt gezinme çubuğu ----------
  Widget _nav(BuildContext context) {
    Widget it(String v, String icon, String l, VoidCallback f) {
      final on = VIEW == v;
      return Expanded(
        child: InkWell(
          onTap: f,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 52, height: 30,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: on ? pal.gold.withValues(alpha: .2) : Colors.transparent),
                child: Center(child: Ic(icon, size: 21, color: on ? goldInk : pal.muted)),
              ),
              const SizedBox(height: 3),
              Text(l, maxLines: 1, overflow: TextOverflow.ellipsis, style: ui(11.5, on ? FontWeight.w700 : FontWeight.w500, on ? pal.ink : pal.muted)),
            ]),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: pal.card,
        border: Border(top: BorderSide(color: pal.line)),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: Row(children: [
        it('home', 'home', hT('n_home'), () {
          HIST.clear();
          show('home');
        }),
        it('read', 'book', hT('n_read'), () => goPage(PAGE)),
        it('vakit', 'clock', hT('n_vakit'), () => show('vakit')),
        it('search', 'search', hT('n_search'), () => show('search')),
        it('_menu', 'menu', hT('n_menu'), () => skey.currentState?.openDrawer()),
      ]),
    );
  }

  // ---------- üst çubuk ----------
  Widget _top(BuildContext context, bool rd, bool wide) {
    final i = SEL >= 0 && P[SEL] == PAGE ? SEL : PFIRST[PAGE];
    final x = sa(i);
    final narrow = MediaQuery.of(context).size.width < 600;
    Widget sel<T>(T v, List<List<dynamic>> items, void Function(T) f, {double? width}) => Container(
          width: width,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: pal.paper2, borderRadius: BorderRadius.circular(19), border: Border.all(color: pal.line)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: v,
              isExpanded: true,
              isDense: true,
              menuMaxHeight: 480,
              dropdownColor: pal.card,
              icon: Ic('cdn', size: 14, color: pal.muted),
              style: ui(14, FontWeight.w500),
              items: [for (final e in items) DropdownMenuItem<T>(value: e[0] as T, child: Text(e[1] as String, overflow: TextOverflow.ellipsis))],
              selectedItemBuilder: (c) => [for (final e in items) Align(alignment: Alignment.centerLeft, child: Text((e.length > 2 ? e[2] : e[1]) as String, overflow: TextOverflow.ellipsis))],
              onChanged: (v) {
                if (v != null) f(v);
              },
            ),
          ),
        );
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: pal.card, border: Border(bottom: BorderSide(color: pal.line))),
      child: Row(children: [
        if (!wide) IBtn('menu', onTap: () => skey.currentState?.openDrawer()),
        Expanded(
          flex: 5,
          child: sel<int>(x[0], [for (int s = 1; s <= 114; s++) [s, '$s. ${sn(s)}']], (s) => goAyah(START[s - 1])),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: narrow ? 70 : 110,
          child: sel<int>(x[1], [for (int a = 1; a <= C[x[0] - 1]; a++) [a, narrow ? '$a' : '${t('ayah')} $a']], (a) => goAyah(gi(x[0], a))),
        ),
        if (!narrow) ...[
          const SizedBox(width: 6),
          SizedBox(width: 110, child: sel<int>(J[i], [for (int j = 1; j <= 30; j++) [j, '${t('juz')} $j']], (j) => goAyah(JFIRST[j]))),
        ],
        const SizedBox(width: 6),
        SizedBox(
          width: narrow ? 92 : 120,
          child: sel<String>(S['view'], [for (final v in ['quran', 'both', 'meal']) [v, t(v)]], (v) {
            S['view'] = v;
            saveS();
            if (VIEW == 'read') {
              bus.ping();
            } else {
              goPage(PAGE);
            }
          }),
        ),
        if (!narrow) const Spacer(),
        if (!narrow) ...[
          IBtn(PL.playing ? 'pause' : 'play', tip: t('play'), onTap: PL.toggle),
          IBtn('bm', tip: t('bm'), on: BM != null && BM!['p'] == PAGE, onTap: () {
            setBM(SEL >= 0 && onPage(SEL) ? SEL : PFIRST[PAGE]);
            toast(context, t('bmSet'));
          }),
          IBtn('star', tip: t('saveT'), onTap: saveMenu),
          IBtn('note', tip: t('notes'), onTap: () => show('notes')),
          IBtn('copy', tip: t('copyT'), onTap: copyModal),
        ],
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => setLang(LANGS[(LANGS.indexOf(lang) + 1) % LANGS.length]),
          child: Container(
            width: 40, height: 40, alignment: Alignment.center,
            child: Text(LANGL[lang]!, style: ui(13, FontWeight.w700, pal.pri)),
          ),
        ),
        IBtn('set', tip: t('settings'), onTap: settingsModal),
      ]),
    );
  }

  // ---------- alt kısım: alt yazı, oynatıcı, alt çubuk, çoklu seçim ----------
  Widget _bottom(BuildContext context, bool rd) {
    return ListenableBuilder(
      listenable: PL,
      builder: (context, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (MSEL != null) SelBar(),
        if (PL.open && S['cap'] == true && PL.cur >= 0) CapBox(),
        if (PL.open) PlayerBox(),
        if (VIEW != 'bread') (!rd && MediaQuery.of(context).size.width < 760 ? _nav(context) : _mbar(context, rd)),
      ]),
    );
  }

  Widget _mbar(BuildContext context, bool rd) {
    final pageIn = TextEditingController(text: '$PAGE');
    final kids = <Widget>[
      if (rd) ...[
        IBtn('cl', onTap: () => goPage(PAGE + 1)),
        SizedBox(
          width: 56,
          child: TextField(
            controller: pageIn,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            style: ui(15, FontWeight.w600),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              filled: true, fillColor: pal.paper2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: pal.line)),
            ),
            onSubmitted: (v) => goPage(int.tryParse(v) ?? PAGE),
          ),
        ),
        IBtn('cr', onTap: () => goPage(PAGE - 1)),
        const Spacer(),
      ],
      _playBtn(),
      if (rd) IBtn('check', tip: t('markRead'), on: isRead(PAGE), onTap: () => setRead(PAGE, !isRead(PAGE))),
      IBtn('dots', onTap: moreMenu),
    ];
    return Container(
      padding: EdgeInsets.fromLTRB(8, 6, 8, 6 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: pal.card.withValues(alpha: .97),
        border: Border(top: BorderSide(color: pal.line)),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: Row(mainAxisAlignment: rd ? MainAxisAlignment.start : MainAxisAlignment.center, children: kids),
    );
  }

  Widget _playBtn() => Material(
        color: pal.pri,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: PL.toggle,
          child: SizedBox(width: 44, height: 44, child: Center(child: plIcon(PL.playing, size: 20, color: Colors.white))),
        ),
      );
}

// ---------- yan menü ----------
class SideNav extends StatelessWidget {
  SideNav({super.key});
  @override
  Widget build(BuildContext context) {
    final n = hatimCount();
    final pc = (n / 604 * 1000).round() / 10;
    return Container(
      color: pal.side,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
            child: Row(children: [
              const Logo(size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('app'), style: disp(24, Colors.white)),
                  const Text('القرآن الكريم', textDirection: TextDirection.rtl, style: TextStyle(fontFamily: fAmiri, fontSize: 15, color: gold2)),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 10), children: [
              for (final x in NAVS)
                if (x == null)
                  Divider(color: pal.sideMuted.withValues(alpha: .25), height: 18, indent: 10, endIndent: 10)
                else
                  _item(context, x[0], x[1]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(TextSpan(children: [
                TextSpan(text: '${t('hatim')} · ', style: ui(13, FontWeight.w400, pal.sideMuted)),
                TextSpan(text: '$pc%', style: ui(13, FontWeight.w700, gold2)),
              ])),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(value: n / 604, minHeight: 5, color: gold, backgroundColor: pal.sideMuted.withValues(alpha: .2)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _item(BuildContext context, String v, String icon) {
    final on = VIEW == v;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: on ? Colors.white.withValues(alpha: .08) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            final sc = Scaffold.maybeOf(context);
            if (sc != null && sc.isDrawerOpen) sc.closeDrawer();
            if (v == 'read') {
              goPage(PAGE);
            } else {
              if (v == 'topics') TOPIC = null;
              show(v);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(children: [
              Ic(icon, size: 20, color: on ? gold2 : pal.sideMuted),
              const SizedBox(width: 14),
              Text(t(v == 'juz' ? 'juzs' : v), style: ui(15, on ? FontWeight.w600 : FontWeight.w500, on ? Colors.white : pal.sideInk)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------- çoklu seçim çubuğu ----------
class SelBar extends StatelessWidget {
  SelBar({super.key});
  @override
  Widget build(BuildContext context) {
    final n = MSEL?.length ?? 0;
    Widget b(String l, VoidCallback f) => TextButton(onPressed: f, child: Text(l, style: ui(13.5, FontWeight.w600, Colors.white)));
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: night, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 16)]),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          Text(n > 0 ? '$n ${t('nsel')}' : t('selHint'), style: ui(13.5, FontWeight.w700, gold2)),
          const SizedBox(width: 6),
          b(t('play'), () {
            if (n > 0) PL.playQueue(MSEL!.toList()..sort());
          }),
          b(t('copy'), copyModal),
          b(t('save'), () {
            for (final x in MSEL!) {
              if (!(SV['a'] as List).contains(x)) (SV['a'] as List).add(x);
            }
            saveSV();
            toast(context, '${t('svDone')} · $n');
          }),
          b(t('share'), () {
            final ids = selIds();
            if (ids.isEmpty) return;
            final x = sa(ids.first);
            doShare('${ids.map((i) => txtFor(i, 'both')).join('\n\n')}\n— ${refRange(ids)}', 'a-${x[0]}-${x[1]}');
          }),
          b(t('img'), () {
            final ids = selIds();
            if (ids.isNotEmpty) ayImg(ids);
          }),
          IconButton(onPressed: endMulti, icon: const Ic('x', size: 18, color: Colors.white)),
        ]),
      ),
    );
  }
}

// ---------- meal alt yazısı ----------
class CapBox extends StatelessWidget {
  CapBox({super.key});
  @override
  Widget build(BuildContext context) {
    final i = PL.cur;
    final m = curMeal();
    final txt = PL.inBism ? (m?.bism ?? '') : mealTxt(i);
    if (txt.isEmpty) return const SizedBox();
    // telefonda büyük oynatıcı açıkken gizli (sitedeki gibi)
    if (MediaQuery.of(context).size.width <= 700 && S['plMin'] != true) return const SizedBox();
    final x = sa(i);
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      constraints: const BoxConstraints(maxHeight: 150),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: pal.card.withValues(alpha: .97),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.gold.withValues(alpha: .5)),
        boxShadow: const [BoxShadow(color: Color(0x30000000), blurRadius: 18)],
      ),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(PL.inBism ? 'بِسۡمِ ٱللَّهِ' : '${sn(x[0])} ${x[0]}:${x[1]}', style: ui(12, FontWeight.w600, gold3)),
          const SizedBox(height: 3),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(txt, key: ValueKey('${PL.inBism}$i'), style: book(15).copyWith(height: 1.5)),
          ),
        ]),
      ),
    );
  }
}

// ---------- oynatıcı ----------
class PlayerBox extends StatelessWidget {
  PlayerBox({super.key});

  @override
  Widget build(BuildContext context) {
    final i = PL.cur >= 0 ? PL.cur : (SEL >= 0 ? SEL : PFIRST[PAGE]);
    final x = sa(i);
    final bar = ValueListenableBuilder<double>(
      valueListenable: PL.prog,
      builder: (c, v, _) => LinearProgressIndicator(value: v, minHeight: 3, color: gold, backgroundColor: pal.line),
    );
    final deco = BoxDecoration(
      color: pal.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: pal.line),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 6))],
    );
    if (S['plMin'] == true) {
      return Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        clipBehavior: Clip.antiAlias,
        decoration: deco,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          bar,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(children: [
              IBtn('cup', size: 18, tip: t('plMax'), onTap: () {
                S['plMin'] = false;
                saveS();
                PL.ping();
              }),
              Expanded(child: Text('${sn(x[0])} ${x[0]}:${x[1]}', overflow: TextOverflow.ellipsis, style: ui(14, FontWeight.w700))),
              IBtn('nextT', size: 18, onTap: () => PL.skip(-1)),
              _big(20, 40),
              IBtn('prevT', size: 18, onTap: () => PL.skip(1)),
              IBtn('cc', size: 18, on: S['cap'] == true, tip: t('capT'), onTap: () {
                S['cap'] = !(S['cap'] == true);
                saveS();
                PL.ping();
              }),
              IBtn('x', size: 16, onTap: PL.close),
            ]),
          ),
        ]),
      );
    }
    const reps = ['1', '2', '3', '5', '10', 'inf'];
    String repLab(String v) => v == '1' ? t('none') : v == 'inf' ? t('inf') : '$v×';
    Widget opt(String l, Widget w) => SizedBox(
          width: 160,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l, style: ui(12, FontWeight.w500, pal.muted)),
            const SizedBox(height: 3),
            w,
          ]),
        );
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .62),
      clipBehavior: Clip.antiAlias,
      decoration: deco,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Ic('head', size: 16, color: pal.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Text('${sn(x[0])} ${x[0]}:${x[1]}${PL.inBism ? ' · بِسۡمِ ٱللَّهِ' : ''}',
                  overflow: TextOverflow.ellipsis, style: ui(15, FontWeight.w700)),
            ),
            IBtn('cdn', size: 18, tip: t('plMin'), onTap: () {
              S['plMin'] = true;
              saveS();
              PL.ping();
            }),
            IBtn('x', size: 16, onTap: PL.close),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(0, 4, 6, 4), child: ClipRRect(borderRadius: BorderRadius.circular(2), child: bar)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IBtn('nextT', onTap: () => PL.skip(-1)),
            const SizedBox(width: 10),
            _big(26, 54),
            const SizedBox(width: 10),
            IBtn('prevT', onTap: () => PL.skip(1)),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            opt(t('reciter'), dropdown<String>(recOf(S['rec'])[0], [for (final r in recOrder()) [r[0], recLbl(r)]], PL.setRec)),
            opt(t('speed'), dropdown<double>((S['rate'] as num).toDouble(), [for (final v in [.5, .75, 1.0, 1.25, 1.5, 2.0]) [v, '${v}x']], PL.setRate)),
            opt(t('rangeT'), dropdown<String>(S['range'], [['page', t('rgPage')], ['surah', t('rgSurah')], ['all', t('rgAll')]], PL.setRange)),
            opt(t('repAyah'), dropdown<String>('${S['repA']}', [for (final v in reps) [v, repLab(v)]], (v) {
              S['repA'] = v;
              saveS();
              PL.ping();
            })),
            opt(t('repRange'), dropdown<String>('${S['repR']}', [for (final v in reps) [v, repLab(v)]], (v) {
              S['repR'] = v;
              saveS();
              PL.ping();
            })),
          ]),
          const SizedBox(height: 6),
          Wrap(children: [
            _chk(t('follow'), S['follow'] == true, (v) => S['follow'] = v),
            _chk(t('capT'), S['cap'] == true, (v) => S['cap'] = v),
          ]),
          Align(alignment: Alignment.centerLeft, child: Btn(icon: 'list', label: t('plMake'), secondary: true, small: true, onTap: playlistModal)),
        ]),
      ),
    );
  }

  Widget _chk(String l, bool v, void Function(bool) f) => InkWell(
        onTap: () {
          f(!v);
          saveS();
          PL.ping();
        },
        child: Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Checkbox(value: v, onChanged: (x) {
              f(x == true);
              saveS();
              PL.ping();
            }),
            Text(l, style: ui(14)),
          ]),
        ),
      );

  Widget _big(double ic, double sz) => Material(
        color: pal.pri,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: PL.toggle,
          child: SizedBox(width: sz, height: sz, child: Center(child: plIcon(PL.playing, size: ic, color: Colors.white))),
        ),
      );
}
