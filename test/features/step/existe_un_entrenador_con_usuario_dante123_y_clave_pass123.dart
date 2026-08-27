import 'package:flutter_test/flutter_test.dart';
import 'mock_setup.dart';

Future<void> existeUnEntrenadorConUsuarioDante123YClavePass123(
    WidgetTester tester) async {
  final email = 'dante@bodyxtream.com';
  final password = 'pass123';
  final usuario = 'dante123';

  // Registrar en Mock Auth
  final userCred = await mockAuth.createUserWithEmailAndPassword(email: email, password: password);
  final uid = userCred.user!.uid;

  // Guardar datos en Mock Firestore con el UID correcto
  await mockFirestore.collection('usuarios').doc(uid).set({
    'nombre': 'Dante',
    'usuario': usuario,
    'email': email,
    'rol': 'entrenador',
  });
}
