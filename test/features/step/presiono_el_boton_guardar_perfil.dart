import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/auth/perfil_fisico_page.dart';

/// Usage: presiono el boton "GUARDAR PERFIL"
Future<void> presionoElBotonGuardarPerfil(WidgetTester tester) async {
  // El botón en la UI dice 'GUARDAR Y COMENZAR'
  final finder = find.descendant(
    of: find.byType(PerfilFisicoPage),
    matching: find.widgetWithText(ElevatedButton, 'GUARDAR Y COMENZAR'),
  );
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  
  // Pump inicial para disparar el callback
  await tester.pump();
  // Varios pumps para procesar la navegación y estados asíncronos
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
