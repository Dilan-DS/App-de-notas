import 'package:flutter/material.dart';

import '../data/preferences/theme_preferences.dart';

/// Controla el tema. El valor inicial se lee ANTES de abrir la app (main.dart)
/// para que no aparezca un destello del tema claro.
class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs, this._modoOscuro);

  final ThemePreferences _prefs;
  bool _modoOscuro;

  bool get modoOscuro => _modoOscuro;
  ThemeMode get themeMode => _modoOscuro ? ThemeMode.dark : ThemeMode.light;

  static Future<ThemeController> cargar([ThemePreferences? prefs]) async {
    final p = prefs ?? ThemePreferences();
    return ThemeController(p, await p.leerModoOscuro());
  }

  Future<void> cambiar(bool valor) async {
    _modoOscuro = valor; // el tema cambia de inmediato
    notifyListeners();
    await _prefs.guardarModoOscuro(valor); // y se guarda en SharedPreferences
  }
}
