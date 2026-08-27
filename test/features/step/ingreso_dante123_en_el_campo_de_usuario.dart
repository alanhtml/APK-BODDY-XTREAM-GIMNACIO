import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> ingresoDante123EnElCampoDeUsuario(WidgetTester tester) async {
  final finder = find.byType(TextField).at(0);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, 'dante123');
  await tester.pump();
}
