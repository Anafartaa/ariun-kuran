// Küresel durum: sitedeki app.js'in üst kısmının (veri, ayarlar, kayıtlar, dil) karşılığı.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sitenin adresi: mushaf resimleri, QCF fontları, kitap sayfaları buradan iner.
const String BASE = String.fromEnvironment('BASE', defaultValue: 'https://kuransudar.com/');

late Map<String, dynamic> CT; // content.json (T, NM, IC, RECITERS, BOOKS, TOPICS, ELIFBA ...)
late List<String> Dt; // âyet metinleri (Arapça, Tanzil Osmanî)
late List<int> C, PMED, J, ORD;
late List<String> Dr, Dan, Den;
late List<int> Dsj; // secde âyetleri (indeks)
late int N;
final List<int> START = [];
late Uint8List SUR;
List<int> P = const [];
final List<int> PFIRST = List.filled(606, -1);
final List<int> JFIRST = List.filled(31, -1);
late String BISM;
Map<String, dynamic>? TRM; // Osmanlı hattı mushaf: sayfa → âyet alanları

late SharedPreferences _prefs;

/// localStorage karşılığı (anahtarlar sitedeki gibi 'qk_' önekli JSON).
class LS {
  static dynamic get(String k, [dynamic d]) {
    try {
      final v = _prefs.getString('qk_$k');
      return v == null ? d : jsonDecode(v);
    } catch (_) {
      return d;
    }
  }

  static void set(String k, dynamic v) {
    try {
      _prefs.setString('qk_$k', jsonEncode(v));
    } catch (_) {}
  }

  static void remove(String k) => _prefs.remove('qk_$k');
  static Iterable<String> keys() => _prefs.getKeys().where((k) => k.startsWith('qk_')).map((k) => k.substring(3));
}

const FONTS_OK = ['qcf', 'amiri', 'sch', 'amiri2'];
final Map<String, dynamic> DEF = {
  'qcf': true, 'theme': 'light', 'fs': 100, 'lh': 2.3, 'font': 'qcf', 'mfs': 16, 'view': 'quran', 'lang': 'mn', 'meal': '',
  'dbl': false, 'flip': true, 'rec': 'ar.hudhaify', 'rate': 1, 'repA': 1, 'repR': 1, 'range': 'all', 'follow': true,
  'plMin': false, 'cap': true, 'hifz': false,
};
late Map<String, dynamic> S;
void saveS() => LS.set('set', S);

/// Sayfa numaralı kayıtlar ve diğer kullanıcı verileri
late Map<String, dynamic> SV; // {p:[], a:[], s:[], j:[]}
late Map<String, dynamic> NOTES; // âyet indeksi (string) → metin
Map<String, dynamic>? BM; // yer imi {p, i}
late int LAST;

/// kaldığı âyet (sayfa LAST ile tutarlı değilse sayfanın ilk âyeti)
int get LASTA {
  final v = LS.get('lasta', -1);
  var i = v is num ? v.toInt() : -1;
  final pg = LAST.clamp(1, 604);
  if (i < 0 || i >= P.length || P[i] != pg) i = PFIRST[pg];
  return i < 0 ? 0 : i;
}

void setLastA(int i) {
  if (i < 0 || i >= P.length) return;
  LS.set('lasta', i);
  LAST = P[i];
  LS.set('last', LAST);
}
late List<dynamic> PLS;
late String READ;
void saveSV() => LS.set('sv', SV);
bool isRead(int p) => READ.length > p && READ[p] == '1';
void setRead(int p, bool v) {
  final a = READ.padRight(605, '0').split('');
  a[p] = v ? '1' : '0';
  READ = a.join();
  LS.set('read', READ);
  bus.ping();
}

bool isTR() => S['mus'] == 'tr' && TRM != null;
void applyMus() {
  P = isTR() ? List<int>.from(TRM!['p']) : PMED;
  PFIRST.fillRange(0, 606, -1);
  for (int i = N - 1; i >= 0; i--) {
    PFIRST[P[i]] = i;
  }
  PFIRST[605] = N;
}

Future<Map<String, dynamic>> loadTRM() async {
  TRM ??= jsonDecode(await rootBundle.loadString('assets/data/trm.json'));
  return TRM!;
}

// ---------- yardımcılar ----------
List<int> sa(int i) => [SUR[i] + 1, i - START[SUR[i]] + 1];
int gi(int s, int a) => START[s - 1] + a - 1;
String arD(Object n) => n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
final _tokRe = RegExp(r'^[ۖ-ۭ‏]+$');
List<String> TOK(int i) => Dt[i].split(' ').where((x) => x.isNotEmpty && !_tokRe.hasMatch(x)).toList();
String pad3(int n) => n.toString().padLeft(3, '0');

// ---------- dil ----------
const LANGS = ['mn', 'en', 'kk', 'ky'];
const LANGN = {'mn': 'Монгол', 'en': 'English', 'kk': 'Қазақша', 'ky': 'Кыргызча'};
const LANGL = {'mn': 'MN', 'en': 'EN', 'kk': 'KK', 'ky': 'KY'};
String get lang => S['lang'] as String;

/// t(k): arayüz metni (string ya da liste olabilir)
dynamic tv(String k) {
  final T = CT['T'] as Map<String, dynamic>;
  final l = (T[lang] ?? T['mn']) as Map<String, dynamic>;
  return l[k] ?? (T['mn'] as Map<String, dynamic>)[k] ?? k;
}

String t(String k) {
  final v = tv(k);
  return v is String ? v : v.toString();
}

List<String> tl(String k) => List<String>.from(tv(k) as List);

String sn(int s) {
  final NM = CT['NM'] as Map<String, dynamic>;
  final l = NM[lang];
  if (l is String) return l.split('|')[s - 1];
  if (l is List && l.length >= s) return l[s - 1] as String;
  return (NM['mn'] as String).split('|')[s - 1];
}

/// L({mn,tr,en,...}) → seçili dildeki metin
String L(dynamic o) {
  if (o == null) return '';
  if (o is String) return o;
  final m = o as Map;
  return (m[lang] ?? m['mn'] ?? m['tr'] ?? '') as String;
}

String placeName(int s) => Dr[s - 1] == 'M' ? t('mecca') : t('medina');

// ---------- mealler ----------
class Meal {
  final String id, name, lang, bism;
  final List<String> arr;
  final Map<int, List<int>> mg = {};
  final Set<int> miss;
  final Map<int, List<String>> notes;
  Meal(Map<String, dynamic> m)
      : id = m['id'] ?? 'mn',
        name = m['name'] ?? '',
        lang = m['lang'] ?? 'mn',
        bism = m['bism'] ?? '',
        arr = List<String>.from((m['arr'] as List).map((x) => x ?? '')),
        miss = Set<int>.from(m['miss'] ?? const []),
        notes = {for (final e in ((m['notes'] ?? {}) as Map).entries) int.parse(e.key): List<String>.from(e.value)} {
    for (final g in (m['merged'] ?? const []) as List) {
      for (int x = g[1] + 1; x <= g[2]; x++) {
        mg[gi(g[0], x)] = [g[0], g[1], g[2]];
      }
    }
  }
}

final List<Meal> MEALS = [];
final Map<String, Future<void>> _mload = {};
List<dynamic> get EXTRA_MEALS => CT['EXTRA_MEALS'] as List;

Future<void> loadMeal(String id) {
  if (MEALS.any((m) => m.id == id)) return Future.value();
  return _mload[id] ??= () async {
    try {
      final m = jsonDecode(await rootBundle.loadString('assets/data/meal-$id.json')) as Map<String, dynamic>;
      m['id'] = id;
      if ((m['arr'] as List).length == N) MEALS.add(Meal(m));
    } catch (_) {}
    _mload.remove(id);
    bus.ping();
  }();
}

String curMealId() {
  final id = (S['meal'] as String).isNotEmpty ? S['meal'] as String : (EXTRA_MEALS.any((e) => e['id'] == lang) ? lang : '');
  return MEALS.any((m) => m.id == id) || EXTRA_MEALS.any((e) => e['id'] == id) ? id : 'mn';
}

Meal? curMeal() {
  final id = (S['meal'] as String).isNotEmpty ? S['meal'] as String : (EXTRA_MEALS.any((e) => e['id'] == lang) ? lang : '');
  for (final m in MEALS) {
    if (m.id == id) return m;
  }
  if (EXTRA_MEALS.any((e) => e['id'] == id)) {
    loadMeal(id);
    return null;
  }
  for (final m in MEALS) {
    if (m.lang == lang) return m;
  }
  return MEALS.isEmpty ? null : MEALS.first;
}

List<List<String>> mealChoices() => [
      ['mn', MEALS.firstWhere((m) => m.id == 'mn').name],
      for (final x in EXTRA_MEALS) [x['id'] as String, L(x['label']) == x['name'] ? x['name'] as String : '${L(x['label'])} — ${x['name']}'],
    ];

/// Âyetin meal metni (birleşik âyette grubun metni başında "(s:a–b)")
String mealTxt(int i, [Meal? m]) {
  m ??= curMeal();
  if (m == null) return '';
  final g = m.mg[i];
  if (g != null) {
    final x = m.arr[gi(g[0], g[1])];
    return x.isNotEmpty ? '(${g[0]}:${g[1]}–${g[2]}) $x' : '';
  }
  return i < m.arr.length ? m.arr[i] : '';
}

// ---------- değişiklik bildirimi ----------
class Bus extends ChangeNotifier {
  void ping() => notifyListeners();
}

final bus = Bus();

// ---------- başlangıç ----------
Future<void> initData() async {
  _prefs = await SharedPreferences.getInstance();
  CT = jsonDecode(await rootBundle.loadString('assets/data/content.json'));
  final D = jsonDecode(await rootBundle.loadString('assets/data/quran.json')) as Map<String, dynamic>;
  Dt = List<String>.from(D['t']);
  N = Dt.length;
  C = List<int>.from(D['c']);
  PMED = List<int>.from(D['p']);
  J = List<int>.from(D['j']);
  ORD = List<int>.from(D['o'] ?? const []);
  Dr = D['r'] is String ? (D['r'] as String).split('') : List<String>.from(D['r']);
  Dan = List<String>.from(D['an']);
  Den = List<String>.from(D['en'] ?? const []);
  Dsj = List<int>.from(D['sj'] ?? const []);
  var s0 = 0;
  for (final c in C) {
    START.add(s0);
    s0 += c;
  }
  SUR = Uint8List(N);
  for (int s = 0; s < 114; s++) {
    for (int a = 0; a < C[s]; a++) {
      SUR[START[s] + a] = s;
    }
  }
  P = PMED;
  for (int i = N - 1; i >= 0; i--) {
    JFIRST[J[i]] = i;
  }
  BISM = Dt[0];
  final m0 = jsonDecode(await rootBundle.loadString('assets/data/meals.json')) as List;
  for (final m in m0) {
    MEALS.add(Meal(Map<String, dynamic>.from(m)));
  }

  S = {...DEF, ...Map<String, dynamic>.from(LS.get('set', {}) as Map)};
  if (S['view'] == 'cmp') S['view'] = 'both';
  if (!FONTS_OK.contains(S['font'])) S['font'] = 'qcf';
  if (!LANGS.contains(S['lang'])) S['lang'] = 'mn';
  if (((S['setV'] ?? 0) as num) < 2) {
    S['font'] = 'qcf';
    S['dbl'] = false;
    S['setV'] = 2;
  }
  applyMus();
  SV = Map<String, dynamic>.from(LS.get('sv', null) ?? {'p': [], 'a': LS.get('saved', []), 's': [], 'j': []});
  for (final k in ['p', 'a', 's', 'j']) {
    if (SV[k] is! List) SV[k] = [];
  }
  NOTES = Map<String, dynamic>.from(LS.get('notes', {}) as Map);
  BM = LS.get('bm', null) == null ? null : Map<String, dynamic>.from(LS.get('bm'));
  LAST = ((LS.get('last', 1) ?? 1) as num).toInt();
  PLS = List<dynamic>.from(LS.get('pls', []) as List);
  READ = (LS.get('read', '') ?? '') as String;

  if (S['mus'] == 'tr') {
    try {
      await loadTRM();
      applyMus();
    } catch (_) {}
  }
  // Osmanlı hattı varsayılan: hiç seçmemiş kullanıcının sayfa numaralı kayıtları Medine'den çevrilir (sitedeki gibi)
  if (S['mus'] == null) {
    try {
      final i0 = PFIRST[LAST.clamp(1, 604)];
      await loadTRM();
      S['mus'] = 'tr';
      applyMus();
      final x = SV['p'];
      SV['p'] = SV['px'] is List ? SV['px'] : [];
      SV['px'] = x;
      saveSV();
      final r = READ;
      READ = (LS.get('readx', '') ?? '') as String;
      LS.set('readx', r);
      LS.set('read', READ);
      if (BM != null && BM!['i'] != null) {
        BM!['p'] = P[BM!['i'] as int];
        LS.set('bm', BM);
      }
      if (i0 >= 0) {
        LAST = P[i0];
        LS.set('last', LAST);
      }
      saveS();
    } catch (_) {}
  }
  final mid = curMealId();
  if (mid != 'mn') await loadMeal(mid);
}
