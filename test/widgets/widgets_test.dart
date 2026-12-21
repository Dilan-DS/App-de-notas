import 'package:app_de_notas/core/theme/app_theme.dart';
import 'package:app_de_notas/widgets/editor_nota_sheet.dart';
import 'package:app_de_notas/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => MaterialApp(theme: AppTheme.claro, home: home);

void main() {
  testWidgets('el estado vacío muestra el mensaje esperado', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: EmptyState())));
    expect(find.text('Todavía no tienes notas'), findsOneWidget);
    expect(find.text('Crea tu primera nota para comenzar.'), findsOneWidget);
  });

  test('validarTitulo rechaza vacío y solo espacios', () {
    expect(validarTitulo(''), isNotNull);
    expect(validarTitulo('   '), isNotNull);
    expect(validarTitulo(null), isNotNull);
    expect(validarTitulo('Hola'), isNull);
  });

  testWidgets('el editor no guarda con título en blanco', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: EditorNotaSheet())));
    await tester.enterText(find.byType(TextFormField).first, '   ');
    await tester.tap(find.text('Guardar nota'));
    await tester.pump();
    expect(find.text('Escribe un título para la nota'), findsOneWidget);
    expect(find.byType(EditorNotaSheet), findsOneWidget);
  });

  testWidgets('el editor muestra el título según el modo', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: EditorNotaSheet())));
    expect(find.text('Nueva nota'), findsOneWidget);
  });
}
