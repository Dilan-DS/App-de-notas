import 'package:flutter/material.dart';

import 'controllers/theme_controller.dart';
import 'core/theme/app_theme.dart';
import 'screens/notas_screen.dart';

class App extends StatelessWidget {
  const App({super.key, required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (_, _) => MaterialApp(
        title: 'Mis Notas',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro,
        darkTheme: AppTheme.oscuro,
        themeMode: themeController.themeMode,
        home: NotasScreen(themeController: themeController),
      ),
    );
  }
}
