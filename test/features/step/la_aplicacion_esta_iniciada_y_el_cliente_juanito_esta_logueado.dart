import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'la_aplicacion_esta_iniciada.dart';
import 'mock_setup.dart';

/// Usage: la aplicacion esta iniciada y el cliente "juanito" esta logueado
Future<void> laAplicacionEstaIniciadaYElClienteJuanitoEstaLogueado(
    WidgetTester tester) async {
  await laAplicacionEstaIniciada(tester);

  final email = 'juanito@gmail.com';
  final password = 'pass123';
  final usuario = 'juanito';

  // Registrar en Mock Auth y obtener UID real del mock
  String uid;
  try {
    final cred = await mockAuth.createUserWithEmailAndPassword(email: email, password: password);
    uid = cred.user!.uid;
  } catch (e) {
    // Si ya existe, nos logueamos para obtener el UID
    final cred = await mockAuth.signInWithEmailAndPassword(email: email, password: password);
    uid = cred.user!.uid;
  }
  // Cerrar sesión para que la prueba empiece desde fuera (WelcomePage/LoginPage)
  await mockAuth.signOut();

  // Guardar datos en Mock Firestore usando el UID del Auth
  await mockFirestore.collection('usuarios').doc(uid).set({
    'nombre': 'Juanito',
    'usuario': usuario,
    'email': email,
    'rol': 'cliente',
    'membresia_activa': true,
    'perfil_fisico_completo': false,
  });

  // Asegurar que el mockAuth devuelva un usuario con el mismo UID
  // En el mock de firebase_auth_mocks, el UID suele ser 'id' o similar.
  // Pero aquí simplemente nos logueamos.

  // Ingresar credenciales
  final textFields = find.byType(TextField);
  if (textFields.evaluate().isEmpty) {
     for (int i = 0; i < 20; i++) {
       await tester.pump(const Duration(milliseconds: 100));
       if (find.byType(TextField).evaluate().isNotEmpty) break;
     }
  }

  await tester.enterText(find.byType(TextField).at(0), usuario);
  await tester.enterText(find.byType(TextField).at(1), password);
  
  final loginBtn = find.widgetWithText(ElevatedButton, 'ENTRAR');
  await tester.tap(loginBtn);
  
  // Esperar a que el AuthWrapper procese el estado
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    // Si llegamos a PerfilFisicoPage, ya terminó el login
    if (find.text('PERFIL FÍSICO').evaluate().isNotEmpty) break;
  }
  
  debugPrint('Estado final del login. Widgets:');
  for (var widget in tester.allWidgets) {
    if (widget is Text) debugPrint('Text: ${widget.data}');
  }
}
