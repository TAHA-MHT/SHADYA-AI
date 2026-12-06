import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Historique local des vérifications (reste sur le téléphone).
class XsStore {
  static const _k = 'xs_hist';

  static Future<List<Map<String, dynamic>>> all() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_k) ?? [])
        .map((e) => json.decode(e) as Map<String, dynamic>)
        .toList();
  }

  static Future<void> add(String kind, String title, String result) async {
    final p = await SharedPreferences.getInstance();
    final l = p.getStringList(_k) ?? [];
    l.insert(0, json.encode({'kind': kind, 'title': title, 'result': result, 'at': DateTime.now().toIso8601String()}));
    await p.setStringList(_k, l.take(200).toList());
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_k);
  }
}
