import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

Future<void> deberiaVerElDashboardDeEntrenadorConElTituloTrainerCommand(
    WidgetTester tester) async {
  // Evitamos pumpAndSettle por animaciones infinitas
  bool found = false;
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    // El título ahora es 'CENTRO DE ENTRENADORES' en el texto
    if (find.textContaining('CENTRO DE ENTRENADORES').evaluate().isNotEmpty) {
      found = true;
      break;
    }
  }
  
  if (!found) {
     debugPrint('Widgets presentes al fallar búsqueda de CENTRO DE ENTRENADORES:');
     for (var widget in tester.allWidgets) {
       if (widget is Text) debugPrint('Text: ${widget.data}');
     }
  }

  expect(find.textContaining('CENTRO DE ENTRENADORES'), findsOneWidget);
}
