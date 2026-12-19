// Ekran durumu ve gezinme (sitedeki VIEW/PAGE/SEL, show, goPage, geçmiş)
import 'package:material_ui/material_ui.dart';

import 'g.dart';

const VIEWS = ['home', 'read', 'surahs', 'juz', 'search', 'saved', 'notes', 'help', 'elifba', 'topics', 'intro', 'books', 'bread', 'vakit'];
const NAVS = [
  ['home', 'home'], ['read', 'book'], ['search', 'search'], ['surahs', 'list'], ['juz', 'layers'], null,
  ['elifba', 'abc'], ['topics', 'tag'], ['intro', 'info'], ['books', 'lib'], ['vakit', 'clock'], null,
  ['saved', 'star'], ['notes', 'note'], ['help', 'help'],
];

String VIEW = 'home';
int PAGE = 1;
int SEL = -1;
Set<int>? MSEL;
int LASTMS = -1;
int FLIPDIR = 0;
final Set<int> REV = {};
List<int>? TOPIC;
Map<String, dynamic> BKR = {'id': 0, 'p': 1, 'zoom': false};
Map<String, dynamic> ELS = {'les': -1, 'sub': 0};

/// okuma ekranının en üstüne kaydırma isteği (sayfa değişince)
final scrollTopReq = ValueNotifier<int>(0);
/// seçili/çalan âyete kaydırma isteği
final scrollToAyah = ValueNotifier<int>(-1);

final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> msgKey = GlobalKey<ScaffoldMessengerState>();
BuildContext get ctx => navKey.currentContext!;

bool isDbl() => false; // telefonda çift sayfa yok (sitede ≥1500px)
int step() => 1;
bool onPage(int i) => i >= 0 && i < N && P[i] == PAGE;

// ---------- geçmiş (geri tuşu bir önceki ekrana) ----------
final List<Map<String, dynamic>> HIST = [];
String _navKey() => VIEW == 'bread'
    ? 'bread:${BKR['id']}'
    : VIEW == 'topics'
        ? 'topics:${TOPIC?.join('-') ?? ''}'
        : VIEW == 'elifba'
            ? 'elifba:${ELS['les']}:${ELS['sub']}'
            : VIEW;
Map<String, dynamic> _navState() => {
      'v': VIEW, 'p': PAGE, 'k': _navKey(),
      'bk': {'id': BKR['id'], 'p': BKR['p']}, 'tp': TOPIC, 'els': {...ELS},
    };
String _curKey = 'home';

/// ekran değişmeden önce çağrılır: önceki durum geçmişe eklenir
void _push() {
  final k = _navKey();
  if (HIST.isNotEmpty && HIST.last['k'] == k) return;
  HIST.add(_navState());
  if (HIST.length > 60) HIST.removeAt(0);
}

/// alt ekran değişimi (fihrist konusu, Elifba dersi): geçmişe eklenir
void subNav(void Function() change) {
  _push();
  change();
  _curKey = _navKey();
  bus.ping();
}

bool goBack() {
  while (HIST.isNotEmpty) {
    final st = HIST.removeLast();
    if (st['k'] == _curKey) continue;
    TOPIC = st['tp'] == null ? null : List<int>.from(st['tp']);
    ELS = Map<String, dynamic>.from(st['els']);
    BKR['id'] = st['bk']['id'];
    BKR['p'] = st['bk']['p'];
    if (st['v'] == 'read') PAGE = st['p'];
    VIEW = st['v'];
    _curKey = _navKey();
    if (VIEW != 'read') endMulti(silent: true);
    bus.ping();
    return true;
  }
  return false;
}

void show(String v) {
  if (v != VIEW || _navKey() != _curKey) _push();
  if (v != 'read') endMulti(silent: true);
  VIEW = v;
  _curKey = _navKey();
  scrollTopReq.value++;
  bus.ping();
}

void goPage(int p, [int? sel, bool noFlip = false]) {
  p = p.clamp(1, 604);
  FLIPDIR = !noFlip && VIEW == 'read' && S['flip'] == true ? (p > PAGE ? 1 : p < PAGE ? -1 : 0) : 0;
  final changed = p != PAGE;
  PAGE = p;
  SEL = sel ?? -1;
  LAST = p;
  LS.set('last', p);
  if (sel != null && sel >= 0) {
    LS.set('lasta', sel);
  } else if (changed) {
    LS.set('lasta', PFIRST[p]);
  }
  if (VIEW != 'read') {
    show('read');
  } else {
    if (changed && SEL < 0) scrollTopReq.value++;
    bus.ping();
  }
  if (SEL >= 0) {
    WidgetsBinding.instance.addPostFrameCallback((_) => scrollToAyah.value = SEL);
  }
}

void goAyah(int i) => goPage(P[i], i);

// ---------- çoklu seçim ----------
void startMulti([int? first]) {
  MSEL = first != null ? {first} : <int>{};
  LASTMS = first ?? -1;
  bus.ping();
}

void endMulti({bool silent = false}) {
  if (MSEL == null) return;
  MSEL = null;
  if (!silent) bus.ping();
}

void toggleMulti(int i) {
  if (MSEL!.contains(i)) {
    MSEL!.remove(i);
  } else {
    MSEL!.add(i);
  }
  LASTMS = i;
  bus.ping();
}

List<int> selIds() {
  if (MSEL != null && MSEL!.isNotEmpty) return MSEL!.toList()..sort();
  return SEL >= 0 ? [SEL] : [];
}

List<int> pageIds() => [for (int i = PFIRST[PAGE]; i < PFIRST[PAGE + 1]; i++) i];

List<int> hzIds() => pageIds();

String refRange(List<int> ids) {
  final a = sa(ids.first), b = sa(ids.last);
  return '${sn(a[0])} ${a[0]}:${a[1]}${ids.length > 1 ? '–${b[0] != a[0] ? '${b[0]}:' : ''}${b[1]}' : ''}';
}

int hatimCount() {
  int n = 0;
  for (int p = 1; p <= 604; p++) {
    if (isRead(p)) n++;
  }
  return n;
}

void setBM(int i) {
  BM = {'p': P[i], 'i': i};
  LS.set('bm', BM);
  bus.ping();
}

/// Mushaf değişimi: sayfa numaralı kayıtlar her mushafa ayrı (sitedeki setMus)
Future<bool> setMus(String m) async {
  if (m == (isTR() ? 'tr' : 'med')) return true;
  if (m == 'tr') {
    try {
      await loadTRM();
    } catch (_) {
      return false;
    }
  }
  final i = SEL >= 0 ? SEL : PFIRST[PAGE];
  S['mus'] = m;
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
  PAGE = P[i];
  LAST = PAGE;
  LS.set('last', PAGE);
  saveS();
  bus.ping();
  return true;
}
