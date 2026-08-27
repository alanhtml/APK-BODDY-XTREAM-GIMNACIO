import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationService {
  final FirebaseFirestore _db;

  NotificationService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  Stream<int> getUnreadCount(String uid) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('notificaciones')
        .where('leido', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Escuchar nuevas notificaciones para mostrar un SnackBar o alerta in-app
  void listenToNotifications(String uid, BuildContext context) {
    _db
        .collection('usuarios')
        .doc(uid)
        .collection('notificaciones')
        .where('leido', isEqualTo: false)
        .orderBy('fecha', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        final timestamp = data['fecha'] as Timestamp?;
        
        // Solo mostrar si es muy reciente (evitar mostrar viejas al conectar)
        if (timestamp != null &&
            DateTime.now().difference(timestamp.toDate()).inSeconds < 10) {
          _showInAppNotification(context, data['titulo'] ?? 'Aviso', data['mensaje'] ?? '');
        }
      }
    });
  }

  void _showInAppNotification(BuildContext context, String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF39FF14))),
            Text(message, style: const TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: const Color(0xFF111111),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'VER',
          textColor: const Color(0xFF39FF14),
          onPressed: () {
            // Aquí se podría navegar a la página de notificaciones
          },
        ),
      ),
    );
  }
}
