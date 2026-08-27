import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/auth/perfil_fisico_page.dart';

/// Usage: ingreso "75" en el campo "Peso"
Future<void> ingreso75EnElCampoPeso(WidgetTester tester) async {
  // Asegurarnos que estamos en la página
  bool found = false;
  for (int i = 0; i < 20; i++) {
    if (find.byType(TextField).evaluate().isNotEmpty) {
      found = true;
      break;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }

  // En PerfilFisicoPage, el primer TextField es Peso
  // Como parece haber duplicados, usamos el primero que encontremos pero sin at(0) si causa problemas con enterText
  final finder = find.descendant(
    of: find.byType(PerfilFisicoPage).last,
    matching: find.byType(TextFormField),
  ).at(0);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, '75');
  await tester.pump();
}
