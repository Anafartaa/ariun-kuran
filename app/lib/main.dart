// Куран Судар — mobil uygulama (sitenin Flutter karşılığı)
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:ui' show PlatformDispatcher;
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'g.dart';
import 'player.dart';
import 'shell.dart';
import 'state.dart';
import 'theme.dart';
import 'vakit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) => debugPrint('FE: ${d.exceptionAsString()}\n${d.stack}');
  PlatformDispatcher.instance.onError = (e, st) {
    debugPrint('PE: $e\n$st');
    return true;
  };
  await initAudio();
  try {
    await initData();
  } catch (e, st) {
    debugPrint('initData: $e\n$st');
    rethrow;
  }
  PAGE = LAST.clamp(1, 604);
  runApp(const App());
  if (!kIsWeb) {
    vkSchedule();
  }
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: bus,
        builder: (context, _) {
          // okurken ekran kapanmasın
          if (!kIsWeb) {
            try {
              WakelockPlus.toggle(enable: VIEW == 'read' || PL.playing);
            } catch (_) {}
          }
          return MaterialApp(
            title: t('app'),
            debugShowCheckedModeBanner: false,
            navigatorKey: navKey,
            scaffoldMessengerKey: msgKey,
            theme: themeData(),
            home: const Shell(),
          );
        },
      );
}
