import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bodyxtream/main.dart';
import 'package:bodyxtream/providers/auth_provider.dart';
import 'mock_setup.dart';
import '../test_helper.dart';

Future<void> laAplicacionEstaIniciada(WidgetTester tester) async {
  setupTestHttpOverrides();
  // Ajustar tamaño de pantalla para evitar que elementos queden fuera de vista
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() => tester.view.resetPhysicalSize());

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => createTestAuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
  
  // Esperar a que cargue la pantalla inicial (WelcomePage)
  bool welcomeFound = false;
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.text('INICIAR SESIÓN').evaluate().isNotEmpty) {
      welcomeFound = true;
      break;
    }
  }

  if (!welcomeFound) {
    debugPrint('No se encontró el botón INICIAR SESIÓN en WelcomePage. Widgets presentes:');
    for (var widget in tester.allWidgets) {
       debugPrint('Widget: ${widget.runtimeType}');
       if (widget is Text) debugPrint(' - Text: ${widget.data}');
    }
  }
  
  final loginBtn = find.text('INICIAR SESIÓN');
  if (loginBtn.evaluate().isNotEmpty) {
    await tester.tap(loginBtn);
    // Esperar a que navegue a LoginPage
    for (int i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(TextField).evaluate().isNotEmpty) break;
    }
  } else {
    debugPrint('Fallo al intentar presionar INICIAR SESIÓN porque no se encontró');
  }
}
