import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

Future<void> deberiaVerUnMensajeDeErrorQueDigaTuMembresiaNoEstaActiva(
    WidgetTester tester) async {
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Buscamos la pantalla de membresía vencida que acabamos de implementar
  expect(find.text('MEMBRESÍA EXPIRADA'), findsOneWidget);
}
