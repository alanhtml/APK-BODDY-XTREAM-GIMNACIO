import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> presionoElBotonEntrar(WidgetTester tester) async {
  final finder = find.widgetWithText(ElevatedButton, 'ENTRAR');
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  
  // Usamos un bucle de pump para esperar a que termine el loading sin timeout
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
