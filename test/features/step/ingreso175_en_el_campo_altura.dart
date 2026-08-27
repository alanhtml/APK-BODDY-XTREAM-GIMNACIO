import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/auth/perfil_fisico_page.dart';

/// Usage: ingreso "175" en el campo "Altura"
Future<void> ingreso175EnElCampoAltura(WidgetTester tester) async {
  // En PerfilFisicoPage, el segundo TextField es Altura
  final finder = find.descendant(
    of: find.byType(PerfilFisicoPage).last,
    matching: find.byType(TextFormField),
  ).at(1);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, '175');
  await tester.pump();
}
