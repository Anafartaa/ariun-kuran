// Ses oynatıcı (sitedeki AU/PL, playQueue, playCur, onended, kelime takibi)
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'g.dart';
import 'state.dart';
import 'theme.dart';

List<dynamic> get RECITERS => CT['RECITERS'] as List;
Map<String, dynamic> get REC_OLD => CT['REC_OLD'] as Map<String, dynamic>;
List<dynamic> recOf(String id) {
  final k = REC_OLD[id] ?? id;
  return RECITERS.firstWhere((x) => x[0] == k, orElse: () => RECITERS[0]) as List;
}

String recLbl(List r) {
  if (lang == 'kk' || lang == 'ky') {
    final l = ((CT['I18X'] as Map)[lang]?['recit'] as List?);
    final k = RECITERS.indexOf(r);
    if (l != null && k >= 0 && k < l.length && l[k] != null) return l[k];
    return r[3];
  }
  return r[lang == 'en' ? 3 : 1];
}

String recName(String id) => recLbl(recOf(id));

/// Seçicideki sıra: Kral Fahd hafızları, Diyanet hafızları, diğerleri (sitedeki gibi)
List<List> recOrder() => [
      ...RECITERS.where((r) => r.length > 5 && r[5] == 1).cast<List>(),
      ...RECITERS.where((r) => r.length > 6 && r[6] != null).cast<List>(),
      ...RECITERS.where((r) => !(r.length > 5 && r[5] == 1) && !(r.length > 6 && r[6] != null)).cast<List>(),
    ];

const DIB_SND = 'https://webdosya.diyanet.gov.tr/kuran/kuranikerim/Sound/';
String ayURL(int i, [String? rec]) {
  final r = recOf(rec ?? S['rec']);
  if (r.length > 6 && r[6] != null) {
    final x = sa(i);
    return '$DIB_SND${r[6]}/${x[0]}_${x[1]}.mp3';
  }
  return 'https://cdn.islamic.network/quran/audio/${r[4]}/${r[0]}/${i + 1}.mp3';
}

String bismURL(int i) {
  final r = recOf(S['rec']);
  return r.length > 6 && r[6] != null ? '$DIB_SND${r[6]}/${sa(i)[0]}_0.mp3' : ayURL(0);
}

const WTREC = {'ar.alafasy', 'ar.minshawi', 'ar.abdulbasitmurattal', 'ar.abdurrahmaansudais', 'ar.shaatree'};
final Map<String, List?> _WT = {};
List? wtOf() {
  final r = recOf(S['rec']);
  final String? k = r.length > 6 && r[6] != null ? r[6] : (WTREC.contains(r[0]) ? r[0] : null);
  if (k == null) return null;
  if (!_WT.containsKey(k)) {
    _WT[k] = null;
    rootBundle.loadString('assets/data/wt/$k.json').then((s) => _WT[k] = jsonDecode(s) as List).catchError((_) => const <dynamic>[]);
  }
  return _WT[k];
}

num repN(dynamic v) => v == 'inf' ? double.infinity : (num.tryParse('$v') ?? 1);

class Player extends ChangeNotifier {
  final AudioPlayer au = AudioPlayer();
  List<int> queue = [];
  int pos = 0, cur = -1, ayCnt = 0, rgCnt = 0, err = 0;
  bool playing = false, inBism = false, open = false;
  bool fpause = false; // kullanıcı kaydırınca takip durur
  final word = ValueNotifier<int>(-1); // o an okunan kelime
  final prog = ValueNotifier<double>(0);
  bool _busy = false;
  void Function(int)? onCur; // Elifba «Sırayla oku» işareti

  Player() {
    au.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed && !_busy) _ended();
    });
    au.positionStream.listen((p) {
      final d = au.duration;
      prog.value = d == null || d.inMilliseconds == 0 ? 0 : (p.inMilliseconds / d.inMilliseconds).clamp(0, 1);
      _wordSync(p);
    });
  }

  void _wordSync(Duration p) {
    final w = wtOf();
    int k = -1;
    if (w != null && cur >= 0 && !inBism && playing && cur < w.length) {
      final ts = w[cur];
      if (ts is List && ts.isNotEmpty) {
        final ms = p.inMilliseconds;
        k = 0;
        for (int j = 0; j < ts.length; j++) {
          if (ts[j] != null && ts[j] <= ms + 60) k = j;
        }
      }
    }
    if (word.value != k) word.value = k;
  }

  List<int> buildQueue(int from) {
    int end;
    if (S['range'] == 'page') {
      end = PFIRST[(P[from] + 1).clamp(1, 605)];
    } else if (S['range'] == 'surah') {
      end = START[SUR[from]] + C[SUR[from]];
    } else {
      end = N;
    }
    return [for (int i = from; i < end; i++) i];
  }

  void playQueue(List<int> q, [int p = 0]) {
    if (q.isEmpty) {
      toast(ctx, t('plEmpty'));
      return;
    }
    queue = q;
    pos = p;
    ayCnt = 0;
    rgCnt = 0;
    open = true;
    playCur(true);
  }

  void playFrom(int i) => playQueue(buildQueue(i), 0);

  MediaItem _meta(int i) {
    final x = sa(i);
    return MediaItem(id: '${S['rec']}:$i:${inBism ? 'b' : ''}', title: '${sn(x[0])} ${x[0]}:${x[1]}', artist: recName(S['rec']), album: t('app'));
  }

  Future<void> _load(String url, int i) async {
    _busy = true;
    try {
      await au.setAudioSource(AudioSource.uri(Uri.parse(url), tag: _meta(i)));
      await au.setSpeed((S['rate'] as num).toDouble());
      _busy = false;
      au.play();
    } catch (e) {
      _busy = false;
      if (e is PlayerInterruptedException) return;
      err++;
      stop();
      toast(ctx, t('audioErr'));
    }
  }

  void playCur(bool allowBism) {
    if (pos >= queue.length) {
      stop();
      return;
    }
    final i = queue[pos];
    final x = sa(i);
    inBism = allowBism && x[1] == 1 && x[0] != 1 && x[0] != 9;
    playing = true;
    _setCur(i);
    notifyListeners();
    _load(inBism ? bismURL(i) : ayURL(i), i);
  }

  void _setCur(int i) {
    cur = i;
    word.value = -1;
    onCur?.call(i);
    if (onCur == null && i >= 0) setLastA(i);
    if (VIEW == 'read' && S['follow'] == true && !fpause) {
      if (!onPage(i)) {
        goPage(P[i], null, true);
      } else {
        scrollToAyah.value = -1;
        scrollToAyah.value = i;
      }
    }
    bus.ping();
  }

  void _ended() {
    if (!playing) return;
    if (inBism) {
      inBism = false;
      final i = queue[pos];
      notifyListeners();
      bus.ping();
      _load(ayURL(i), i);
      return;
    }
    ayCnt++;
    if (ayCnt < repN(S['repA'])) {
      au.seek(Duration.zero);
      au.play();
      return;
    }
    ayCnt = 0;
    pos++;
    if (pos >= queue.length) {
      rgCnt++;
      if (rgCnt < repN(S['repR'])) {
        pos = 0;
        playCur(true);
        return;
      }
      stop(true);
      return;
    }
    playCur(sa(queue[pos])[1] == 1);
  }

  void toggle() {
    open = true;
    if (playing) {
      au.pause();
      playing = false;
      _changed();
      return;
    }
    if (queue.isNotEmpty && cur >= 0 && au.audioSource != null) {
      au.play();
      playing = true;
      _changed();
      return;
    }
    if (MSEL != null && MSEL!.isNotEmpty) {
      playQueue(MSEL!.toList()..sort());
      return;
    }
    playFrom(SEL >= 0 ? SEL : PFIRST[PAGE]);
  }

  void stop([bool done = false]) {
    au.pause();
    playing = false;
    if (done) cur = -1;
    _changed();
  }

  void close() {
    au.pause();
    playing = false;
    open = false;
    fpause = false;
    _changed();
  }

  void skip(int d) {
    if (queue.isEmpty) return;
    pos = (pos + d).clamp(0, queue.length - 1);
    ayCnt = 0;
    playCur(false);
  }

  void setRec(String id) {
    S['rec'] = id;
    saveS();
    if (cur >= 0) {
      final was = playing;
      playCur(false);
      if (!was) au.pause();
    }
    _changed();
  }

  void setRate(double r) {
    S['rate'] = r;
    saveS();
    au.setSpeed(r);
    _changed();
  }

  void setRange(String r) {
    S['range'] = r;
    saveS();
    if (cur >= 0) {
      queue = buildQueue(cur);
      pos = 0;
    }
    _changed();
  }

  void ping() => notifyListeners();

  void _changed() {
    notifyListeners();
    bus.ping();
  }
}

final PL = Player();

Future<void> initAudio() async {
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.kuransudar.audio',
      androidNotificationChannelName: 'Куран Судар',
      androidNotificationOngoing: true,
    );
  } catch (_) {}
}

// ---------- oynatma listesi ----------
List<int> plCollect(String tab, Set<int> picked, int f, int to, int s) {
  final q = <int>[];
  if (tab == 's') {
    for (final x in picked.toList()..sort()) {
      for (int a = 1; a <= C[x - 1]; a++) {
        q.add(gi(x, a));
      }
    }
  } else if (tab == 'j') {
    for (final x in picked.toList()..sort()) {
      for (int i = JFIRST[x]; i < (x < 30 ? JFIRST[x + 1] : N); i++) {
        q.add(i);
      }
    }
  } else if (tab == 'p') {
    f = f.clamp(1, 604);
    to = to.clamp(f, 604);
    for (int i = PFIRST[f]; i < PFIRST[to + 1]; i++) {
      q.add(i);
    }
  } else {
    f = f.clamp(1, C[s - 1]);
    to = to.clamp(f, C[s - 1]);
    for (int a = f; a <= to; a++) {
      q.add(gi(s, a));
    }
  }
  return q;
}

Widget plIcon(bool playing, {double size = 20, Color? color}) => Ic(playing ? 'pause' : 'play', size: size, color: color);
