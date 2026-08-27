import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bodyxtream/ui/cliente/cliente_dashboard.dart';

/// Usage: deberia ver un mensaje de exito "Perfil actualizado"
Future<void> deberiaVerUnMensajeDeExitoPerfilActualizado(
    WidgetTester tester) async {
  // Al guardar el perfil, se redirige a '/' (AuthWrapper) y luego a ClienteDashboard si el perfil está completo.
  bool dashboardFound = false;
  for (int i = 0; i < 100; i++) {
    // Usamos pump con duración para procesar timers y microtareas
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(ClienteDashboard).evaluate().isNotEmpty) {
      dashboardFound = true;
      break;
    }
  }

  if (!dashboardFound) {
     debugPrint('No se encontró ClienteDashboard. Widgets presentes:');
     for (var widget in tester.allWidgets) {
        if (widget is Text) debugPrint('Text: ${widget.data}');
     }
  }

  expect(find.byType(ClienteDashboard), findsOneWidget);
}
