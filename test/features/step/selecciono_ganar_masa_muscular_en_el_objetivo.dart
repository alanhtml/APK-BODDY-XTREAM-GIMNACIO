import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/auth/perfil_fisico_page.dart';

/// Usage: selecciono "Ganar Masa Muscular" en el objetivo
Future<void> seleccionoGanarMasaMuscularEnElObjetivo(
    WidgetTester tester) async {
  final dropdownFinder = find.descendant(
    of: find.byType(PerfilFisicoPage).last,
    matching: find.byType(DropdownButton<String>),
  );
  // El de objetivo es el segundo (index 1)
  final dropdown = dropdownFinder.at(1);
  await tester.ensureVisible(dropdown);
  await tester.tap(dropdown);
  // Usamos pump manual en lugar de pumpAndSettle por si hay animaciones
  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  
  // Seleccionamos 'Ganar Músculo' que es la opción en la UI
  final itemFinder = find.text('Ganar Músculo').last;
  await tester.ensureVisible(itemFinder);
  await tester.tap(itemFinder);
  
  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
