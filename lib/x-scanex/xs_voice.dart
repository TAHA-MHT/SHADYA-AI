import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'xs_i18n.dart';

/// Guidage vocal : l'application parle, pour que chacun puisse l'utiliser sans savoir lire.
class XsVoice {
  static final FlutterTts _tts = FlutterTts();
  static final ValueNotifier<bool> on = ValueNotifier<bool>(true);

  static Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    on.value = p.getBool('xs_voice') ?? true;
  }

  static Future<void> toggle() async {
    on.value = !on.value;
    final p = await SharedPreferences.getInstance();
    await p.setBool('xs_voice', on.value);
    if (!on.value) await stop();
  }

  static Future<void> say(String text) async {
    if (!on.value) return;
    try {
      await _tts.stop();
      await _tts.setLanguage({'fr': 'fr-FR', 'en': 'en-US', 'ar': 'ar'}[XS.lang] ?? 'fr-FR');
      await _tts.setSpeechRate(0.42);
      await _tts.speak(text);
    } catch (_) {}
  }

  static Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
