import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeNotifier extends ChangeNotifier {
  final Box _meta = Hive.box('meta');

  ThemeMode get mode {
    final v = _meta.get('theme_mode');
    return v == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final next = mode == ThemeMode.dark ? 'light' : 'dark';
    await _meta.put('theme_mode', next);
    notifyListeners();
  }
}
