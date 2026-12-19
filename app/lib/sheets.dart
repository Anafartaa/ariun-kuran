// Alt menüler ve pencereler: âyet menüsü, ayarlar, kaydet, kopyala, not, yedek, oynatma listesi, video, âyet görseli
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as dui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'g.dart';
import 'player.dart';
import 'read.dart';
import 'state.dart';
import 'theme.dart';

Map<String, dynamic> get SOC => CT['SOC'] as Map<String, dynamic>;
const SITE = 'https://kuransudar.com/';

void copyText(String s) {
  Clipboard.setData(ClipboardData(text: s));
  toast(ctx, t('copied'));
}

void doShare(String text, String hash) {
  final url = '$SITE#$hash';
  try {
    SharePlus.instance.share(ShareParams(text: '$text\n$url', subject: t('app')));
  } catch (_) {
    copyText('$text\n$url');
  }
}

Future<void> openURL(String u) async {
  try {
    await launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Future<void> shareFile(String name, String mime, Uint8List data) async {
  try {
    await SharePlus.instance.share(ShareParams(files: [XFile.fromData(data, mimeType: mime, name: name)], fileNameOverrides: [name]));
  } catch (_) {}
}

// ---------- ortak pencere ----------
Future<T?> modal<T>(String title, Widget Function(BuildContext, void Function(void Function())) body, {bool wide = false, Widget? titleIcon}) {
  return showModalBottomSheet<T>(
    context: ctx,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: pal.card,
    showDragHandle: true,
    constraints: BoxConstraints(maxWidth: wide ? 900 : 640),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (c) => ListenableBuilder(
      listenable: bus,
      builder: (c, _) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                if (titleIcon != null) ...[titleIcon, const SizedBox(width: 8)],
                Expanded(child: Text(title, style: ui(17, FontWeight.w700))),
                IBtn('x', onTap: () => Navigator.of(c).pop()),
              ]),
              const SizedBox(height: 8),
              body(c, set),
            ]),
          ),
        ),
      ),
    ),
  );
}

void closeTop() {
  final n = navKey.currentState;
  if (n != null && n.canPop()) n.pop();
}

Widget lbl(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
    child: Text(s.toUpperCase(), style: ui(12, FontWeight.w600, pal.muted).copyWith(letterSpacing: .8)));

/// Sitedeki .seg (bölümlü seçici)
class Seg extends StatelessWidget {
  final List<List<String>> items; // [değer, etiket]
  final String value;
  final void Function(String) onTap;
  const Seg({super.key, required this.items, required this.value, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: pal.paper2, borderRadius: BorderRadius.circular(10), border: Border.all(color: pal.line)),
        child: Row(children: [
          for (final x in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(x[0]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: x[0] == value ? pal.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: x[0] == value ? const [BoxShadow(color: Color(0x1A000000), blurRadius: 3, offset: Offset(0, 1))] : null),
                  child: Text(x[1],
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: ui(13.5, x[0] == value ? FontWeight.w600 : FontWeight.w500, x[0] == value ? pal.pri : pal.ink2)),
                ),
              ),
            ),
        ]),
      );
}

/// Sitedeki .step (− değer +)
Widget stepper(String val, VoidCallback minus, VoidCallback plus) => Container(
      decoration: BoxDecoration(color: pal.paper2, borderRadius: BorderRadius.circular(10), border: Border.all(color: pal.line)),
      child: Row(children: [
        IconButton(onPressed: minus, icon: Text('−', style: ui(20, FontWeight.w500))),
        Expanded(child: Text(val, textAlign: TextAlign.center, style: ui(15, FontWeight.w600))),
        IconButton(onPressed: plus, icon: Text('+', style: ui(20, FontWeight.w500))),
      ]),
    );

/// Açılır seçici (select)
Widget dropdown<T>(T value, List<List<dynamic>> items, void Function(T) onChanged, {bool expand = true}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: pal.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: pal.line)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: items.any((x) => x[0] == value) ? value : null,
          isExpanded: expand,
          dropdownColor: pal.card,
          borderRadius: BorderRadius.circular(10),
          style: ui(14.5),
          icon: Ic('cdn', size: 16, color: pal.muted),
          items: [for (final x in items) DropdownMenuItem<T>(value: x[0] as T, child: Text(x[1] as String, overflow: TextOverflow.ellipsis))],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );

// ---------- âyet menüsü ----------
void openSheet(int i) {
  SEL = i;
  bus.ping();
  modal('', (c, set) {
    final x = sa(i);
    final sv = (SV['a'] as List).contains(i);
    Widget act(String icon, String label, VoidCallback f, {bool on = false}) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: f,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
                color: on ? pal.hl : pal.paper2, borderRadius: BorderRadius.circular(12), border: Border.all(color: pal.line)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Ic(icon, size: 20, color: pal.gold),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: ui(11.5, FontWeight.w500).copyWith(height: 1.15)),
            ]),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${sn(x[0])} · ${x[0]}:${x[1]}', style: ui(16, FontWeight.w700)),
      const SizedBox(height: 6),
      Text.rich(
        TextSpan(children: [TextSpan(text: '${Dt[i]} '), TextSpan(text: arD(x[1]), style: const TextStyle(color: gold2))]),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        style: ar(arFs * .9, null, 2.1),
      ),
      Padding(padding: const EdgeInsets.only(top: 10), child: MealText(i)),
      if (NOTES['$i'] != null)
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: pal.gold, width: 3))),
          child: Text(NOTES['$i'], style: book(14)),
        ),
      const SizedBox(height: 14),
      GridView.count(
        crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.05,
        children: [
          act('play', t('play'), () {
            closeTop();
            PL.playFrom(i);
          }),
          act('copy', t('copy'), () {
            closeTop();
            copyModal();
          }),
          act('star', sv ? t('unsave') : t('save'), () {
            final a = SV['a'] as List;
            if (sv) {
              a.remove(i);
            } else {
              a.add(i);
            }
            saveSV();
            set(() {});
          }, on: sv),
          act('share', t('share'), () {
            doShare('${Dt[i]}\n${mealTxt(i)}\n— ${sn(x[0])} ${x[0]}:${x[1]}', 'a-${x[0]}-${x[1]}');
          }),
          act('img', t('img'), () {
            closeTop();
            ayImg([i]);
          }),
          act('note', t('note'), () {
            closeTop();
            noteModal(i);
          }),
          act('bm', t('bmHere'), () {
            setBM(i);
            closeTop();
            toast(ctx, t('bmSet'));
          }),
          if (VIEW == 'read')
            act('sel', t('multi'), () {
              closeTop();
              startMulti(i);
            })
          else
            act('book', t('read'), () {
              closeTop();
              goAyah(i);
            }),
        ],
      ),
    ]);
  });
}

// ---------- kaydet ----------
void svAdd(String k) {
  final i = SEL >= 0 ? SEL : PFIRST[PAGE];
  void add(String key, int v) {
    final l = SV[key] as List;
    if (!l.contains(v)) l.add(v);
  }

  if (k == 'p') {
    add('p', PAGE);
  } else if (k == 'a') {
    if (MSEL != null && MSEL!.isNotEmpty) {
      for (final x in MSEL!) {
        add('a', x);
      }
    } else if (SEL >= 0) {
      add('a', SEL);
    }
  } else if (k == 's') {
    add('s', SUR[i] + 1);
  } else {
    add('j', J[i]);
  }
  saveSV();
  toast(ctx, t('svDone'));
}

void saveMenu() {
  final i = SEL >= 0 ? SEL : PFIRST[PAGE];
  final s = sa(i)[0];
  modal(t('saveT'), (c, set) {
    Widget b(String icon, String label, String k, {bool dis = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Opacity(
            opacity: dis ? .5 : 1,
            child: Btn(icon: icon, label: label, secondary: true, onTap: dis ? null : () {
              svAdd(k);
              closeTop();
            }),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      b('book', '${t('svPage')} · $PAGE', 'p'),
      b('star', '${t('svAyah')}${SEL >= 0 ? ' · ${sa(SEL).join(':')}' : ''}', 'a', dis: SEL < 0 && !(MSEL != null && MSEL!.isNotEmpty)),
      b('list', '${t('svSurah')} · ${sn(s)}', 's'),
      b('layers', '${t('svJuz')} · ${J[i]}', 'j'),
      const SizedBox(height: 6),
      Align(alignment: Alignment.centerRight, child: Btn(label: t('saved'), onTap: () {
        closeTop();
        show('saved');
      })),
    ]);
  });
}

// ---------- not ----------
void noteModal(int i) {
  final x = sa(i);
  final tc = TextEditingController(text: NOTES['$i'] ?? '');
  modal('${t('note')} · ${sn(x[0])} ${x[0]}:${x[1]}', (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: tc, autofocus: true, minLines: 5, maxLines: 12, style: book(15),
          decoration: InputDecoration(hintText: t('notePh'), border: const OutlineInputBorder(), filled: true, fillColor: pal.paper),
        ),
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
          if (NOTES['$i'] != null)
            Btn(label: t('del'), bg: danger, fg: Colors.white, onTap: () {
              NOTES.remove('$i');
              LS.set('notes', NOTES);
              closeTop();
              bus.ping();
            }),
          Btn(label: t('cancel'), secondary: true, onTap: closeTop),
          Btn(label: t('ok'), onTap: () {
            final v = tc.text.trim();
            if (v.isNotEmpty) {
              NOTES['$i'] = v;
            } else {
              NOTES.remove('$i');
            }
            LS.set('notes', NOTES);
            closeTop();
            bus.ping();
          }),
        ]),
      ]));
}

// ---------- kopyala / dışa aktar ----------
String txtFor(int i, String c) {
  final a = sa(i)[1];
  final m = mealTxt(i);
  return c == 'ar' ? '${Dt[i]} ﴿${arD(a)}﴾' : c == 'meal' ? '$a. $m' : '${Dt[i]} ﴿${arD(a)}﴾\n$a. $m';
}

String tabFor(List<int> ids) {
  final head = [t('surah'), t('ayah'), 'Arabic', ...MEALS.map((m) => m.name)].join('\t');
  return '$head\n${ids.map((i) {
    final x = sa(i);
    return [sn(x[0]), '${x[0]}:${x[1]}', Dt[i], ...MEALS.map((m) => (i < m.arr.length ? m.arr[i] : '').replaceAll(RegExp(r'\s+'), ' '))].join('\t');
  }).join('\n')}';
}

void doCopy(String scope, String c) {
  final ids = scope == 'sel' ? selIds() : pageIds();
  if (ids.isEmpty) return;
  copyText(c == 'tab' ? tabFor(ids) : '${ids.map((i) => txtFor(i, c)).join(c == 'ar' ? ' ' : '\n\n')}\n— ${refRange(ids)}');
}

String _esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
String _csv(String v) => '"${v.replaceAll('"', '""')}"';

void doExport(String kind, String fmt) {
  List<int> ids;
  String title;
  if (kind == 'notes') {
    ids = NOTES.keys.map(int.parse).toList()..sort();
    title = t('notes');
  } else if (kind == 'sel') {
    ids = selIds();
    title = ids.isEmpty ? '' : refRange(ids);
  } else {
    ids = pageIds();
    title = '${t('page')} $PAGE';
  }
  if (ids.isEmpty) return;
  final wn = kind == 'notes';
  final stamp = DateTime.now().toIso8601String().substring(0, 10);
  String ref(int i) {
    final x = sa(i);
    return '${sn(x[0])} ${x[0]}:${x[1]}';
  }

  String ml(Meal m, int i) => i < m.arr.length ? m.arr[i] : '';
  if (fmt == 'csv') {
    final head = [t('ayah'), 'Arabic', ...MEALS.map((m) => m.name), if (wn) t('note')].map(_csv).join(',');
    final body = ids.map((i) => [ref(i), Dt[i], ...MEALS.map((m) => ml(m, i)), if (wn) (NOTES['$i'] ?? '') as String].map(_csv).join(',')).join('\r\n');
    shareFile('kuransudar-$kind-$stamp.csv', 'text/csv', Uint8List.fromList(utf8.encode('\uFEFF$head\r\n$body')));
  } else {
    final rows = ids.map((i) =>
        '<tr><td>${_esc(ref(i))}</td><td class="ar">${_esc(Dt[i])}</td>${MEALS.map((m) => '<td>${_esc(ml(m, i))}</td>').join()}${wn ? '<td>${_esc((NOTES['$i'] ?? '') as String)}</td>' : ''}</tr>').join();
    final html = '<html xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:w="urn:schemas-microsoft-com:office:word"><head><meta charset="utf-8"><title>${_esc(title)}</title>'
        '<style>body{font-family:Calibri,Arial}td,th{border:1px solid #999;padding:6px;vertical-align:top}.ar{font-family:\'Traditional Arabic\',\'Amiri\',serif;font-size:18pt;direction:rtl;text-align:right}table{border-collapse:collapse;width:100%}</style></head>'
        '<body><h2>${_esc(t('app'))} — ${_esc(title)}</h2><table><tr><th>${_esc(t('ayah'))}</th><th>Arabic</th>${MEALS.map((m) => '<th>${_esc(m.name)}</th>').join()}${wn ? '<th>${_esc(t('note'))}</th>' : ''}</tr>$rows</table></body></html>';
    shareFile('kuransudar-$kind-$stamp.doc', 'application/msword', Uint8List.fromList(utf8.encode(html)));
  }
}

void copyModal() {
  final hasSel = (MSEL != null && MSEL!.isNotEmpty) || SEL >= 0;
  final lab = MSEL != null && MSEL!.isNotEmpty ? '${MSEL!.length} ${t('nsel')}' : SEL >= 0 ? sa(SEL).join(':') : '';
  const opts = ['ar', 'meal', 'both', 'tab'];
  String nm(String c) => t(c == 'ar' ? 'cAr' : c == 'meal' ? 'cMeal' : c == 'both' ? 'cBoth' : 'cTab');
  Widget grid(String scope, bool en) => Column(children: [
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 3.6,
          children: [
            for (final c in opts)
              Opacity(opacity: en ? 1 : .5, child: Btn(label: nm(c), secondary: true, small: true, onTap: en ? () {
                doCopy(scope, c);
                closeTop();
              } : null)),
            Opacity(opacity: en ? 1 : .5, child: Btn(icon: 'dl', label: t('exWord'), secondary: true, small: true, onTap: en ? () => doExport(scope, 'word') : null)),
            Opacity(opacity: en ? 1 : .5, child: Btn(icon: 'dl', label: t('exExcel'), secondary: true, small: true, onTap: en ? () => doExport(scope, 'csv') : null)),
          ],
        ),
      ]);
  modal(t('copyT'), (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        lbl('${t('scopeSel')}${lab.isNotEmpty ? ' · $lab' : ''}'),
        grid('sel', hasSel),
        lbl('${t('scopePage')} · $PAGE'),
        grid('page', true),
      ]));
}

// ---------- ayarlar ----------
const FONTN = {'qcf': 'Mushaf (KFGQPC)', 'amiri': 'Amiri Quran', 'sch': 'Scheherazade New', 'amiri2': 'Amiri'};

void settingsModal() {
  void st(String k, num d) {
    const lim = {'fs': [50, 220], 'lh': [1.4, 3.4], 'mfs': [12, 28]};
    final l = lim[k]!;
    S[k] = ((((S[k] as num) + d).clamp(l[0], l[1])) * 10).round() / 10;
    if (k != 'lh') S[k] = (S[k] as num).round();
    saveS();
    bus.ping();
  }

  Widget tog(String k) => Seg(
      items: [['1', t('on')], ['0', t('off')]],
      value: S[k] == true ? '1' : '0',
      onTap: (v) {
        S[k] = v == '1';
        saveS();
        bus.ping();
      });
  Widget sm(String s) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(s, style: ui(13, FontWeight.w400, pal.muted)));
  const th = [['light', Color(0xFFFFFAF0)], ['dark', Color(0xFF151D19)], ['sepia', Color(0xFFF5E9CF)], ['classic', Color(0xFF0B4A3B)]];
  modal(t('settings'), (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        lbl(t('lang')),
        Seg(items: [for (final l in LANGS) [l, LANGN[l]!]], value: lang, onTap: setLang),
        lbl(t('theme')),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final x in th)
            ChoiceChip(
              selected: S['theme'] == x[0],
              showCheckmark: false,
              avatar: Container(width: 16, height: 16, decoration: BoxDecoration(color: x[1] as Color, shape: BoxShape.circle, border: Border.all(color: pal.line))),
              label: Text(t(x[0] as String), style: ui(14)),
              onSelected: (_) {
                S['theme'] = x[0];
                saveS();
                bus.ping();
              },
            ),
        ]),
        lbl(t('quran')),
        sm(t('musL')),
        Seg(items: [['med', t('musMed')], ['tr', t('musTr')]], value: isTR() ? 'tr' : 'med', onTap: (v) async {
          if (!await setMus(v)) toast(ctx, t('musErr'));
        }),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [sm(t('afs')), stepper('${S['fs']}%', () => st('fs', -10), () => st('fs', 10))])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            sm(t('alh')), stepper((S['lh'] as num).toStringAsFixed(1), () => st('lh', -.1), () => st('lh', .1))
          ])),
        ]),
        const SizedBox(height: 12),
        sm(t('afont')),
        dropdown<String>(S['font'], [for (final e in FONTN.entries) [e.key, e.value]], (v) {
          S['font'] = v;
          saveS();
          bus.ping();
        }),
        const SizedBox(height: 12),
        sm(t('qcfL')),
        tog('qcf'),
        const SizedBox(height: 12),
        sm(t('flip')),
        tog('flip'),
        lbl(t('meal')),
        dropdown<String>(curMealId(), mealChoices(), (v) {
          S['meal'] = v;
          saveS();
          if (EXTRA_MEALS.any((x) => x['id'] == v)) loadMeal(v);
          bus.ping();
        }),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [sm(t('mfs')), stepper('${S['mfs']}px', () => st('mfs', -1), () => st('mfs', 1))])),
          const Expanded(child: SizedBox()),
        ]),
        const SizedBox(height: 18),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Btn(icon: 'sv', label: t('backup'), secondary: true, onTap: backupModal),
          Btn(label: t('reset'), secondary: true, onTap: () {
            final keep = {'lang': S['lang'], 'view': S['view'], 'meal': S['meal'], 'rec': S['rec'], 'mus': S['mus'], 'setV': S['setV']};
            S = {...DEF, ...keep};
            saveS();
            bus.ping();
          }),
        ]),
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerLeft, child: Btn(icon: 'trash', label: t('wipe'), bg: danger, fg: Colors.white, onTap: wipeModal)),
      ]));
}

void setLang(String l) {
  S['lang'] = l;
  saveS();
  final id = (S['meal'] as String).isNotEmpty ? S['meal'] : l;
  if (EXTRA_MEALS.any((e) => e['id'] == id)) loadMeal(id);
  bus.ping();
}

// ---------- yedek ----------
String backupData() => jsonEncode({'v': 2, 'sv': SV, 'notes': NOTES, 'bm': BM, 'read': READ, 'last': LAST, 'pls': PLS});

void restoreFrom(String txt) {
  try {
    final o = jsonDecode(txt) as Map<String, dynamic>;
    if (o['sv'] != null) {
      SV = {'p': [], 'a': [], 's': [], 'j': [], ...Map<String, dynamic>.from(o['sv'])};
    } else if (o['saved'] is List) {
      SV['a'] = o['saved'];
    }
    if (o['notes'] != null) NOTES = Map<String, dynamic>.from(o['notes']);
    if (o.containsKey('bm')) BM = o['bm'] == null ? null : Map<String, dynamic>.from(o['bm']);
    if (o['read'] is String) READ = o['read'];
    if (o['last'] != null) LAST = (o['last'] as num).toInt();
    if (o['pls'] is List) PLS = List.from(o['pls']);
    saveSV();
    LS.set('notes', NOTES);
    LS.set('bm', BM);
    LS.set('read', READ);
    LS.set('last', LAST);
    LS.set('pls', PLS);
    closeTop();
    toast(ctx, t('restored'));
    bus.ping();
  } catch (_) {
    toast(ctx, t('impErr'));
  }
}

void backupModal() {
  final tc = TextEditingController(text: backupData());
  modal(t('backup'), (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('backupH'), style: ui(14, FontWeight.w400, pal.muted)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          Btn(icon: 'dl', label: t('dlFile'), onTap: () => shareFile('kuransudar-backup-${DateTime.now().toIso8601String().substring(0, 10)}.json', 'application/json', Uint8List.fromList(utf8.encode(backupData())))),
          Btn(icon: 'copy', label: t('copy'), secondary: true, onTap: () => copyText(tc.text)),
        ]),
        const SizedBox(height: 10),
        TextField(controller: tc, minLines: 5, maxLines: 8, style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: InputDecoration(border: const OutlineInputBorder(), filled: true, fillColor: pal.paper, hintText: t('paste'))),
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerRight, child: Btn(label: t('restore'), onTap: () => restoreFrom(tc.text))),
      ]));
}

void wipeModal() {
  modal(t('wipe'), (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('wipeQ'), style: book(15)),
        const SizedBox(height: 14),
        Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
          Btn(label: t('cancel'), secondary: true, onTap: closeTop),
          Btn(icon: 'trash', label: t('del'), bg: danger, fg: Colors.white, onTap: () {
            for (final k in LS.keys().toList()) {
              LS.remove(k);
            }
            S = {...DEF, 'mus': 'tr', 'setV': 2};
            SV = {'p': [], 'a': [], 's': [], 'j': []};
            NOTES = {};
            BM = null;
            LAST = 1;
            READ = '';
            PLS = [];
            saveS();
            final n = navKey.currentState;
            n?.popUntil((r) => r.isFirst);
            toast(ctx, t('wipeDone'));
            bus.ping();
          }),
        ]),
      ]));
}

// ---------- daha fazla ----------
void moreMenu() {
  modal(t('app'), (c, set) {
    Widget it(String icon, String label, VoidCallback f, {bool on = false}) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: f,
          child: Container(
            decoration: BoxDecoration(color: on ? pal.hl : pal.paper2, borderRadius: BorderRadius.circular(12), border: Border.all(color: pal.line)),
            padding: const EdgeInsets.all(8),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Ic(icon, size: 22, color: pal.gold),
              const SizedBox(height: 5),
              Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: ui(12.5, FontWeight.w500)),
            ]),
          ),
        );
    void go(VoidCallback f) {
      closeTop();
      f();
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Seg(items: [for (final l in LANGS) [l, LANGN[l]!]], value: lang, onTap: setLang),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.3,
        children: [
          it('bm', t('bmHere'), () => go(() {
                setBM(SEL >= 0 && onPage(SEL) ? SEL : PFIRST[PAGE]);
                toast(ctx, t('bmSet'));
              })),
          it('star', t('saveT'), () => go(saveMenu)),
          it('star', t('saved'), () => go(() => show('saved'))),
          it('note', t('notes'), () => go(() => show('notes'))),
          it('copy', t('copy'), () => go(copyModal)),
          it('share', t('share'), () => go(() => doShare('${t('app')} — ${t('page')} $PAGE', 'p-$PAGE'))),
          it('sel', t('multi'), () => go(() {
                if (MSEL != null) {
                  endMulti();
                } else {
                  if (VIEW != 'read') goPage(PAGE);
                  startMulti();
                }
              })),
          it('hz', t('hz'), () => go(toggleHifz), on: S['hifz'] == true),
          it('list', t('plist'), () => go(playlistModal)),
          it('set', t('settings'), () => go(settingsModal)),
        ],
      ),
    ]);
  });
}

// ---------- oynatma listesi ----------
void playlistModal() {
  String tab = 's';
  final picked = <int>{};
  final pf = TextEditingController(text: '$PAGE'), pt = TextEditingController(text: '$PAGE');
  int s0 = sa(SEL >= 0 ? SEL : PFIRST[PAGE])[0];
  final af = TextEditingController(text: '1'), at = TextEditingController(text: '${C[s0 - 1]}');
  final nm = TextEditingController();
  Widget num(String l, TextEditingController c) => Expanded(
        child: TextField(controller: c, keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l, border: const OutlineInputBorder(), isDense: true)),
      );
  List<int> collect() => plCollect(tab, picked, int.tryParse(tab == 'p' ? pf.text : af.text) ?? 1,
      int.tryParse(tab == 'p' ? pt.text : at.text) ?? 1, s0);
  modal(t('plist'), (c, set) {
    Widget body;
    if (tab == 's' || tab == 'j') {
      final n = tab == 's' ? 114 : 30;
      body = SizedBox(
        height: 300,
        child: ListView.builder(
          itemCount: n,
          itemBuilder: (c, k) => CheckboxListTile(
            dense: true,
            value: picked.contains(k + 1),
            title: Text(tab == 's' ? '${k + 1}. ${sn(k + 1)}' : '${t('juz')} ${k + 1}', style: ui(14)),
            onChanged: (v) => set(() => v == true ? picked.add(k + 1) : picked.remove(k + 1)),
          ),
        ),
      );
    } else if (tab == 'p') {
      body = Row(children: [num(t('plFrom'), pf), const SizedBox(width: 10), num(t('plTo'), pt)]);
    } else {
      body = Column(children: [
        dropdown<int>(s0, [for (int k = 1; k <= 114; k++) [k, '$k. ${sn(k)}']], (v) => set(() {
              s0 = v;
              at.text = '${C[v - 1]}';
            })),
        const SizedBox(height: 8),
        Row(children: [num(t('plFrom'), af), const SizedBox(width: 10), num(t('plTo'), at)]),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (PLS.isNotEmpty) ...[
        lbl(t('plFav')),
        for (int k = 0; k < PLS.length; k++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Expanded(child: Text.rich(TextSpan(children: [
                TextSpan(text: '${PLS[k]['n']} ', style: ui(15)),
                TextSpan(text: '(${(PLS[k]['q'] as List).length})', style: ui(13, FontWeight.w400, pal.muted)),
              ]))),
              IBtn('play', onTap: () {
                closeTop();
                PL.playQueue(List<int>.from(PLS[k]['q']));
              }),
              IBtn('trash', onTap: () {
                PLS.removeAt(k);
                LS.set('pls', PLS);
                set(() {});
              }),
            ]),
          ),
      ],
      lbl(t('plMake')),
      Seg(items: [['s', t('tSurahs')], ['j', t('tJuzs')], ['p', t('tPages')], ['a', t('plAyR')]], value: tab, onTap: (v) => set(() {
            tab = v;
            picked.clear();
          })),
      const SizedBox(height: 10),
      body,
      const SizedBox(height: 12),
      TextField(controller: nm, decoration: InputDecoration(hintText: t('plName'), border: const OutlineInputBorder(), isDense: true)),
      const SizedBox(height: 12),
      Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
        Btn(label: t('ok'), secondary: true, onTap: () {
          final q = collect();
          if (q.isEmpty) {
            toast(ctx, t('plEmpty'));
            return;
          }
          final n = nm.text.trim().isEmpty ? '${t('plist')} ${PLS.length + 1}' : nm.text.trim();
          PLS.add({'n': n, 'q': q});
          LS.set('pls', PLS);
          set(() {});
        }),
        Btn(icon: 'play', label: t('play'), onTap: () {
          final q = collect();
          if (q.isEmpty) {
            toast(ctx, t('plEmpty'));
            return;
          }
          closeTop();
          PL.playQueue(q);
        }),
      ]),
    ]);
  });
}

// ---------- YouTube ----------
void ytModal(int s) {
  final v = s > 0 ? YTV['$s'] as String? : null;
  if (PL.playing) PL.stop();
  final watch = v != null ? 'https://www.youtube.com/watch?v=$v&list=${SOC['ytl']}' : SOC['yt'] as String;
  if (kIsWeb) {
    openURL(watch);
    return;
  }
  final src = v != null
      ? 'https://www.youtube-nocookie.com/embed/$v?autoplay=1&rel=0&playsinline=1'
      : 'https://www.youtube-nocookie.com/embed/videoseries?list=${SOC['ytl']}&rel=0&playsinline=1';
  final wc = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.black)
    ..loadHtmlString(
        '<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1"><style>html,body{margin:0;height:100%;background:#000}iframe{border:0;width:100%;height:100%}</style></head>'
        '<body><iframe src="$src" allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe></body></html>',
        baseUrl: SITE);
  modal(v != null ? '$s. ${sn(s)}' : t('vid'), (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(borderRadius: BorderRadius.circular(10), child: AspectRatio(aspectRatio: 16 / 9, child: WebViewWidget(controller: wc))),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerRight, child: Btn(icon: 'yt', label: t('ytOpen'), secondary: true, onTap: () => openURL(watch))),
      ]), wide: true, titleIcon: const Ic('yt', size: 18, color: Color(0xFFE53935)));
}

// ---------- âyet görseli ----------
const IMGF = {'11': 1080.0, '45': 1350.0, '916': 1920.0};
Map<String, dynamic> get IMGST => CT['IMGST'] as Map<String, dynamic>;
Color _hex(String h) => Color(int.parse('FF${h.substring(1)}', radix: 16));

List<String> _wrap(List<String> words, double maxW, TextStyle st, TextDirection dir) {
  final lines = <String>[];
  var cur = '';
  double w(String s) => (TextPainter(text: TextSpan(text: s, style: st), textDirection: dir)..layout()).width;
  for (final x in words) {
    final tr = cur.isEmpty ? x : '$cur $x';
    if (cur.isNotEmpty && w(tr) > maxW) {
      lines.add(cur);
      cur = x;
    } else {
      cur = tr;
    }
  }
  if (cur.isNotEmpty) lines.add(cur);
  return lines;
}

Future<Uint8List?> drawImg(List<int> ids, Map<String, String> o) async {
  const W = 1080.0;
  final H = IMGF[o['f']] ?? 1350.0;
  final st = (IMGST[o['c']] ?? IMGST['navy']) as Map;
  final s1 = sa(ids.first)[0];
  final arTxt = ids.map((i) => '${Dt[i]} ﴿${arD(sa(i)[1])}﴾').join(' ');
  final ml = <List>[];
  for (final i in ids) {
    final m = mealTxt(i);
    if (m.isNotEmpty && !ml.any((x) => x[1] == m)) ml.add([sa(i)[1], m]);
  }
  final mlTxt = ml.map((x) => ids.length > 1 ? '(${x[0]}) ${x[1]}' : x[1]).join(' ');
  final ttl = '${sn(s1)} · ${refRange(ids).replaceFirst('${sn(s1)} ', '')}';
  final brand = lang == 'en' ? 'Kuran Sudar' : 'Куран Судар';
  final rec = dui.PictureRecorder();
  final c = Canvas(rec, const Rect.fromLTWH(0, 0, W, 1920));
  final bg = (st['bg'] as List).map((x) => _hex(x)).toList();
  c.drawRect(Rect.fromLTWH(0, 0, W, H), Paint()..shader = dui.Gradient.linear(Offset.zero, Offset(W, H), bg));
  const M = 48.0;
  final fr = _hex(st['fr']);
  c.drawRect(Rect.fromLTWH(M, M, W - 2 * M, H - 2 * M), Paint()..color = fr..style = PaintingStyle.stroke..strokeWidth = 3);
  c.drawRect(Rect.fromLTWH(M + 12, M + 12, W - 2 * M - 24, H - 2 * M - 24), Paint()..color = fr..style = PaintingStyle.stroke..strokeWidth = 1.2);
  for (final p in [const Offset(M, M), Offset(W - M, M), Offset(M, H - M), Offset(W - M, H - M)]) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(.785398);
    c.drawRect(const Rect.fromLTWH(-11, -11, 22, 22), Paint()..color = fr);
    c.restore();
  }
  void text(String s, TextStyle ts, double y, {TextDirection d = TextDirection.ltr, double baseK = .8}) {
    final tp = TextPainter(text: TextSpan(text: s, style: ts), textDirection: d, textAlign: TextAlign.center)..layout();
    tp.paint(c, Offset((W - tp.width) / 2, y - tp.height * baseK));
  }

  text(ttl, TextStyle(fontFamily: fDisp, fontWeight: FontWeight.w600, fontSize: 46, color: _hex(st['sub'])), M + 92);
  c.drawRect(Rect.fromLTWH(W / 2 - 60, M + 116, 120, 2), Paint()..color = _hex(st['sub']));
  text('$brand · kuransudar.com', TextStyle(fontFamily: fUi, fontWeight: FontWeight.w500, fontSize: 28, color: _hex(st['ft'])), H - M - 44);
  final top = M + 160, bot = H - M - 100, avail = bot - top, maxW = W - 2 * M - 110;
  final isAr = RegExp(r'[\u0621-\u064A\u0671-\u06D3]');
  final arW = <String>[];
  for (final w in arTxt.split(RegExp(r'\s+'))) {
    if (arW.isNotEmpty && !isAr.hasMatch(w) && !w.startsWith('﴿')) {
      arW[arW.length - 1] += ' $w';
    } else {
      arW.add(w);
    }
  }
  final mlW = mlTxt.split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
  late double af, mf, alh, mlh, gap, h;
  late List<String> al, mlL;
  for (double k = 1.6; k >= .34; k -= .03) {
    af = (66 * k).roundToDouble();
    mf = (38 * (k * 1.15 < 1.3 ? k * 1.15 : 1.3)).roundToDouble();
    al = _wrap(arW, maxW, TextStyle(fontFamily: fAr, fontSize: af), TextDirection.rtl);
    mlL = mlW.isEmpty ? [] : _wrap(mlW, maxW, TextStyle(fontFamily: fBook, fontSize: mf), TextDirection.ltr);
    alh = af * 2.05;
    mlh = mf * 1.5;
    gap = mlL.isNotEmpty ? (af * .9 > 40 ? af * .9 : 40) : 0;
    h = al.length * alh + gap + mlL.length * mlh;
    if (h <= avail) break;
  }
  var y = top + (avail - h > 0 ? (avail - h) / 2 : 0);
  for (final l in al) {
    final tp = TextPainter(
        text: TextSpan(text: l, style: TextStyle(fontFamily: fAr, fontSize: af, color: _hex(st['ar']), height: 1)),
        textDirection: TextDirection.rtl)
      ..layout();
    tp.paint(c, Offset((W - tp.width) / 2, y + alh * .68 - tp.height * .75));
    y += alh;
  }
  if (mlL.isNotEmpty) {
    y += gap / 2;
    c.drawRect(Rect.fromLTWH(W / 2 - 90, y - 1, 180, 1.5), Paint()..color = fr.withValues(alpha: .6));
    y += gap / 2;
    for (final l in mlL) {
      final tp = TextPainter(
          text: TextSpan(text: l, style: TextStyle(fontFamily: fBook, fontSize: mf, color: _hex(st['ml']), height: 1)),
          textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(c, Offset((W - tp.width) / 2, y + mlh * .72 - tp.height * .8));
      y += mlh;
    }
  }
  final img = await rec.endRecording().toImage(W.toInt(), H.toInt());
  final bd = await img.toByteData(format: dui.ImageByteFormat.png);
  return bd?.buffer.asUint8List();
}

void ayImg(List<int> ids0) {
  final ids = [...ids0]..sort();
  final f = ids.where((i) => SUR[i] == SUR[ids.first]).toList();
  if (f.length > 12) {
    toast(ctx, t('imgLong'));
    return;
  }
  final o = {'f': '45', 'c': 'navy', ...Map<String, String>.from((LS.get('imgo', {}) as Map).map((k, v) => MapEntry('$k', '$v')))};
  Uint8List? png;
  Future<Uint8List?>? job;
  String key = '';
  final x = sa(f.first), y = sa(f.last);
  final nm = 'kuransudar-${x[0]}-${x[1]}${f.length > 1 ? '-${y[1]}' : ''}.png';
  modal('${t('imgT')} · ${refRange(f)}', (c, set) {
    final k = '${o['f']}${o['c']}';
    if (k != key) {
      key = k;
      png = null;
      job = drawImg(f, o)..then((b) {
          if (key == k) set(() => png = b);
        });
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: AspectRatio(
            aspectRatio: 1080 / IMGF[o['f']]!,
            child: png == null
                ? Container(color: pal.paper2, alignment: Alignment.center, child: const CircularProgressIndicator())
                : ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(png!, gaplessPlayback: true)),
          ),
        ),
      ),
      lbl(t('imgFmt')),
      Seg(items: const [['11', '1:1'], ['45', '4:5'], ['916', '9:16']], value: o['f']!, onTap: (v) {
        o['f'] = v;
        LS.set('imgo', o);
        set(() {});
      }),
      lbl(t('imgSt')),
      Seg(items: [['navy', t('stNavy')], ['paper', t('stPaper')], ['green', t('stGreen')]], value: o['c']!, onTap: (v) {
        o['c'] = v;
        LS.set('imgo', o);
        set(() {});
      }),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [
        Btn(icon: 'share', label: t('imgSh'), onTap: () async {
          final b = png ?? await job;
          if (b != null) shareFile(nm, 'image/png', b);
        }),
        Btn(icon: 'dl', label: t('imgDl'), secondary: true, onTap: () async {
          final b = png ?? await job;
          if (b != null) shareFile(nm, 'image/png', b);
        }),
      ]),
    ]);
  }, wide: true);
}
