// Elifba (sitedeki src/elifba.js v8): müfredat → ders → alt sayfa, görüntüleyici, örnekler Kur'an metninden
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'g.dart';
import 'lists.dart';
import 'misc.dart';
import 'player.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';

List get ELIFBA => CT['ELIFBA'] as List;
List<String> get LETTERS => List<String>.from(CT['LETTERS'] as List);
Map get ELF_T => CT['ELF_T'] as Map;
String get NONJOIN => (CT['NONJOIN'] is String) ? CT['NONJOIN'] as String : (CT['NONJOIN'] as List).join();
String lname(int k) {
  final m = CT['LNAME'] as Map;
  final l = (m[lang] ?? m['mn']) as List;
  return k >= 0 && k < l.length ? l[k] as String : '';
}

String eT(String k) => L(ELF_T[k]);

// İşaretler: \u0001…\u0002 kırmızı (kural yeri), \u0003…\u0004 âyet no rengi
const HL0 = '\u0001', HL1 = '\u0002', AM0 = '\u0003', AM1 = '\u0004';

Map<String, dynamic> ELFP = {};
bool _elInit = false;
void _elLoad() {
  if (_elInit) return;
  _elInit = true;
  ELFP = Map<String, dynamic>.from(LS.get('elf', {}) as Map);
  final p = Map<String, dynamic>.from(LS.get('elfpos', {}) as Map);
  ELS = {'les': p['les'] ?? 1, 'sub': p['sub'] ?? 0};
  final l = ELS['les'] as int;
  if (l < 0 || l >= ELIFBA.length || ELIFBA[l]['part'] != null) ELS['les'] = 1;
}

List<String> formsOf(String ch) {
  const z = '\u200d';
  final nj = NONJOIN.contains(ch);
  return [ch, nj ? ch : ch + z, nj ? z + ch : z + ch + z, z + ch];
}

final AR_NAMES = 'ألف باء تاء ثاء جيم حاء خاء دال ذال راء زاي سين شين صاد ضاد طاء ظاء عين غين فاء قاف كاف لام ميم نون هاء واو ياء'.split(' ');
const HEAVY = 'خصضغطقظ';
const SIMILAR = [['ب', 'ت', 'ث', 'ن', 'ي'], ['ج', 'ح', 'خ'], ['د', 'ذ'], ['ر', 'ز'], ['س', 'ش'], ['ص', 'ض'], ['ط', 'ظ'], ['ع', 'غ'], ['ف', 'ق']];
const FA = '\u064e', KA = '\u0650', DA = '\u064f', SK = '\u06e1', SH = '\u0651', TF = '\u064b', TK = '\u064d', TD = '\u064c', MD = '\u0653';
const BASEL = 'بتثجحخدذرزسشصضطظعغفقكلمنهوي';
final MARKS = RegExp('[\u064b-\u065f\u0670\u06d6-\u06ed]');

List<String> subsRaw(Map l) {
  final x = (l['x'] ?? '') as String;
  if (x == 'letters') return ['intro', 'letters', 'names', 'sounds', 'shapes', 'similar'];
  if (x == 'forms') return ['intro', 'forms', 'shapes'];
  if (x.startsWith('v:')) return ['intro', 'vgrid', 'words'];
  if (RegExp(r'^v[lt]:').hasMatch(x)) return ['intro', 'vgrid', 'compare', 'words'];
  if (x == 'sukun') return ['intro', 'vgrid', 'kavrama', 'words'];
  if (x == 'shadda') return ['intro', 'vgrid', 'words'];
  if (x == 'review') return ['intro', 'ayat'];
  if (x == 'vakf') return ['intro', 'signs', 'ayat'];
  if (x == 'surah') return ['intro', for (int k = 0; k < (l['refs'] as String).split(',').length; k++) 'surah:$k'];
  if (x == 'ra' || x == 'lafz') return ['intro', 'rw2', 'ayat'];
  if (['izhar', 'ihfa', 'idb', 'idm', 'mim2', 'iklab', 'ihfas', 'kalk'].contains(x)) return ['intro', 'rletters', 'rwords', 'ayat'];
  if (['zamir', 'misl', 'mutek', 'madd1', 'madd2', 'tenv'].contains(x)) return ['intro', 'rwords', 'ayat'];
  return ['intro', 'ayat'];
}

List<String> subsOf(Map l) => subsRaw(l).where((s) => s != 'ayat' || l['refs'] != null).toList();
List<int> lessons() => [for (int k = 0; k < ELIFBA.length; k++) if (ELIFBA[k]['part'] == null) k];
int lesNo(int k) => lessons().indexOf(k) + 1;

String subTitle(Map l, String s) {
  if (s.startsWith('surah:')) {
    final r = (l['refs'] as String).split(',')[int.parse(s.substring(6))];
    final m = RegExp(r'^(\d+):(\d+)(?:-(\d+))?$').firstMatch(r)!;
    final n = C[int.parse(m[1]!) - 1];
    final whole = int.parse(m[2]!) == 1 && (m[3] != null ? int.parse(m[3]!) : int.parse(m[2]!)) == n;
    return sn(int.parse(m[1]!)) + (whole ? '' : ' ${m[2]}${m[3] != null ? '–${m[3]}' : ''}');
  }
  if (s == 'vgrid') return L(l['t']);
  final sub = ELF_T['sub'] as Map;
  return L(sub[s] ?? sub['intro']);
}

void markSeen(int k, int s) {
  final a = List.from(ELFP['$k'] ?? []);
  if (!a.contains(s)) {
    a.add(s);
    ELFP['$k'] = a;
    LS.set('elf', ELFP);
  }
}

bool lesDone(int k) {
  final sb = subsOf(ELIFBA[k]);
  final a = (ELFP['$k'] ?? []) as List;
  return [for (int i = 0; i < sb.length; i++) i].every(a.contains);
}

// ---------- Kur'an metninden kelime/çift (önbellekli) ----------
class _WDB {
  final Map<String, int> cnt = {};
  final Map<String, int> first = {};
  final List<List<dynamic>> pairs = [];
  late List<String> freq;
}

_WDB? _wdb;
_WDB wdb() {
  if (_wdb != null) return _wdb!;
  final db = _WDB();
  for (int i = 0; i < N; i++) {
    final ws = Dt[i].replaceAll('\u200f', '').split(' ').where((x) => x.isNotEmpty).toList();
    for (int k = 0; k < ws.length; k++) {
      final w = ws[k];
      db.cnt[w] = (db.cnt[w] ?? 0) + 1;
      db.first.putIfAbsent(w, () => i);
      if (k + 1 < ws.length) db.pairs.add([w, ws[k + 1], i]);
    }
  }
  final keys = db.cnt.keys.toList();
  final ord = {for (int k = 0; k < keys.length; k++) keys[k]: k};
  keys.sort((a, b) {
    final d = db.cnt[b]! - db.cnt[a]!;
    return d != 0 ? d : ord[a]! - ord[b]!; // kararlı sıralama (JS ile aynı)
  });
  db.freq = keys;
  return _wdb = db;
}

final Map<String, List<String>> _clc = {};
List<String> clus(String w) {
  final c = _clc[w];
  if (c != null) return c;
  final out = <String>[];
  for (final ch in w.split('')) {
    if (MARKS.hasMatch(ch) && out.isNotEmpty) {
      out[out.length - 1] += ch;
    } else {
      out.add(ch);
    }
  }
  return _clc[w] = out;
}

String bareOf(String c) => c.isEmpty ? '' : c[0];
bool isBare(String c) => c.length == 1;
String hlw(String w, List<int> idx) {
  final cs = clus(w);
  return [for (int k = 0; k < cs.length; k++) idx.contains(k) ? '$HL0${cs[k]}$HL1' : cs[k]].join();
}

List<Map<String, dynamic>> pickWords(bool Function(String) test, int n) {
  final db = wdb();
  final out = <Map<String, dynamic>>[];
  for (final w in db.freq) {
    if (test(w)) {
      out.add({'w': w, 'i': db.first[w]});
      if (out.length >= n) break;
    }
  }
  return out;
}

List<Map<String, dynamic>> pickPairs(dynamic Function(String, String) test, int n) {
  final db = wdb();
  final out = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (final p in db.pairs) {
    final a = p[0] as String, b = p[1] as String;
    final h = test(a, b);
    if (h != null && h != false && !seen.contains('$a $b')) {
      seen.add('$a $b');
      out.add({'a': a, 'b': b, 'i': p[2]});
      if (out.length >= n) break;
    }
  }
  return out;
}

const V3 = FA + KA + DA;
bool longOK(String w, String v, String m) => RegExp('$v$m(?![\\u064b-\\u0652\\u06e1\\u0670])').hasMatch(w);
final Map<String, List<Map<String, dynamic>>> _WC = {};

List<Map<String, dynamic>> vowelWords(String x) {
  if (_WC[x] != null) return _WC[x]!;
  const B = '[$BASEL]';
  bool Function(String) t;
  bool re(String p, String w) => RegExp(p).hasMatch(w);
  switch (x) {
    case 'v:fa':
      t = (w) => re('^(?:$B$FA){3}\$', w);
    case 'v:ka':
      t = (w) => re('^(?:$B[$FA$KA]){3}\$', w) && w.contains(KA);
    case 'v:da':
      t = (w) => re('^(?:$B[$V3]){3,4}\$', w) && w.contains(DA);
    case 'vl:fa':
      t = (w) => re('^(?:$B$FA(?:ا)?){2,3}\$', w) && longOK(w, FA, 'ا');
    case 'vl:ka':
      t = (w) => re('^(?:$B[$FA$KA](?:ي)?){2,3}\$', w) && longOK(w, KA, 'ي');
    case 'vl:da':
      t = (w) => re('^(?:$B[$V3](?:و)?){2,4}\$', w) && longOK(w, DA, 'و');
    case 'vt:fa':
      t = (w) => re('^(?:$B[$V3]){1,3}$B$TFا\$', w);
    case 'vt:ka':
      t = (w) => re('^(?:$B[$V3]){1,3}$B$TK\$', w);
    case 'vt:da':
      t = (w) => re('^(?:$B[$V3]){1,3}$B$TD\$', w);
    case 'sukun':
      t = (w) => re('^(?:$B[$V3$SK]){2,4}\$', w) && w.contains(SK);
    case 'shadda':
      t = (w) => re('^(?:$B[$SH$V3$SK]{1,2}){2,4}\$', w) && w.contains(SH);
    default:
      t = (w) => false;
  }
  return _WC[x] = pickWords(t, 24).map((o) => {'ar': o['w'], 'i': o['i']}).toList();
}

String fl(String w) {
  final c = clus(w);
  return c.isEmpty ? '' : c[0];
}

const IHFA = 'تثجدذزسشصضطظفقك', HAMZ = 'ءأإؤئ';
List<int> _idx(String w, bool Function(String) f) {
  final cs = clus(w);
  return [for (int k = 0; k < cs.length; k++) if (f(cs[k])) k];
}

List<Map<String, dynamic>> ruleItems(String x) {
  final key = 'r:$x';
  if (_WC[key] != null) return _WC[key]!;
  bool endBare(String w, String ch) {
    final c = clus(w);
    return c.isNotEmpty && c.last == ch;
  }

  Map<String, dynamic> pairHL(String a, String b, int i) => {'ar': '${hlw(a, [clus(a).length - 1])} ${hlw(b, [0])}', 'i': i};
  List<Map<String, dynamic>> P(bool Function(String, String) t) => pickPairs(t, 24).map((o) => pairHL(o['a'], o['b'], o['i'])).toList();
  List<Map<String, dynamic>> r = [];
  switch (x) {
    case 'ihfa':
      r = P((a, b) => endBare(a, 'ن') && IHFA.contains(bareOf(fl(b))));
    case 'izhar':
      r = P((a, b) => a.endsWith('ن$SK') && ('ءهعحغخ$HAMZ').contains(bareOf(fl(b))) && bareOf(fl(b)).isNotEmpty);
    case 'idb':
      r = P((a, b) => endBare(a, 'ن') && 'لر'.contains(bareOf(fl(b))) && bareOf(fl(b)).isNotEmpty);
    case 'idm':
      r = P((a, b) => endBare(a, 'ن') && 'ينمو'.contains(bareOf(fl(b))) && bareOf(fl(b)).isNotEmpty);
    case 'mim2':
      r = P((a, b) => endBare(a, 'م') && bareOf(fl(b)) == 'م');
    case 'ihfas':
      r = P((a, b) => endBare(a, 'م') && bareOf(fl(b)) == 'ب');
    case 'iklab':
      r = P((a, b) => a.endsWith('ۢ') && bareOf(fl(b)) == 'ب');
    case 'kalk':
      r = pickWords((w) => RegExp('[قطبجد]$SK').hasMatch(w) && w.length <= 9, 24)
          .map((o) => {'ar': hlw(o['w'], _idx(o['w'], (c) => 'قطبجد'.contains(c[0]) && c.contains(SK))), 'i': o['i']})
          .toList();
    case 'zamir':
      r = pickWords((w) => RegExp('ه[ُِ][ۥۦ]').hasMatch(w) && w.length <= 10, 24).map((o) {
        final w = o['w'] as String;
        return {'ar': hlw(w, [..._idx(w, (c) => RegExp('^ه[ُِ]').hasMatch(c)), ..._idx(w, (c) => RegExp('^[ۥۦ]').hasMatch(c))]), 'i': o['i']};
      }).toList();
    case 'misl':
      r = P((a, b) {
        final c = clus(a), e = c.last;
        return isBare(e) && !'نماويى'.contains(e) && fl(b).isNotEmpty && fl(b)[0] == e && fl(b).contains(SH);
      });
    case 'mutek':
      const ok = ['دت', 'تد', 'تط', 'طت', 'ذظ', 'ثذ', 'لر', 'بم', 'قك'];
      r = P((a, b) {
        final c = clus(a), e = c.last, f = fl(b);
        return isBare(e) && f.contains(SH) && ok.contains(e + f[0]);
      });
    case 'madd1':
      r = pickWords((w) => RegExp('[اوي]\u0653[ءأؤئإ]').hasMatch(w) && w.length <= 12, 24)
          .map((o) => {'ar': hlw(o['w'], _idx(o['w'], (c) => c.contains(MD))), 'i': o['i']})
          .toList();
    case 'madd2':
      final mun = P((a, b) => RegExp('[اوي]\u0653\$').hasMatch(a) && HAMZ.contains(bareOf(fl(b))) && bareOf(fl(b)).isNotEmpty).take(12).toList();
      final laz = pickWords((w) => RegExp('\u0653[^ ]\u0651').hasMatch(w) || RegExp('\u0653.[\u064e-\u0650]\u0651').hasMatch(w), 12)
          .map((o) => {'ar': hlw(o['w'], _idx(o['w'], (c) => c.contains(MD))), 'i': o['i']})
          .toList();
      r = [...mun, ...laz];
    case 'tenv':
      r = pickPairs((a, b) => RegExp('[\u064b-\u064d]ا?\$').hasMatch(a) && b.startsWith('ٱ'), 24).map((o) {
        final c = clus(o['a']);
        final k = c.last == 'ا' ? c.length - 2 : c.length - 1;
        return {'ar': '${hlw(o['a'], [k])} ${hlw(o['b'], [0])}', 'i': o['i']};
      }).toList();
    case 'ra':
      final th = pickWords((w) => RegExp('ر[\u064e\u064f]').hasMatch(w) && w.length <= 8, 12);
      final tn = pickWords((w) => RegExp('ر\u0650').hasMatch(w) && w.length <= 8, 12);
      Map<String, dynamic> mk(Map o, RegExp re) => {'ar': hlw(o['w'], _idx(o['w'], (c) => re.hasMatch(c))), 'i': o['i']};
      r = [
        {'g': eT('thick')}, ...th.map((o) => mk(o, RegExp('^ر[\u064e\u064f]'))),
        {'g': eT('thin')}, ...tn.map((o) => mk(o, RegExp('^ر\u0650'))),
      ];
    case 'lafz':
      final db = wdb();
      final thick = <Map<String, dynamic>>[], thin = <Map<String, dynamic>>[];
      final seen = <String>{};
      for (final p in db.pairs) {
        if (thick.length >= 12 && thin.length >= 12) break;
        final a = p[0] as String, b = p[1] as String;
        if (!b.startsWith('ٱللَّه')) continue;
        final m = RegExp('[\u064e\u064f\u0650](?=[^\u064e\u064f\u0650]*\$)').firstMatch(a);
        final lc = a[a.length - 1];
        if (m == null || MARKS.hasMatch(lc) && lc != m[0]) continue;
        final key = '$a $b';
        if (seen.contains(key)) continue;
        seen.add(key);
        final it = {'ar': '$a $HL0$b$HL1', 'i': p[2]};
        final tgt = m[0] == KA ? thin : thick;
        if (tgt.length < 12) tgt.add(it);
      }
      r = [{'g': eT('thick')}, ...thick, {'g': eT('thin')}, ...thin];
  }
  return _WC[key] = r;
}

const RLET = {'izhar': 'ء ه ع ح غ خ', 'ihfa': 'ت ث ج د ذ ز س ش ص ض ط ظ ف ق ك', 'idb': 'ل ر', 'idm': 'ي ن م و', 'mim2': 'م', 'iklab': 'ب', 'ihfas': 'ب', 'kalk': 'ق ط ب ج د'};

// ---------- öğeler ----------
class EItem {
  final String ar;
  final String? cap, small;
  final int? i;
  final bool ay;
  EItem(this.ar, {this.cap, this.small, this.i, this.ay = false});
}

/// alt sayfa gövdesi: bloklar (not, başlık, ızgara, tablo, âyet listesi)
class EBlock {
  final String kind; // note, h, grid, table, ay, signs
  final String txt;
  final List<int> items;
  final int cols;
  final String cls;
  final List<List<dynamic>> rows; // tablo: [başlık(String|int öğe), hücreler(int öğe | null)]
  final List<String> head;
  EBlock(this.kind, {this.txt = '', this.items = const [], this.cols = 5, this.cls = '', this.rows = const [], this.head = const []});
}

class ESub {
  final List<EItem> items = [];
  final List<EBlock> blocks = [];
  int add(EItem o) {
    items.add(o);
    return items.length - 1;
  }
}

ESub buildSub(Map l, String s) {
  final r = ESub();
  void note(dynamic x) => r.blocks.add(EBlock('note', txt: L(x)));
  final n = ELF_T['n'] as Map;
  final lt = LETTERS;
  if (s == 'letters') {
    note(n['letters']);
    r.blocks.add(EBlock('grid', items: [for (int k = 0; k < lt.length; k++) r.add(EItem(lt[k], cap: lname(k)))]));
  } else if (s == 'names') {
    note(n['names']);
    r.blocks.add(EBlock('grid', cls: 'tall', items: [
      for (int k = 0; k < lt.length; k++) r.add(EItem(lt[k], cap: '${AR_NAMES[k]} · ${lname(k)}', small: '${AR_NAMES[k]}\n${lname(k)}')),
    ]));
  } else if (s == 'sounds') {
    note(n['sounds']);
    final H = lt.where((c) => HEAVY.contains(c)).toList(), Li = lt.where((c) => !HEAVY.contains(c)).toList();
    r.blocks.add(EBlock('h', txt: eT('light')));
    r.blocks.add(EBlock('grid', items: [for (final c in Li) r.add(EItem(c, cap: eT('light')))]));
    r.blocks.add(EBlock('h', txt: eT('heavy')));
    r.blocks.add(EBlock('grid', cls: 'hv', items: [for (final c in H) r.add(EItem(c, cap: eT('heavy')))]));
  } else if (s == 'shapes') {
    note(n['shapes']);
    final db = wdb();
    final rows = <List<dynamic>>[];
    for (int li = 0; li < lt.length; li++) {
      final ch = lt[li];
      final alt = ch == 'ا' ? 'اأإٱ' : ch;
      Map? find(String pos) {
        for (final w in db.freq) {
          if (w.length > 9) continue;
          final cs = clus(w);
          final nn = cs.length;
          if (nn < 3) continue;
          final kk = pos == 's' ? [0] : pos == 'e' ? [nn - 1] : [for (int k = 1; k < nn - 1; k++) k];
          for (final k in kk) {
            if (alt.contains(cs[k][0]) && !(ch == 'ا' && pos == 's' && cs[k][0] == 'ا')) return {'w': w, 'k': k, 'i': db.first[w]};
          }
        }
        return null;
      }

      final hd = r.add(EItem(ch, cap: lname(li)));
      rows.add([hd, for (final p in ['s', 'm', 'e']) (() {
        final o = find(p);
        return o == null ? null : r.add(EItem(hlw(o['w'], [o['k']]), i: o['i']));
      })()]);
    }
    r.blocks.add(EBlock('table', rows: rows, head: [eT('letter'), t('ini'), t('med'), t('fin')]));
  } else if (s == 'similar') {
    note(n['similar']);
    final db = wdb();
    for (final g in SIMILAR) {
      r.blocks.add(EBlock('grid', items: [for (final ch in g) r.add(EItem(ch, cap: lname(lt.indexOf(ch))))], cls: 'sm'));
      final ws = <int>[];
      for (final ch in g) {
        for (final w in db.freq) {
          if (w.length > 8) continue;
          final cs = clus(w);
          final k = cs.indexWhere((c) => c[0] == ch);
          if (k >= 0 && cs.length >= 3) {
            ws.add(r.add(EItem(hlw(w, [k]), i: db.first[w])));
            break;
          }
        }
      }
      r.blocks.add(EBlock('grid', items: ws, cls: 'sm grp'));
    }
  } else if (s == 'forms') {
    note(n['forms']);
    r.blocks.add(EBlock('table', head: ['', t('iso'), t('ini'), t('med'), t('fin')], rows: [
      for (int k = 0; k < lt.length; k++) [lname(k), for (final f in formsOf(lt[k])) r.add(EItem(f, cap: lname(k)))],
    ]));
  } else if (s == 'vgrid') {
    final x = l['x'] as String;
    final g = x == 'sukun'
        ? SK
        : x == 'shadda'
            ? FA + SH
            : {'v:fa': FA, 'v:ka': KA, 'v:da': DA, 'vl:fa': '$FAا', 'vl:ka': '$KAي', 'vl:da': '$DAو', 'vt:fa': '$TFا', 'vt:ka': TK, 'vt:da': TD}[x]!;
    final pre = x == 'sukun' || x == 'shadda' ? 'أَ' : '';
    final lets = lt.where((c) => c != 'ا' || x.startsWith('v:')).toList();
    String one(String c) => c == 'ا' ? ({FA: 'أَ', KA: 'إِ', DA: 'أُ'}[g] ?? 'أ$g') : '$pre$c$g';
    note(n['vgrid']);
    r.blocks.add(EBlock('h', txt: eT('light')));
    r.blocks.add(EBlock('grid', items: [for (final c in lets.where((c) => !HEAVY.contains(c))) r.add(EItem(one(c), cap: lname(lt.indexOf(c))))]));
    r.blocks.add(EBlock('h', txt: eT('heavy')));
    r.blocks.add(EBlock('grid', cls: 'hv', items: [for (final c in lets.where((c) => HEAVY.contains(c))) r.add(EItem(one(c), cap: lname(lt.indexOf(c))))]));
  } else if (s == 'compare') {
    final x = l['x'] as String;
    final vk = x.split(':')[1];
    final v = {'fa': FA, 'ka': KA, 'da': DA}[vk]!;
    final lng = x.startsWith('vl') ? {'fa': '$FAا', 'ka': '$KAي', 'da': '$DAو'}[vk]! : {'fa': '$TFا', 'ka': TK, 'da': TD}[vk]!;
    final lets = lt.where((c) => c != 'ا').toList();
    note(n['compare']);
    for (int k = 0; k < lets.length; k += 5) {
      final row = lets.sublist(k, k + 5 > lets.length ? lets.length : k + 5);
      r.blocks.add(EBlock('grid', items: [for (final c in row) r.add(EItem(c + v, cap: eT('short')))]));
      r.blocks.add(EBlock('grid', cls: 'lg2 grp', items: [for (final c in row) r.add(EItem(c + lng, cap: eT('long')))]));
    }
  } else if (s == 'kavrama') {
    const car = 'يتمقعرصكنف';
    const vs = [FA, KA, DA];
    final lets = lt.where((c) => c != 'ا').toList();
    note(n['kavrama']);
    r.blocks.add(EBlock('grid', items: [
      for (int k = 0; k < lets.length; k++) r.add(EItem(car[k % car.length] + vs[k % 3] + lets[k] + SK, cap: lname(lt.indexOf(lets[k])))),
    ]));
  } else if (s == 'words') {
    note(n['words']);
    r.blocks.add(EBlock('grid', cols: 4, items: [for (final o in vowelWords(l['x'])) r.add(EItem(o['ar'], i: o['i']))]));
  } else if (s == 'rletters') {
    note(n['rletters']);
    r.blocks.add(EBlock('grid', items: [for (final c in RLET[l['x']]!.split(' ')) r.add(EItem(c, cap: lname(lt.indexOf(c))))]));
  } else if (s == 'rwords' || s == 'rw2') {
    note(n['rwords']);
    var cur = <int>[];
    for (final o in ruleItems(l['x'])) {
      if (o['g'] != null) {
        if (cur.isNotEmpty) r.blocks.add(EBlock('grid', cols: 3, cls: 'wide', items: cur));
        cur = [];
        r.blocks.add(EBlock('h', txt: o['g']));
      } else {
        cur.add(r.add(EItem(o['ar'], i: o['i'])));
      }
    }
    if (cur.isNotEmpty) r.blocks.add(EBlock('grid', cols: 3, cls: 'wide', items: cur));
  } else if (s == 'signs') {
    r.blocks.add(EBlock('signs'));
  } else if (s == 'ayat' || s.startsWith('surah:')) {
    final spec = s == 'ayat' ? l['refs'] as String? : (l['refs'] as String).split(',')[int.parse(s.substring(6))];
    note(s == 'ayat' ? n['ayat'] : n['surah']);
    r.blocks.add(EBlock('ay', items: [
      for (final i in refIdx(spec ?? ''))
        () {
          final x = sa(i);
          return r.add(EItem('${Dt[i]} $AM0${arD(x[1])}$AM1', i: i, ay: true, cap: '${sn(x[0])} ${x[0]}:${x[1]}'));
        }(),
    ]));
  }
  return r;
}

/// işaretli Arapça metin → TextSpan (kırmızı kural yeri, âyet no rengi)
TextSpan arSpan(String s, TextStyle st) {
  final sp = <TextSpan>[];
  final b = StringBuffer();
  int mode = 0;
  void flush() {
    if (b.isEmpty) return;
    sp.add(TextSpan(text: b.toString(), style: mode == 1 ? const TextStyle(color: danger) : mode == 2 ? const TextStyle(color: gold2) : null));
    b.clear();
  }

  for (final ch in s.split('')) {
    if (ch == HL0 || ch == AM0) {
      flush();
      mode = ch == HL0 ? 1 : 2;
    } else if (ch == HL1 || ch == AM1) {
      flush();
      mode = 0;
    } else {
      b.write(ch);
    }
  }
  flush();
  return TextSpan(style: st, children: sp);
}

// ---------- görüntüleyici durumu ----------
class _VW extends ChangeNotifier {
  List<EItem> items = [];
  int k = 0;
  String key = '';
  Timer? seq;
  bool seqAudio = false;
  bool get seqOn => seq != null || seqAudio;
  void ping() => notifyListeners();
  void go(int x) {
    final n = items.length;
    if (n == 0) return;
    k = (x % n + n) % n;
    notifyListeners();
  }

  void stop() {
    seq?.cancel();
    seq = null;
    if (seqAudio) {
      PL.stop();
      seqAudio = false;
    }
    notifyListeners();
  }
}

final VW = _VW();

void elfSync(int i) {
  if (VIEW != 'elifba' || !VW.seqAudio) return;
  final k = VW.items.indexWhere((o) => o.i == i && o.ay);
  if (k >= 0) VW.go(k);
}

void _seq() {
  if (VW.seqOn) {
    VW.stop();
    return;
  }
  final ay = [for (int k = 0; k < VW.items.length; k++) if (VW.items[k].ay) k];
  if (ay.isNotEmpty) {
    VW.seqAudio = true;
    final from = VW.items[VW.k].ay ? VW.k : ay.first;
    PL.playQueue([for (final k in ay) if (k >= from) VW.items[k].i!]);
    VW.ping();
    return;
  }
  VW.seq = Timer.periodic(const Duration(milliseconds: 1700), (_) {
    if (VIEW != 'elifba' || VW.k >= VW.items.length - 1) {
      VW.stop();
      return;
    }
    VW.go(VW.k + 1);
  });
  VW.ping();
}

class Viewer extends StatelessWidget {
  final bool inModal;
  Viewer({super.key, this.inModal = false});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: VW,
        builder: (context, _) {
          if (VW.items.isEmpty) return const SizedBox();
          final o = VW.items[VW.k];
          final n = VW.items.length;
          final hasAy = VW.items.any((x) => x.ay);
          final seqLbl = VW.seqOn ? eT('stop') : (hasAy ? eT('seqRead') : eT('seqShow'));
          final cap = o.cap ?? (o.i != null ? '${sn(sa(o.i!)[0])} ${sa(o.i!)[0]}:${sa(o.i!)[1]}' : '');
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: inModal ? null : BoxDecoration(color: pal.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Text('${VW.k + 1} / $n', style: ui(14, FontWeight.w700, pal.muted)),
                const Spacer(),
                Chip2(icon: VW.seqOn ? 'pause' : 'play', label: seqLbl, sm: true, on: VW.seqOn, onTap: _seq),
                if (!inModal) IBtn('fs', size: 18, tip: t('slide'), onTap: () => openViewer(slide: true)),
              ]),
              Container(
                constraints: BoxConstraints(minHeight: inModal ? 220 : 170),
                margin: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: pal.paper, borderRadius: BorderRadius.circular(12), border: Border.all(color: pal.line2)),
                padding: const EdgeInsets.all(12),
                child: Text.rich(
                  arSpan(o.ar, TextStyle(fontFamily: fAr, fontFamilyFallback: const [fSch], fontSize: o.ay ? 30 : (o.ar.length > 12 ? 52 : 84), height: o.ay ? 2.2 : 1.7, color: pal.ink)),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
              Text(cap, textAlign: TextAlign.center, style: ui(14, FontWeight.w500, pal.ink2)),
              const SizedBox(height: 8),
              Row(children: [
                IBtn('cl', onTap: () {
                  if (VW.seqOn) VW.stop();
                  VW.go(VW.k + 1);
                }),
                Expanded(
                  child: o.i != null
                      ? Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
                          Chip2(icon: 'head', label: eT('listen'), sm: true, onTap: () => PL.playQueue([o.i!])),
                          Chip2(icon: 'book', label: eT('open'), sm: true, onTap: () {
                            if (inModal) closeTop();
                            goAyah(o.i!);
                          }),
                        ])
                      : Text(eT('noAudio'), textAlign: TextAlign.center, style: ui(12.5, FontWeight.w400, pal.muted)),
                ),
                IBtn('cr', onTap: () {
                  if (VW.seqOn) VW.stop();
                  VW.go(VW.k - 1);
                }),
              ]),
            ]),
          );
        },
      );
}

void openViewer({bool slide = false}) {
  modal('', (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Viewer(inModal: true),
        Align(alignment: Alignment.centerRight, child: Btn(label: t('close'), secondary: true, onTap: closeTop)),
      ]), wide: slide);
}

// ---------- ekran ----------
class ElifbaView extends StatefulWidget {
  ElifbaView({super.key});
  @override
  State<ElifbaView> createState() => _ElifbaViewState();
}

class _ElifbaViewState extends State<ElifbaView> {
  @override
  void initState() {
    super.initState();
    _elLoad();
    PL.onCur = elfSync;
  }

  @override
  void dispose() {
    VW.stop();
    PL.onCur = null;
    super.dispose();
  }

  void _go(int les, int sub) {
    VW.stop();
    subNav(() {
      ELS['les'] = les;
      ELS['sub'] = sub;
    });
  }

  void _step(int d) {
    final sb = subsOf(ELIFBA[ELS['les']]);
    int k = ELS['les'], s = ELS['sub'] + d;
    if (s < 0 || s >= sb.length) {
      do {
        k += d;
      } while (k >= 0 && k < ELIFBA.length && ELIFBA[k]['part'] != null);
      if (k < 0 || k >= ELIFBA.length) return;
      s = d > 0 ? 0 : subsOf(ELIFBA[k]).length - 1;
    }
    _go(k, s);
    scrollTopReq.value++;
  }

  Widget _curriculum(BuildContext context, {VoidCallback? after}) {
    int n = 0;
    final kids = <Widget>[];
    for (int k = 0; k < ELIFBA.length; k++) {
      final l = ELIFBA[k];
      if (l['part'] != null) {
        kids.add(Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
          child: Text(L(l['part']).toUpperCase(), style: ui(12, FontWeight.w700, gold3).copyWith(letterSpacing: .8)),
        ));
        continue;
      }
      n++;
      final on = k == ELS['les'];
      final done = lesDone(k);
      kids.add(Material(
        color: on ? pal.hl : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            after?.call();
            _go(k, 0);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: Row(children: [
              Container(
                width: 26, height: 26, alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: on ? pal.pri : pal.paper2),
                child: Text('$n', style: ui(12, FontWeight.w700, on ? Colors.white : pal.ink2)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(L(l['t']), style: ui(14, on ? FontWeight.w600 : FontWeight.w500))),
              if (done) const Ic('check', size: 14, color: tile),
            ]),
          ),
        ),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids);
  }

  Widget _cell(int k, EBlock b) {
    final o = VW.items[k];
    final cur = k == VW.k;
    final hv = b.cls.contains('hv');
    final wide = b.cls.contains('wide');
    final sm = b.cls.contains('sm');
    final big = o.ar.replaceAll(RegExp('[$HL0$HL1]'), '').length <= 4;
    return Material(
      color: cur ? pal.hl : (hv ? pal.gold.withValues(alpha: .08) : pal.card),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: cur ? pal.gold : pal.line, width: cur ? 1.6 : 1)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (VW.seqOn) VW.stop();
          VW.go(k);
          if (MediaQuery.of(context).size.width <= 900) openViewer();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text.rich(
              arSpan(o.ar, TextStyle(fontFamily: fAr, fontFamilyFallback: const [fSch], fontSize: big ? (sm ? 30 : 36) : (wide ? 24 : 22), height: 1.7, color: pal.ink)),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              maxLines: 2,
            ),
            if (o.small != null)
              Text(o.small!, textAlign: TextAlign.center, maxLines: 2, style: ui(11.5, FontWeight.w400, pal.muted)),
          ]),
        ),
      ),
    );
  }

  Widget _block(BuildContext context, EBlock b) {
    switch (b.kind) {
      case 'note':
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: pal.gold.withValues(alpha: .1), borderRadius: BorderRadius.circular(10), border: Border.all(color: pal.gold.withValues(alpha: .35))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Ic('info', size: 16, color: gold3),
            const SizedBox(width: 8),
            Expanded(child: Text.rich(arIn(b.txt, ui(14, FontWeight.w400, pal.ink2)))),
          ]),
        );
      case 'h':
        return Padding(padding: const EdgeInsets.fromLTRB(0, 12, 0, 8), child: Text(b.txt, style: ui(15, FontWeight.w700, gold3)));
      case 'signs':
        return CardBox(child: signsList());
      case 'ay':
        return Column(children: [
          for (final k in b.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: k == VW.k ? pal.hl : pal.card,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: k == VW.k ? pal.gold : pal.line)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (VW.seqOn) VW.stop();
                    VW.go(k);
                    if (MediaQuery.of(context).size.width <= 900) openViewer();
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(VW.items[k].cap ?? '', style: ui(12.5, FontWeight.w500, pal.muted)),
                      Text.rich(arSpan(VW.items[k].ar, ar(arFs * .85, null, 2.2)), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
                    ]),
                  ),
                ),
              ),
            ),
        ]);
      case 'table':
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const FixedColumnWidth(92),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(children: [for (final h in b.head) Padding(padding: const EdgeInsets.all(6), child: Text(h, textAlign: TextAlign.center, style: ui(12.5, FontWeight.w700, pal.muted)))]),
              for (final r in b.rows)
                TableRow(children: [
                  for (final c in r)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: c == null
                          ? Center(child: Text('—', style: ui(14, FontWeight.w400, pal.muted)))
                          : c is String
                              ? Text(c, textAlign: TextAlign.center, style: ui(13, FontWeight.w600))
                              : SizedBox(height: 74, child: _cell(c as int, EBlock('grid', cls: 'sm'))),
                    ),
                ]),
            ],
          ),
        );
      default:
        return LayoutBuilder(builder: (c, box) {
          final per = b.cols == 3 ? 200.0 : b.cols == 4 ? 150.0 : 100.0;
          int cols = (box.maxWidth / per).floor().clamp(2, b.cols == 3 ? 3 : 6);
          if (b.cols == 3 && box.maxWidth < 420) cols = 1;
          final tall = b.cls.contains('tall');
          return Padding(
            padding: EdgeInsets.only(bottom: b.cls.contains('grp') ? 16 : 8),
            child: GridView.count(
              crossAxisCount: cols, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8, crossAxisSpacing: 8,
              childAspectRatio: b.cols == 3 ? (cols == 1 ? 4.2 : 2.2) : b.cols == 4 ? 1.5 : (tall ? .78 : 1),
              children: [for (final k in b.items) _cell(k, b)],
            ),
          );
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    _elLoad();
    final les = ELS['les'] as int;
    final l = ELIFBA[les] as Map;
    final sb = subsOf(l);
    if (ELS['sub'] >= sb.length) ELS['sub'] = 0;
    final si = ELS['sub'] as int;
    final s = sb[si];
    markSeen(les, si);
    LS.set('elfpos', {'les': les, 'sub': si});
    final w = MediaQuery.of(context).size.width;
    final wide = w > 1000;

    Widget main;
    if (s == 'intro') {
      VW.items = [];
      VW.key = '';
      final seen = (ELFP['$les'] ?? []) as List;
      main = CardBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(eT('lesson').replaceAll('{n}', '${lesNo(les)}').toUpperCase(), style: ui(12, FontWeight.w700, gold3).copyWith(letterSpacing: .8)),
          Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(L(l['t']), style: disp(26))),
          Text.rich(arIn(L(l['d']), book(mFs).copyWith(height: 1.75))),
          const SizedBox(height: 14),
          if (sb.length > 1) Align(alignment: Alignment.centerLeft, child: Btn(label: '${eT('start')} ›', onTap: () => _go(les, 1))),
          const SizedBox(height: 10),
          for (int i = 1; i < sb.length; i++)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 13, backgroundColor: pal.paper2, child: Text('$i', style: ui(12, FontWeight.w600))),
              title: Text(subTitle(l, sb[i]), style: ui(14.5)),
              trailing: seen.contains(i) ? const Ic('check', size: 14, color: tile) : null,
              onTap: () => _go(les, i),
            ),
        ]),
      );
    } else {
      final key = '$les:$si';
      final r = buildSub(l, s);
      final prevK = VW.key == key ? VW.k : 0;
      VW.items = r.items;
      VW.key = key;
      VW.k = r.items.isEmpty ? 0 : prevK.clamp(0, r.items.length - 1);
      final body = ListenableBuilder(
        listenable: VW,
        builder: (c, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final b in r.blocks) _block(c, b)]),
      );
      main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(subTitle(l, s), style: disp(24)),
        if (subTitle(l, s) != L(l['t'])) Text(L(l['t']), style: ui(13.5, FontWeight.w400, pal.muted)),
        const SizedBox(height: 10),
        if (wide && VW.items.isNotEmpty)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: body), const SizedBox(width: 14), SizedBox(width: 340, child: Viewer())])
        else
          body,
      ]);
    }

    final tabs = SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sb.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (c, i) => Chip2(label: subTitle(l, sb[i]), on: i == si, sm: true, onTap: () => _go(les, i)),
      ),
    );
    final content = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!wide)
        CardBox(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          onTap: () => modal(t('lessons'), (c, set) => _curriculum(c, after: closeTop)),
          child: Row(children: [
            Ic('abc', size: 20, color: pal.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(eT('lesson').replaceAll('{n}', '${lesNo(les)}'), style: ui(12, FontWeight.w500, pal.muted)),
                Text(L(l['t']), style: ui(15, FontWeight.w600)),
              ]),
            ),
            Ic('cdn', size: 18, color: pal.muted),
          ]),
        ),
      const SizedBox(height: 10),
      tabs,
      const SizedBox(height: 12),
      main,
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Btn(icon: 'cl', label: t('prev'), secondary: true, onTap: () => _step(-1)),
        Btn(label: '${t('next')} ›', onTap: () => _step(1)),
      ]),
    ]);
    return pageWrap(context, [
      h2(t('elifba')),
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 280, child: CardBox(padding: const EdgeInsets.all(8), child: _curriculum(context))),
          const SizedBox(width: 16),
          Expanded(child: content),
        ])
      else
        content,
    ]);
  }
}
