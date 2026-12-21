import 'package:shared_preferences/shared_preferences.dart';

/// Guarda en SharedPreferences (pares clave-valor) si el modo oscuro está activo.
class ThemePreferences {
  static const claveModoOscuro = 'modo_oscuro';

  Future<bool> leerModoOscuro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(claveModoOscuro) ?? false;
  }

  Future<void> guardarModoOscuro(bool valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(claveModoOscuro, valor);
  }
}
