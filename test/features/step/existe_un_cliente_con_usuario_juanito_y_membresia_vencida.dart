import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'mock_setup.dart';

Future<void> existeUnClienteConUsuarioJuanitoYMembresiaVencida(
    WidgetTester tester) async {
  final email = 'juanito@gmail.com';
  final password = 'pass123';
  final usuario = 'juanito';

  // Registrar en Mock Auth
  final userCred = await mockAuth.createUserWithEmailAndPassword(email: email, password: password);
  final uid = userCred.user!.uid;

  // Guardar datos en Mock Firestore con membresía inactiva
  await mockFirestore.collection('usuarios').doc(uid).set({
    'nombre': 'Juanito',
    'usuario': usuario,
    'email': email,
    'rol': 'cliente',
    'membresia_activa': false,
    'membresia_fin': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
  });
}
