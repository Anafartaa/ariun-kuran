// Medine mushafı QCF sayfa fontları: siteden TTF indirilir, önbellekte tutulur, FontLoader ile yüklenir
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle, FontLoader;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;

import 'g.dart';

Map<String, dynamic>? _QP;
Future<Map<String, dynamic>> qPages() async =>
    _QP ??= jsonDecode(await rootBundle.loadString('assets/data/qcf_pages.json')) as Map<String, dynamic>;
List? qPageSync(int pg) => _QP?['$pg'] as List?;

final Map<int, Future<bool>> _qf = {};
final Set<int> qfReady = {};
bool QCF_FAIL = false;
bool useQCF() => !QCF_FAIL && S['qcf'] == true;
bool useQF() => !QCF_FAIL && S['font'] == 'qcf';

Future<Uint8List> fetchBytes(String url) async {
  if (kIsWeb) {
    final r = await http.get(Uri.parse(url));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return r.bodyBytes;
  }
  final f = await DefaultCacheManager().getSingleFile(url);
  return f.readAsBytes();
}

String qcfURL(int pg) => '${BASE}mushaf/ttf/QCF_P${pad3(pg)}.ttf';

Future<bool> getQF(int pg) {
  if (pg < 1 || pg > 604) return Future.value(false);
  return _qf[pg] ??= () async {
    try {
      final b = await fetchBytes(qcfURL(pg));
      final l = FontLoader('QCF$pg')..addFont(Future.value(ByteData.view(b.buffer)));
      await l.load();
      qfReady.add(pg);
      return true;
    } catch (_) {
      _qf.remove(pg);
      return false;
    }
  }();
}

/// Sayfa ve komşuları (sitedeki gibi önden yüklenir)
Future<bool> loadQCFPage(int pg) async {
  await qPages();
  final ok = await getQF(pg);
  for (final x in [pg + 1, pg - 1, pg + 2]) {
    getQF(x);
  }
  return ok;
}

// ---------- akan metinde mushaf hattı (âyet → [sayfa, glif] kelimeleri) ----------
final Map<int, List<List>> QW = {};
final Set<int> _QWP = {};
void idxQP(int pg) {
  if (_QWP.contains(pg)) return;
  final L = qPageSync(pg);
  if (L == null) return;
  _QWP.add(pg);
  final seen = <int>{};
  for (final l in L) {
    if (l[0] == 't') {
      for (final w in l[1]) {
        (QW[w[0] as int] ??= []).add([pg, w[1]]);
        seen.add(w[0]);
      }
    }
  }
  for (final i in seen) {
    QW[i]!.sort((x, y) => (x[0] as int) - (y[0] as int));
  }
}

/// Âyetlerin sayfa fontlarını yükler; hazır olunca true
Future<bool> prepFlow(Iterable<int> idx) async {
  await qPages();
  final pages = <int>{};
  for (final i in idx) {
    pages.add(P == PMED ? P[i] : PMED[i]);
    final p = PMED[i];
    pages.add(p);
    if (p < 604) pages.add(p + 1);
  }
  final r = await Future.wait(pages.map(getQF));
  for (final pg in pages) {
    idxQP(pg);
  }
  return r.every((x) => x);
}

/// Bir sayfadaki her kelimenin âyet içindeki sırası (âyet önceki sayfada başladıysa sayım oradan sürer)
List<List<int>> qWordIdx(int pg) {
  final L = qPageSync(pg) ?? const [];
  final wc = <int, int>{};
  final out = <List<int>>[];
  for (final l in L) {
    if (l[0] != 't') continue;
    for (final w in l[1]) {
      final i = w[0] as int;
      if (!wc.containsKey(i)) {
        int c = 0;
        if (PMED[i] < pg) {
          for (final m in qPageSync(pg - 1) ?? const []) {
            if (m[0] == 't') {
              for (final v in m[1]) {
                if (v[0] == i) c++;
              }
            }
          }
        }
        wc[i] = c;
      }
      out.add([i, wc[i]!]);
      wc[i] = wc[i]! + 1;
    }
  }
  return out;
}
