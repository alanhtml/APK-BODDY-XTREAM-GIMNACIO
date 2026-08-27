import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> ingresoPass123EnElCampoDeContrasena(WidgetTester tester) async {
  final finder = find.byType(TextField).at(1);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, 'pass123');
  await tester.pump();
}
