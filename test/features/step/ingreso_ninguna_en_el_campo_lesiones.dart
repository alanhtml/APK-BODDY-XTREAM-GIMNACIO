import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/auth/perfil_fisico_page.dart';

/// Usage: ingreso "Ninguna" en el campo "Lesiones"
Future<void> ingresoNingunaEnElCampoLesiones(WidgetTester tester) async {
  // En PerfilFisicoPage, el tercer TextFormField es Lesiones (después de Peso y Altura)
  final finder = find.descendant(
    of: find.byType(PerfilFisicoPage).last,
    matching: find.byType(TextFormField),
  ).at(2);
  
  await tester.ensureVisible(finder);
  await tester.enterText(finder, 'Ninguna');
  await tester.pump();
}
