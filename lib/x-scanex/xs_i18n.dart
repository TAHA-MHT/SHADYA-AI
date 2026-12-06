import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'xs_voice.dart';

/// Textes de l'application (fr / en / ar), chargés depuis assets/i18n/*.json
class XS {
  static Map<String, dynamic> _m = {};
  static String lang = 'fr';
  static final ValueNotifier<int> rev = ValueNotifier<int>(0);
  static bool get rtl => lang == 'ar';

  static Future<void> load(String code) async {
    final raw = await rootBundle.loadString('assets/xscanex/i18n/$code.json');
    _m = json.decode(raw) as Map<String, dynamic>;
    lang = code;
    rev.value++;
  }

  static Future<void> set(String code) async {
    await load(code);
    final p = await SharedPreferences.getInstance();
    await p.setString('xs_lang', code);
  }

  static String t(String k) => (_m[k] ?? k).toString();
  static dynamic raw(String k) => _m[k];
}

bool _xsReady = false;

/// Charge la langue et la voix (une seule fois).
Future<void> xsInit() async {
  if (_xsReady) return;
  final p = await SharedPreferences.getInstance();
  await XS.load(p.getString('xs_lang') ?? 'fr');
  await XsVoice.init();
  _xsReady = true;
}

/// Enveloppe chaque écran X-ScanEx : sens de lecture (arabe) et rafraîchissement au changement de langue.
class XsShell extends StatelessWidget {
  const XsShell({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: XS.rev,
        builder: (_, __, ___) => Directionality(
          textDirection: XS.rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child,
        ),
      );
}

void xsOpen(BuildContext c, Widget w) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => XsShell(child: w)));
