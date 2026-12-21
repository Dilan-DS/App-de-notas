import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Se lee el modo oscuro de SharedPreferences antes de dibujar la primera pantalla.
  final themeController = await ThemeController.cargar();
  runApp(App(themeController: themeController));
}
