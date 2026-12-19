// Мөргөлийн цаг (namaz vakitleri) + bildirim. Veri: sitedeki data/vakit (haftalık yenilenir), yoksa uygulamadaki kopya.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzd;
import 'package:timezone/timezone.dart' as tz;

import 'g.dart';
import 'lists.dart';
import 'sheets.dart';
import 'state.dart';
import 'theme.dart';

List<Map<String, dynamic>>? VKI;
final Map<int, Map<String, dynamic>> VKD = {};
int get VKID => ((LS.get('vkid', 15534) ?? 15534) as num).toInt();
set VKID(int v) => LS.set('vkid', v);
String VKNOTE = '';

Future<dynamic> _vkJSON(String name) async {
  try {
    final r = await http.get(Uri.parse('${BASE}data/vakit/$name.json')).timeout(const Duration(seconds: 8));
    if (r.statusCode == 200) {
      final j = jsonDecode(utf8.decode(r.bodyBytes));
      LS.set('vkc_$name', j);
      return j;
    }
  } catch (_) {}
  final c = LS.get('vkc_$name', null);
  if (c != null) return c;
  return jsonDecode(await rootBundle.loadString('assets/data/vakit/$name.json'));
}

Future<List<Map<String, dynamic>>> vkIdx() async => VKI ??= List<Map<String, dynamic>>.from((await _vkJSON('index') as List).map((x) => Map<String, dynamic>.from(x)));
Future<Map<String, dynamic>> vkLoad(int id) async => VKD[id] ??= Map<String, dynamic>.from(await _vkJSON('$id'));
Map<String, dynamic> vkPl(int id) => VKI!.firstWhere((p) => p['id'] == id, orElse: () => VKI!.first);
String vkNm(Map p) => lang == 'en' ? p['en'] : p['mn'];
String vkAm(Map p) => lang == 'en' ? p['ae'] : p['am'];
String hhmm(int v) => '${(v ~/ 60).toString().padLeft(2, '0')}:${(v % 60).toString().padLeft(2, '0')}';

class VkNow {
  final int y, m, d, w, min, sec;
  VkNow(this.y, this.m, this.d, this.w, this.min, this.sec);
}

/// yerin kendi saat dilimindeki şimdiki an (cihazın saat diliminden bağımsız); m 0-tabanlı, w 0=pazar
VkNow vkNow(num tzh) {
  final d = DateTime.now().toUtc().add(Duration(minutes: (tzh * 60).round()));
  return VkNow(d.year, d.month - 1, d.day, d.weekday % 7, d.hour * 60 + d.minute, d.second);
}

class VkDay {
  final List<int> t;
  final List<int> h;
  VkDay(this.t, this.h);
}

VkDay? vkDay(Map o, int y, int m, int d) {
  final d0 = DateTime.parse('${o['d0']}T00:00:00Z');
  final k = (DateTime.utc(y, m + 1, d).difference(d0).inHours / 24).round();
  final tl = o['t'] as List;
  if (k < 0 || k >= tl.length) return null;
  final s = tl[k] as String;
  return VkDay([for (int i = 0; i < 6; i++) int.parse(s.substring(i * 4, i * 4 + 2)) * 60 + int.parse(s.substring(i * 4 + 2, i * 4 + 4))],
      (o['h'][k] as String).split('.').map(int.parse).toList());
}

class VkNext {
  final int i, cur;
  final int? at;
  final double? left;
  final VkDay td;
  final VkNow n;
  VkNext(this.i, this.at, this.left, this.cur, this.td, this.n);
}

VkNext? vkNext(Map o, num tzh) {
  final n = vkNow(tzh);
  final td = vkDay(o, n.y, n.m, n.d);
  if (td == null) return null;
  final now = n.min + n.sec / 60;
  for (int i = 0; i < 6; i++) {
    if (td.t[i] > n.min) return VkNext(i, td.t[i], td.t[i] - now, i - 1, td, n);
  }
  final tm = DateTime.utc(n.y, n.m + 1, n.d + 1);
  final nd = vkDay(o, tm.year, tm.month - 1, tm.day);
  return VkNext(0, nd?.t[0], nd == null ? null : nd.t[0] + 1440 - now, 5, td, n);
}

String vkCd(double? m) {
  if (m == null) return '';
  final s = math.max(0, (m * 60).round());
  return [s ~/ 3600, (s ~/ 60) % 60, s % 60].map((x) => x.toString().padLeft(2, '0')).join(':');
}

String hjS(List<int> h) => '${h[0]} ${tl('hjm')[h[1] - 1]} ${h[2]}';
String gDate(int y, int m, int d, int w) {
  if (lang == 'mn') return '$y оны ${m + 1} сарын $d, ${tl('wd')[w]}';
  final gm = tv('gm');
  return '$d ${gm is List ? gm[m] : m + 1} $y, ${tl('wd')[w]}';
}

Future<void> vkGeo() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) throw 0;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) throw 0;
    final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)));
    await vkIdx();
    const R = math.pi / 180;
    Map? best;
    double bk = 1e9;
    for (final p in VKI!) {
      final a = pos.latitude, b = pos.longitude;
      final x = math.pow(math.sin(((p['la'] as num) - a) * R / 2), 2) +
          math.cos(a * R) * math.cos((p['la'] as num) * R) * math.pow(math.sin(((p['lo'] as num) - b) * R / 2), 2);
      final km = 12742 * math.asin(math.sqrt(x));
      if (km < bk) {
        bk = km;
        best = p;
      }
    }
    VKID = best!['id'];
    VKNOTE = t('vkKm').replaceAll('{0}', vkNm(best)).replaceAll('{1}', '${bk.round()}');
    vkSchedule();
  } catch (_) {
    VKNOTE = t('vkGeoErr');
  }
  bus.ping();
}

/// her saniye geri sayım
final vkTick = ValueNotifier<int>(0);
Timer? _vkT;
void vkStartTick() => _vkT ??= Timer.periodic(const Duration(seconds: 1), (_) => vkTick.value++);

// ---------- ezan bildirimi (uygulamaya özgü; yeni arayüz metni) ----------
const _NT = {
  'mn': ['Мөргөлийн цагийн сануулга', 'Цаг болоход утсанд мэдэгдэл ирнэ.', 'цаг боллоо'],
  'en': ['Prayer time notifications', 'Your phone notifies you when each prayer time begins.', 'time has come'],
  'kk': ['Намаз уақыты туралы хабарлама', 'Әр намаз уақыты кіргенде телефонға хабарлама келеді.', 'уақыты кірді'],
  'ky': ['Намаз убактысы тууралуу эскертме', 'Ар намаз убактысы киргенде телефонго эскертме келет.', 'убактысы кирди'],
};
List<String> get NT => _NT[lang] ?? _NT['mn']!;
final _fln = FlutterLocalNotificationsPlugin();
bool _flnInit = false;
bool get vkNotify => LS.get('vknot', false) == true;

Future<void> _initFln() async {
  if (_flnInit || kIsWeb) return;
  tzd.initializeTimeZones();
  await _fln.initialize(settings: const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
  ));
  _flnInit = true;
}

Future<bool> vkSetNotify(bool on) async {
  if (kIsWeb) return false;
  await _initFln();
  if (on) {
    bool ok = true;
    final a = _fln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (a != null) ok = await a.requestNotificationsPermission() ?? false;
    final i = _fln.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (i != null) ok = await i.requestPermissions(alert: true, sound: true) ?? false;
    if (!ok) return false;
  }
  LS.set('vknot', on);
  await vkSchedule();
  return true;
}

/// önümüzdeki 7 günün beş vakti (güneş doğuşu hariç) için bildirim kurar
Future<void> vkSchedule() async {
  if (kIsWeb) return;
  try {
    await _initFln();
    await _fln.cancelAll();
    if (!vkNotify) return;
    await vkIdx();
    final p = vkPl(VKID);
    final o = await vkLoad(p['id']);
    final tzh = p['tz'] as num;
    final n = vkNow(tzh);
    final now = DateTime.now().toUtc();
    int id = 0;
    const det = NotificationDetails(
      android: AndroidNotificationDetails('vakit', 'Мөргөлийн цаг', importance: Importance.high, priority: Priority.high),
      iOS: DarwinNotificationDetails(presentSound: true),
    );
    for (int k = 0; k < 7; k++) {
      final dt = DateTime.utc(n.y, n.m + 1, n.d + k);
      final dd = vkDay(o, dt.year, dt.month - 1, dt.day);
      if (dd == null) break;
      for (int i = 0; i < 6; i++) {
        if (i == 1) continue;
        final at = dt.add(Duration(minutes: dd.t[i] - (tzh * 60).round()));
        if (!at.isAfter(now)) continue;
        await _fln.zonedSchedule(
          id: id++,
          title: '${tl('vk')[i]} · ${hhmm(dd.t[i])}',
          body: '${vkNm(p)} — ${tl('vk')[i]} ${NT[2]}',
          scheduledDate: tz.TZDateTime.from(at, tz.UTC),
          notificationDetails: det,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  } catch (_) {}
}

// ---------- ekran ----------
class VakitView extends StatefulWidget {
  VakitView({super.key});
  @override
  State<VakitView> createState() => _VakitViewState();
}

class _VakitViewState extends State<VakitView> {
  Map<String, dynamic>? o;
  bool err = false;
  int? loaded;

  @override
  void initState() {
    super.initState();
    vkStartTick();
  }

  void _load() {
    final id = VKID;
    if (loaded == id) return;
    loaded = id;
    o = null;
    vkIdx().then((_) => vkLoad(vkPl(id)['id'])).then((x) {
      if (mounted) setState(() => o = x);
    }).catchError((_) {
      if (mounted) setState(() => err = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    _load();
    if (err) return pageWrap(context, [h2(t('vakit')), CardBox(child: Text(t('vkNo'), style: ui(15, FontWeight.w400, pal.muted)))]);
    if (o == null || VKI == null) return pageWrap(context, [h2(t('vakit')), Text(t('loading'), style: ui(15, FontWeight.w400, pal.muted))]);
    final p = vkPl(VKID);
    return ValueListenableBuilder(
      valueListenable: vkTick,
      builder: (context, _, _) {
        final nx = vkNext(o!, p['tz']);
        final n = vkNow(p['tz']);
        final td = nx?.td;
        final vk = tl('vk'), vkd = tl('vkd');
        // seçici: aymaklara göre gruplu
        final items = <List<dynamic>>[];
        String? am;
        for (final x in VKI!) {
          if (vkAm(x) != am) {
            am = vkAm(x);
          }
          items.add([x['id'], '${vkNm(x)}${vkAm(x) != vkNm(x) ? ' · ${vkAm(x)}' : ''}']);
        }
        final rows = <TableRow>[];
        if (td != null) {
          for (int k = 0; k < 30; k++) {
            final dt = DateTime.utc(n.y, n.m + 1, n.d + k);
            final dd = vkDay(o!, dt.year, dt.month - 1, dt.day);
            if (dd == null) break;
            final today = k == 0;
            rows.add(TableRow(
              decoration: BoxDecoration(color: today ? pal.gold.withValues(alpha: .14) : null, border: Border(bottom: BorderSide(color: pal.line2))),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '${dt.day}.${dt.month.toString().padLeft(2, '0')} ', style: ui(13.5, FontWeight.w700)),
                      TextSpan(text: tl('wds')[dt.weekday % 7], style: ui(12.5, FontWeight.w400, pal.muted)),
                    ])),
                    Text(hjS(dd.h), style: ui(11, FontWeight.w400, pal.muted)),
                  ]),
                ),
                for (final v in dd.t)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4), child: Text(hhmm(v), textAlign: TextAlign.center, style: ui(13.5, today ? FontWeight.w700 : FontWeight.w400))),
              ],
            ));
          }
        }
        return pageWrap(context, [
          h2(t('vakit')),
          Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(width: 300, child: dropdown<int>(p['id'], items, (v) {
              VKID = v;
              VKNOTE = '';
              vkSchedule();
              setState(() {});
            })),
            Btn(icon: 'pin', label: t('vkNear'), secondary: true, onTap: vkGeo),
          ]),
          if (VKNOTE.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(VKNOTE, style: ui(14, FontWeight.w500, pal.ink2))),
          const SizedBox(height: 14),
          if (td == null)
            CardBox(child: Text(t('vkNo'), style: ui(15, FontWeight.w400, pal.muted)))
          else ...[
            CardBox(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 8, spacing: 12, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(vkNm(p), style: disp(26)),
                    Text('${vkAm(p)} · UTC+${p['tz']}', style: ui(13, FontWeight.w400, pal.muted)),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(gDate(n.y, n.m, n.d, n.w), style: ui(14, FontWeight.w500)),
                    Text(hjS(td.h), style: ui(13, FontWeight.w400, gold3)),
                  ]),
                ]),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: night, borderRadius: BorderRadius.circular(12)),
                  child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 6, spacing: 12, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('vkNext'), style: ui(12, FontWeight.w500, const Color(0xFF9FB0D6))),
                      Text('${vk[nx!.i]} · ${nx.at != null ? hhmm(nx.at!) : ''}', style: ui(19, FontWeight.w700, Colors.white)),
                    ]),
                    Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                      Text(vkCd(nx.left), style: ui(26, FontWeight.w700, gold2).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                      const SizedBox(width: 6),
                      Text(t('vkLeft'), style: ui(12, FontWeight.w400, const Color(0xFF9FB0D6))),
                    ]),
                  ]),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (c, b) {
                  final cols = b.maxWidth < 520 ? 3 : 6;
                  return GridView.count(
                    crossAxisCount: cols, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: cols == 3 ? 1.15 : 1,
                    children: [
                      for (int i = 0; i < 6; i++)
                        Container(
                          decoration: BoxDecoration(
                            color: i == nx.i ? pal.gold.withValues(alpha: .18) : (i == nx.cur && i != 1 ? tile.withValues(alpha: .12) : pal.paper2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: i == nx.i ? pal.gold : pal.line, width: i == nx.i ? 1.6 : 1),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(vk[i], textAlign: TextAlign.center, style: ui(13.5, FontWeight.w600)),
                            if (vkd[i].isNotEmpty) Text(vkd[i], textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: ui(11, FontWeight.w400, pal.muted)),
                            const SizedBox(height: 3),
                            Text(hhmm(td.t[i]), style: ui(18, FontWeight.w700, i == nx.i ? gold3 : pal.ink)),
                          ]),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 10),
                Text(t('vkImsak'), style: ui(12.5, FontWeight.w400, pal.muted)),
                if (!kIsWeb) ...[
                  const Divider(height: 24),
                  Row(children: [
                    Ic('clock', size: 18, color: pal.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(NT[0], style: ui(14.5, FontWeight.w600)),
                        Text(NT[1], style: ui(12.5, FontWeight.w400, pal.muted)),
                      ]),
                    ),
                    Switch(
                      value: vkNotify,
                      activeThumbColor: gold,
                      onChanged: (v) async {
                        final ok = await vkSetNotify(v);
                        if (!ok && v && context.mounted) toast(context, t('vkGeoErr'));
                        setState(() {});
                      },
                    ),
                  ]),
                ],
              ]),
            ),
            h3(t('vkMonth')),
            CardBox(
              padding: const EdgeInsets.all(8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 60),
                  child: Table(
                    defaultColumnWidth: const IntrinsicColumnWidth(),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      TableRow(
                        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: pal.line))),
                        children: [
                          Padding(padding: const EdgeInsets.all(6), child: Text(t('vkDate'), style: ui(12.5, FontWeight.w700, pal.muted))),
                          for (final x in vk) Padding(padding: const EdgeInsets.all(6), child: Text(x, textAlign: TextAlign.center, style: ui(12.5, FontWeight.w700, pal.muted))),
                        ],
                      ),
                      ...rows,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ]);
      },
    );
  }
}

/// Ana sayfa kartı (sitedeki homeVk)
class HomeVk extends StatefulWidget {
  final bool hero;
  HomeVk({super.key, this.hero = false});
  @override
  State<HomeVk> createState() => _HomeVkState();
}

class _HomeVkState extends State<HomeVk> {
  // telefon ana ekranının üst kartı: uygulama adı, yer, tarih, sıradaki vakit + geri sayım, günün 6 vakti
  Widget _hero(BuildContext context, int id) {
    final p = o != null && VKI != null ? vkPl(id) : null;
    Widget box(List<Widget> kids) => Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: night,
            gradient: const RadialGradient(center: Alignment(.8, -1.1), radius: 1.4, colors: [Color(0xB02B4E91), night], stops: [0, .65]),
            boxShadow: const [BoxShadow(color: Color(0x40101A33), blurRadius: 24, offset: Offset(0, 10), spreadRadius: -10)],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids),
        );
    final top = Row(children: [
      const Logo(size: 30),
      const SizedBox(width: 10),
      Expanded(child: Text(t('app'), style: disp(21, Colors.white))),
      if (p != null)
        InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => show('vakit'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: Colors.white.withValues(alpha: .1), border: Border.all(color: Colors.white.withValues(alpha: .18))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Ic('pin', size: 13, color: gold2),
              const SizedBox(width: 4),
              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 130), child: Text(vkNm(p), overflow: TextOverflow.ellipsis, style: ui(12.5, FontWeight.w500, Colors.white))),
              const SizedBox(width: 2),
              const Ic('cdn', size: 11, color: Color(0xFFC9D3EA)),
            ]),
          ),
        ),
      IBtn('set', tip: t('settings'), color: Colors.white, onTap: settingsModal),
    ]);
    if (p == null) {
      return box([top, const SizedBox(height: 14), Text(t('welcome'), style: ui(14, FontWeight.w400, const Color(0xFFC9D3EA)))]);
    }
    return ValueListenableBuilder(
      valueListenable: vkTick,
      builder: (c, _, _) {
        final nx = vkNext(o!, p['tz']);
        if (nx == null) return box([top, const SizedBox(height: 12), Text(t('vkNo'), style: ui(13, FontWeight.w400, const Color(0xFFC9D3EA)))]);
        final vk = tl('vk');
        final n = nx.n;
        return InkWell(
          onTap: () => show('vakit'),
          borderRadius: BorderRadius.circular(20),
          child: box([
            top,
            const SizedBox(height: 10),
            Text('${gDate(n.y, n.m, n.d, n.w)} · ${hjS(nx.td.h)}', style: ui(12.5, FontWeight.w400, const Color(0xFFC9D3EA))),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('vkNext'), style: ui(12, FontWeight.w400, const Color(0xFFC9D3EA))),
                  Text('${vk[nx.i]} · ${nx.at != null ? hhmm(nx.at!) : ''}', style: ui(19, FontWeight.w700, Colors.white)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(vkCd(nx.left), style: ui(26, FontWeight.w700, gold2).copyWith(fontFeatures: const [FontFeature.tabularFigures()], height: 1.1)),
                Text(t('vkLeft'), style: ui(11.5, FontWeight.w400, const Color(0xFFC9D3EA))),
              ]),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: Colors.white.withValues(alpha: .07)),
              child: Row(children: [
                for (int i = 0; i < 6; i++)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      decoration: i == nx.i ? BoxDecoration(borderRadius: BorderRadius.circular(10), color: gold2.withValues(alpha: .18), border: Border.all(color: gold2.withValues(alpha: .6))) : null,
                      child: Column(children: [
                        FittedBox(fit: BoxFit.scaleDown, child: Text(vk[i], maxLines: 1, style: ui(11, FontWeight.w500, i == nx.i ? gold2 : const Color(0xFFC9D3EA)))),
                        const SizedBox(height: 2),
                        Text(hhmm(nx.td.t[i]), style: ui(13.5, FontWeight.w700, i == nx.i ? gold2 : Colors.white).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                      ]),
                    ),
                  ),
              ]),
            ),
          ]),
        );
      },
    );
  }

  Map<String, dynamic>? o;
  int? loaded;
  @override
  void initState() {
    super.initState();
    vkStartTick();
  }

  @override
  Widget build(BuildContext context) {
    final id = VKID;
    if (loaded != id) {
      loaded = id;
      vkIdx().then((_) => vkLoad(vkPl(id)['id'])).then((x) {
        if (mounted) setState(() => o = x);
      }).catchError((_) {});
    }
    if (widget.hero) return _hero(context, id);
    if (o == null || VKI == null) return const SizedBox();
    final p = vkPl(id);
    return ValueListenableBuilder(
      valueListenable: vkTick,
      builder: (c, _, _) {
        final nx = vkNext(o!, p['tz']);
        if (nx == null) return const SizedBox();
        final vk = tl('vk');
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CardBox(
            onTap: () => show('vakit'),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Ic('clock', size: 18, color: pal.gold),
                const SizedBox(width: 8),
                Text(t('vakit'), style: ui(15, FontWeight.w700)),
                const Spacer(),
                Text(vkNm(p), style: ui(13, FontWeight.w400, pal.muted)),
              ]),
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t('vkNext'), style: ui(12, FontWeight.w400, pal.muted)),
                    Text('${vk[nx.i]} · ${nx.at != null ? hhmm(nx.at!) : ''}', style: ui(18, FontWeight.w700)),
                  ]),
                ),
                Text(vkCd(nx.left), style: ui(20, FontWeight.w700, gold3).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(width: 4),
                Text(t('vkLeft'), style: ui(11.5, FontWeight.w400, pal.muted)),
              ]),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (int i = 0; i < 6; i++)
                  if (i != 1)
                    Column(children: [
                      Text(vk[i], style: ui(11.5, FontWeight.w500, i == nx.i ? gold3 : pal.muted)),
                      Text(hhmm(nx.td.t[i]), style: ui(14, i == nx.i ? FontWeight.w700 : FontWeight.w500, i == nx.i ? gold3 : pal.ink)),
                    ]),
              ]),
            ]),
          ),
        );
      },
    );
  }
}
