import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> ingresoJuanitoEnElCampoDeUsuario(WidgetTester tester) async {
  // Esperar a que los TextFields estén presentes (LoginPage cargada)
  bool found = false;
  for (int i = 0; i < 20; i++) {
    if (find.byType(TextField).evaluate().isNotEmpty) {
      found = true;
      break;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }

  if (!found) {
    // Si no se encuentran, intentar buscar por texto para diagnosticar
    debugPrint('No se encontraron TextFields. Widgets presentes:');
    for (var widget in tester.allWidgets) {
       if (widget is Text) debugPrint('Text widget: ${widget.data}');
    }
    throw Exception('No se encontró el campo de usuario (TextField) en LoginPage');
  }
  
  final finder = find.byType(TextField).at(0);
  await tester.enterText(finder, 'juanito');
  await tester.pump();
}
