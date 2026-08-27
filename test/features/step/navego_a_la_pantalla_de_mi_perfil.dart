import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/auth/perfil_fisico_page.dart';

/// Usage: navego a la pantalla de "Mi Perfil"
Future<void> navegoALaPantallaDeMiPerfil(WidgetTester tester) async {
  // En el flujo de AuthWrapper, si el perfil no está completo, redirige automáticamente a PerfilFisicoPage
  bool found = false;
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(PerfilFisicoPage).evaluate().isNotEmpty) {
      found = true;
      break;
    }
  }
  
  if (!found) {
    debugPrint('No se encontró PerfilFisicoPage. Widgets presentes:');
    for (var widget in tester.allWidgets) {
       if (widget is Text) debugPrint('Text: ${widget.data}');
    }
  }

  expect(find.byType(PerfilFisicoPage), findsAtLeastNWidgets(1));
}
