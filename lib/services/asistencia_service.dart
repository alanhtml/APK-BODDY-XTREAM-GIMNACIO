import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class AsistenciaService {
  // Nota: En un entorno real, usarías una variable de entorno o config para la URL
  final String baseUrl = 'http://localhost:3000/api/asistencia'; // Cambiar por la IP local en dispositivo físico

  Future<Map<String, dynamic>> registrarAsistenciaQR({
    required String uid,
    required String qrToken,
  }) async {
    try {
      // Intentamos primero por API para activar el molinete/IoT si está configurado
      // Si falla por ser localhost en emulador, podríamos caer a escritura directa en Firestore
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': uid,
          'qr_token': qrToken,
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al registrar asistencia');
      }
    } catch (e) {
      // Fallback: Registro directo en Firestore si la API no es alcanzable
      // Esto asegura que la asistencia se marque aunque el servidor web tenga problemas de red local
      return await _registrarDirectoFirestore(uid, qrToken);
    }
  }

  Future<Map<String, dynamic>> _registrarDirectoFirestore(String uid, String qrToken) async {
    // Validar token localmente si es posible (siguiendo la lógica de la web)
    final expectedToken = 'BODY_XTREAM_ACCESS_${DateTime.now().millisecondsSinceEpoch ~/ 30000}';
    
    // Permitimos un pequeño margen de error por desincronización de relojes (token anterior)
    final prevToken = 'BODY_XTREAM_ACCESS_${(DateTime.now().millisecondsSinceEpoch ~/ 30000) - 1}';

    if (qrToken != expectedToken && qrToken != prevToken) {
      throw Exception('Código QR inválido o expirado');
    }

    final userDoc = await FirebaseFirestore.instance.collection('usuarios').doc(uid).get();
    if (!userDoc.exists) throw Exception('Usuario no encontrado');

    final userData = userDoc.data()!;
    final bool esVigente = userData['membresia_activa'] ?? false;

    final asistenciaData = {
      'nombre': (userData['nombre'] ?? 'USUARIO').toString().toUpperCase(),
      'plan': userData['plan'] ?? 'SIN PLAN',
      'estado': esVigente ? 'ACCESO PERMITIDO' : 'ACCESO DENEGADO',
      'color': esVigente ? 'green' : 'red',
      'fecha': FieldValue.serverTimestamp(),
      'metodo': 'APP QR',
      'uid': uid,
    };

    await FirebaseFirestore.instance.collection('asistencias').add(asistenciaData);

    if (esVigente) {
      await FirebaseFirestore.instance.collection('dispositivos').doc('molinete_principal').set({
        'comando': 'OPEN',
        'timestamp': FieldValue.serverTimestamp(),
        'usuario': userData['nombre']
      });
    }

    return {
      'msg': 'OK',
      'status': asistenciaData['estado'],
      'nombre': userData['nombre']
    };
  }
}
