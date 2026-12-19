// Sitedeki style.css tasarım değişkenlerinin karşılığı (4 tema) + simgeler
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'g.dart';

const lapis = Color(0xFF1F3B73), lapis2 = Color(0xFF2B4E91), night = Color(0xFF101A33), night2 = Color(0xFF18264A);
const gold = Color(0xFFC7A04A), gold2 = Color(0xFFE6CD8C), gold3 = Color(0xFF9C7A2C);
const danger = Color(0xFFB4442F), tile = Color(0xFF2E8A85);

class Pal {
  final Color bg, paper, paper2, card, ink, ink2, muted, line, line2, pri, pri2, hl, side, sideInk, sideMuted, gold;
  final bool dark;
  const Pal({
    required this.bg, required this.paper, required this.paper2, required this.card, required this.ink, required this.ink2,
    required this.muted, required this.line, required this.line2, required this.pri, required this.pri2, required this.hl,
    required this.side, required this.sideInk, required this.sideMuted, this.gold = const Color(0xFFC7A04A), this.dark = false,
  });
}

const _light = Pal(
  bg: Color(0xFFEEF1F5), paper: Color(0xFFFBF7EE), paper2: Color(0xFFF3ECDC), card: Colors.white, ink: Color(0xFF17202E),
  ink2: Color(0xFF3A4659), muted: Color(0xFF6A7486), line: Color(0xFFDCE1EA), line2: Color(0xFFE8E2D3), pri: lapis, pri2: lapis2,
  hl: Color(0x42C7A04A), side: night, sideInk: Color(0xFFDCE3F1), sideMuted: Color(0xFF8F9BB5),
);
const _dark = Pal(
  bg: Color(0xFF0C1428), paper: Color(0xFF121C35), paper2: Color(0xFF18244A), card: Color(0xFF152140), ink: Color(0xFFE7EAF2),
  ink2: Color(0xFFC3CADA), muted: Color(0xFF8E99B3), line: Color(0xFF25335A), line2: Color(0xFF2A3760), pri: Color(0xFF8FB0F0),
  pri2: Color(0xFFA9C3F5), hl: Color(0x38C7A04A), side: Color(0xFF080F20), sideInk: Color(0xFFDCE3F1), sideMuted: Color(0xFF8F9BB5), dark: true,
);
const _sepia = Pal(
  bg: Color(0xFFEAE1CF), paper: Color(0xFFF6EDD8), paper2: Color(0xFFEEE2C6), card: Color(0xFFFBF4E4), ink: Color(0xFF33271A),
  ink2: Color(0xFF54452F), muted: Color(0xFF7D6C52), line: Color(0xFFDCCDAF), line2: Color(0xFFDCCDAF), pri: Color(0xFF6B4A1E),
  pri2: Color(0xFF85602A), hl: Color(0x42C7A04A), side: Color(0xFF2E2317), sideInk: Color(0xFFEFE3CB), sideMuted: Color(0xFFB8A47F),
);
const _classic = Pal(
  bg: Color(0xFFE9EEEA), paper: Colors.white, paper2: Color(0xFFF3F5F2), card: Colors.white, ink: Color(0xFF17202E),
  ink2: Color(0xFF3A4659), muted: Color(0xFF6A7486), line: Color(0xFFDCE1EA), line2: Color(0xFFE8E2D3), pri: Color(0xFF0F4D3F),
  pri2: Color(0xFF16634F), hl: Color(0x42C7A04A), side: Color(0xFF0B2E26), sideInk: Color(0xFFDDEBE4), sideMuted: Color(0xFF8EB0A3),
  gold: Color(0xFFA8843A),
);

Pal get pal => switch (S['theme']) { 'dark' => _dark, 'sepia' => _sepia, 'classic' => _classic, _ => _light };

const fUi = 'GolosText', fDisp = 'CormorantGaramond', fBook = 'Literata', fAr = 'AmiriQuran', fSch = 'ScheherazadeNew', fAmiri = 'Amiri';

/// Arapça metin yazı tipi (ayardaki seçim; qcf seçiliyken QCF yüklenemezse Amiri Quran)
String get arFont => switch (S['font']) { 'sch' => fSch, 'amiri2' => fAmiri, _ => fAr };
List<String> get arFallback => const [fAr, fSch];
double get arFs => 30 * ((S['fs'] as num).toDouble()) / 100;
double get arLh => (S['lh'] as num).toDouble();
double get mFs => (S['mfs'] as num).toDouble();

TextStyle ui([double size = 16, FontWeight w = FontWeight.w400, Color? c]) =>
    TextStyle(fontFamily: fUi, fontSize: size, fontWeight: w, color: c ?? pal.ink, height: 1.5);
TextStyle disp([double size = 23, Color? c]) =>
    TextStyle(fontFamily: fDisp, fontSize: size, fontWeight: FontWeight.w600, color: c ?? pal.ink, height: 1.2);
TextStyle book([double? size, Color? c]) =>
    TextStyle(fontFamily: fBook, fontSize: size ?? mFs, color: c ?? pal.ink, height: 1.7);
TextStyle ar([double? size, Color? c, double? h]) => TextStyle(
    fontFamily: arFont, fontFamilyFallback: arFallback, fontSize: size ?? arFs, color: c ?? pal.ink, height: h ?? arLh);

ThemeData themeData() {
  final p = pal;
  return ThemeData(
    brightness: p.dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: p.bg,
    fontFamily: fUi,
    colorScheme: ColorScheme.fromSeed(seedColor: p.pri, brightness: p.dark ? Brightness.dark : Brightness.light, primary: p.pri, surface: p.card),
    dividerColor: p.line,
    splashFactory: InkRipple.splashFactory,
  );
}

/// Sitenin IC sözlüğündeki SVG simgeleri (aynı çizimler)
class Ic extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  const Ic(this.name, {super.key, this.size = 20, this.color});
  static final Map<String, String> _cache = {};
  @override
  Widget build(BuildContext context) {
    final body = (CT['IC'] as Map)[name] as String? ?? '';
    final svg = _cache[name] ??= '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" '
        'stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">${body.replaceAll(RegExp(r'style="[^"]*"'), '')}</svg>';
    final c = color ?? IconTheme.of(context).color ?? DefaultTextStyle.of(context).style.color ?? pal.ink;
    return SvgPicture.string(svg, width: size, height: size, theme: SvgTheme(currentColor: c));
  }
}

/// Logo (sitedeki sekiz köşeli yıldız)
class Logo extends StatelessWidget {
  final double size;
  final Color color;
  const Logo({super.key, this.size = 42, this.color = gold2});
  @override
  Widget build(BuildContext context) => SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round">'
      '<rect x="9" y="9" width="22" height="22"/><rect x="9" y="9" width="22" height="22" transform="rotate(45 20 20)"/>'
      '<circle cx="20" cy="20" r="5.5"/><circle cx="20" cy="20" r="1.6" fill="currentColor"/></svg>',
      width: size, height: size, theme: SvgTheme(currentColor: color));
}

// ---------- ortak küçük parçalar ----------
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;
  final BorderRadius? radius;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 18), this.color, this.onTap, this.radius});
  @override
  Widget build(BuildContext context) {
    final r = radius ?? BorderRadius.circular(14);
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(color: color ?? pal.card, borderRadius: r, border: Border.all(color: pal.line)),
      child: child,
    );
    if (onTap == null) return box;
    return Material(color: Colors.transparent, child: InkWell(borderRadius: r, onTap: onTap, child: box));
  }
}

/// Sitedeki .chip düğmesi
class Chip2 extends StatelessWidget {
  final String? icon;
  final String label;
  final bool on, sm;
  final VoidCallback? onTap;
  const Chip2({super.key, this.icon, required this.label, this.on = false, this.sm = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final fg = on ? Colors.white : pal.ink;
    return Material(
      color: on ? pal.pri : pal.card,
      shape: StadiumBorder(side: BorderSide(color: on ? pal.pri : pal.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: sm ? 10 : 14, vertical: sm ? 5 : 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Ic(icon!, size: sm ? 14 : 18, color: on ? Colors.white : pal.gold), const SizedBox(width: 6)],
            Flexible(child: Text(label, style: ui(sm ? 13 : 14, FontWeight.w500, fg), overflow: TextOverflow.ellipsis)),
          ]),
        ),
      ),
    );
  }
}

/// Sitedeki .btn (dolu) ve .btn.g (ikincil) düğmeleri
class Btn extends StatelessWidget {
  final String? icon;
  final String label;
  final VoidCallback? onTap;
  final bool secondary, small;
  final Color? bg, fg;
  const Btn({super.key, this.icon, required this.label, this.onTap, this.secondary = false, this.small = false, this.bg, this.fg});
  @override
  Widget build(BuildContext context) {
    final b = bg ?? (secondary ? pal.card : pal.pri);
    final f = fg ?? (secondary ? pal.ink : (pal.dark ? night : Colors.white));
    return Material(
      color: b,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: small ? 12 : 18, vertical: small ? 8 : 11),
          decoration: secondary ? BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: pal.line)) : null,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Ic(icon!, size: 16, color: f), const SizedBox(width: 7)],
            Flexible(child: Text(label, style: ui(small ? 14 : 15, FontWeight.w600, f), overflow: TextOverflow.ellipsis)),
          ]),
        ),
      ),
    );
  }
}

/// Sitedeki .ib (simge düğmesi)
class IBtn extends StatelessWidget {
  final String icon;
  final VoidCallback? onTap;
  final String? tip;
  final bool on;
  final Color? color;
  final double size;
  const IBtn(this.icon, {super.key, this.onTap, this.tip, this.on = false, this.color, this.size = 20});
  @override
  Widget build(BuildContext context) {
    final w = InkResponse(
      onTap: onTap,
      radius: 22,
      child: Container(
        width: 40, height: 40, alignment: Alignment.center,
        decoration: on ? BoxDecoration(color: pal.hl, borderRadius: BorderRadius.circular(10)) : null,
        child: Ic(icon, size: size, color: color ?? (on ? pal.pri : null)),
      ),
    );
    return tip == null ? w : Tooltip(message: tip!, child: w);
  }
}

Widget h2(String s) => Padding(padding: const EdgeInsets.fromLTRB(0, 6, 0, 18), child: Text(s, style: disp(34).copyWith(height: 1.15)));
Widget h3(String s) => Padding(padding: const EdgeInsets.fromLTRB(0, 28, 0, 12), child: Text(s, style: disp(23)));

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg, style: ui(14, FontWeight.w500, Colors.white)), backgroundColor: night, behavior: SnackBarBehavior.floating, duration: const Duration(milliseconds: 2200)));
}
