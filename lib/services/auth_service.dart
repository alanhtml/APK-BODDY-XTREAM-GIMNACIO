import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final GoogleSignIn _googleSignIn;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Stream<User?> get user => _auth.authStateChanges();

  FirebaseFirestore get db => _db;

  // --- MÉTODOS DE AUTENTICACIÓN ---

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      
      // En google_sign_in 7.x, el accessToken se obtiene por separado si es necesario
      final authz = await googleUser.authorizationClient.authorizeScopes(['email', 'profile']);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authz.accessToken,
        idToken: googleAuth.idToken,
      );
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      debugPrint("Error en Google Sign-In: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> checkAuthorization(String identifier) async {
    try {
      final id = identifier.trim();
      final idLower = id.toLowerCase();
      
      // Colecciones donde buscar (Prioridad a 'usuarios' según tu DB)
      final colecciones = ['usuarios', 'clientes', 'empleados', 'users'];
      
      for (var colName in colecciones) {
        // Campos exactos de tu base de datos
        final campos = ['usuario_app', 'usuario', 'dni', 'email', 'correo', 'nombre'];
        
        for (var campo in campos) {
          debugPrint("🔎 Buscando '$id' en $colName.$campo");
          
          // Intento 1: Coincidencia exacta tal cual se escribió
          var query = await _db.collection(colName).where(campo, isEqualTo: id).limit(1).get();
          
          // Intento 2: Coincidencia en minúsculas (si el ID tiene letras)
          if (query.docs.isEmpty && id != idLower) {
            query = await _db.collection(colName).where(campo, isEqualTo: idLower).limit(1).get();
          }

          if (query.docs.isNotEmpty) {
            debugPrint("✅ ¡Usuario encontrado en $colName!");
            var data = query.docs.first.data();
            data['docId'] = query.docs.first.id;
            data['actualCollection'] = colName;
            return data;
          }
        }
      }
      debugPrint("⚠️ No se encontró el identificador '$id' en ninguna colección.");
      return null;
    } catch (e) {
      debugPrint("❌ Error en checkAuthorization: $e");
      return null;
    }
  }

  Future<void> linkAccount(String uid, String email, {String? collectionHint}) async {
    // Si sabemos en qué colección estaba, buscamos directamente ahí
    final colecciones = collectionHint != null ? [collectionHint] : ['usuarios', 'clientes', 'empleados'];
    
    for (var col in colecciones) {
      QuerySnapshot query = await _db.collection(col).where('email', isEqualTo: email).get();
      if (query.docs.isEmpty) {
        query = await _db.collection(col).where('correo', isEqualTo: email).get();
      }

      for (var doc in query.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['uid'] = uid;
        data['email'] = email;
        data.remove('temp_password'); // Limpieza de seguridad
        data['lastLogin'] = FieldValue.serverTimestamp();
        
        // Mover a la colección principal 'usuarios' si no estaba ahí
        await _db.collection('usuarios').doc(uid).set(data, SetOptions(merge: true));
        
        // Borrar el documento antiguo si el ID cambió o estaba en otra colección
        if (doc.id != uid || col != 'usuarios') {
          await _db.collection(col).doc(doc.id).delete();
        }
      }
    }
  }

  Future<DocumentSnapshot> getUserData(String uid) async {
    var doc = await _db.collection('usuarios').doc(uid).get();
    if (doc.exists) return doc;
    final colecciones = ['clientes', 'empleados', 'users'];
    for (var col in colecciones) {
      doc = await _db.collection(col).doc(uid).get();
      if (doc.exists) return doc;
    }
    return doc;
  }

  Future<UserCredential?> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() async => await _auth.signOut();

  // --- MÉTODOS DE CLIENTE (Reservas, Rutinas, Progreso) ---

  Stream<List<Map<String, dynamic>>> getClasesByDate(DateTime date) {
    return _db.collection('clases')
        .orderBy('fecha', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> reserveClass(String classId, String userId) async {
    await _db.collection('clases').doc(classId).update({
      'inscritos': FieldValue.arrayUnion([userId]),
      'cupos_disponibles': FieldValue.increment(-1),
    });
  }

  Stream<List<Map<String, dynamic>>> getMyNextClasses(String userId) {
    return _db.collection('clases')
        .where('inscritos', arrayContains: userId)
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('fecha', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> updatePhysicalProfile({
    required String uid,
    required String peso,
    required String altura,
    required String tipoCuerpo,
    required String objetivo,
    required String lesiones,
  }) async {
    await _db.collection('usuarios').doc(uid).update({
      'peso': peso,
      'altura': altura,
      'tipo_cuerpo': tipoCuerpo,
      'objetivo': objetivo,
      'lesiones': lesiones,
      'perfil_fisico_completo': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveRoutineSession({
    required String userId,
    required String routineId,
    required String nombreRutina,
    required List<Map<String, dynamic>> ejercicios,
    required Duration duracion,
  }) async {
    await _db.collection('usuarios').doc(userId).collection('entrenamientos_realizados').add({
      'routineId': routineId,
      'nombreRutina': nombreRutina,
      'ejercicios': ejercicios,
      'duracion_segundos': duracion.inSeconds,
      'fecha': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getTrainingVolumeData(String uid) {
    return _db.collection('usuarios').doc(uid).collection('entrenamientos_realizados')
        .orderBy('fecha', descending: true)
        .limit(7)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          double volumen = 0;
          if (data['ejercicios'] != null) {
            for (var ex in data['ejercicios']) {
              double p = (ex['peso'] ?? 0).toDouble();
              int r = (ex['reps'] ?? 0);
              int s = (ex['series'] ?? 1);
              volumen += p * r * s;
            }
          }
          return {...data, 'volumen': volumen, 'id': doc.id};
        }).toList().reversed.toList());
  }

  Stream<QuerySnapshot> getPhysicalProgress(String uid) {
    return _db.collection('usuarios').doc(uid).collection('metricas_historial')
        .orderBy('fecha', descending: false)
        .snapshots();
  }

  Stream<QuerySnapshot> getPersonalRecords(String uid) {
    return _db.collection('usuarios').doc(uid).collection('records_personales')
        .orderBy('fecha', descending: true)
        .snapshots();
  }

  Future<void> updatePersonalRecord(String uid, String ejercicio, dynamic valor) async {
    await _db.collection('usuarios').doc(uid).collection('records_personales').doc(ejercicio).set({
      'ejercicio': ejercicio,
      'valor': valor,
      'fecha': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // --- NOTIFICACIONES ---

  Future<void> markAllNotificationsAsRead(String uid) async {
    final query = await _db.collection('usuarios').doc(uid).collection('notificaciones').where('leido', isEqualTo: false).get();
    for (var doc in query.docs) {
      await doc.reference.update({'leido': true});
    }
  }

  Future<void> sendNotification({
    required String toUserId,
    required String title,
    required String body,
    required String type,
  }) async {
    await _db.collection('usuarios').doc(toUserId).collection('notificaciones').add({
      'titulo': title,
      'mensaje': body,
      'tipo': type,
      'fecha': FieldValue.serverTimestamp(),
      'leido': false,
    });
  }

  Stream<int> getUnreadCount(String uid) {
    return _db
        .collection('usuarios')
        .doc(uid)
        .collection('notificaciones')
        .where('leido', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // --- MÉTODOS DE ENTRENADOR / STAFF ---

  Stream<List<Map<String, dynamic>>> getTrainerAgenda(String trainerId) {
    return _db.collection('clases')
        .where('instructorId', isEqualTo: trainerId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Stream<List<Map<String, dynamic>>> getTrainerStudents(String trainerId) {
    return _db.collection('usuarios')
        .where('entrenador_id', isEqualTo: trainerId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<List<Map<String, dynamic>>> getAllClientes() async {
    final query = await _db.collection('usuarios').where('rol', isEqualTo: 'cliente').get();
    return query.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
  }

  Future<void> assignStudentToTrainer(String studentId, String trainerId) async {
    await _db.collection('usuarios').doc(studentId).update({'entrenador_id': trainerId});
  }

  Future<void> unassignStudent(String studentId) async {
    await _db.collection('usuarios').doc(studentId).update({'entrenador_id': ''});
  }

  Future<void> toggleAttendance(String classId, String userId, bool isPresent) async {
    if (isPresent) {
      await _db.collection('clases').doc(classId).update({
        'asistentes': FieldValue.arrayUnion([userId]),
      });
    } else {
      await _db.collection('clases').doc(classId).update({
        'asistentes': FieldValue.arrayRemove([userId]),
      });
    }
  }

  Future<Map<String, double>> getTrainerPerformanceStats(String trainerId) async {
    try {
      final studentsQuery = await _db.collection('usuarios')
          .where('entrenador_id', isEqualTo: trainerId)
          .get();
      
      double totalProgress = 0;
      int studentCount = studentsQuery.docs.length;

      for (var studentDoc in studentsQuery.docs) {
        final routinesQuery = await studentDoc.reference.collection('rutinas_asignadas').get();
        if (routinesQuery.docs.isNotEmpty) {
          double studentTotal = 0;
          for (var routine in routinesQuery.docs) {
            studentTotal += (routine.data()['progreso'] ?? 0.0);
          }
          totalProgress += (studentTotal / routinesQuery.docs.length);
        }
      }

      final classesQuery = await _db.collection('clases')
          .where('instructorId', isEqualTo: trainerId)
          .get();
      
      double attendanceRate = 0.0;
      int totalInscritos = 0;
      int totalAsistentes = 0;

      for (var classDoc in classesQuery.docs) {
        final data = classDoc.data();
        final inscritos = (data['inscritos'] as List?)?.length ?? 0;
        final asistentes = (data['asistentes'] as List?)?.length ?? 0;
        
        totalInscritos += inscritos;
        totalAsistentes += asistentes;
      }

      if (totalInscritos > 0) {
        attendanceRate = totalAsistentes / totalInscritos;
      }

      return {
        'asistencia': attendanceRate,
        'rutinas': studentCount > 0 ? totalProgress / studentCount : 0.0,
      };
    } catch (e) {
      debugPrint("Error en getTrainerPerformanceStats: $e");
      return {'asistencia': 0.0, 'rutinas': 0.0};
    }
  }

  Future<List<Map<String, dynamic>>> getTrainerAttendanceTrend(String trainerId) async {
    try {
      final now = DateTime.now();
      List<Map<String, dynamic>> trend = [];

      for (int i = 4; i >= 0; i--) {
        final monthDate = DateTime(now.year, now.month - i, 1);
        final startOfMonth = DateTime(monthDate.year, monthDate.month, 1);
        final endOfMonth = DateTime(monthDate.year, monthDate.month + 1, 0, 23, 59, 59);

        final classesQuery = await _db.collection('clases')
            .where('instructorId', isEqualTo: trainerId)
            .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
            .where('fecha', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
            .get();

        int totalInscritos = 0;
        int totalAsistentes = 0;

        for (var doc in classesQuery.docs) {
          final data = doc.data();
          totalInscritos += (data['inscritos'] as List?)?.length ?? 0;
          totalAsistentes += (data['asistentes'] as List?)?.length ?? 0;
        }

        double ratio = totalInscritos > 0 ? (totalAsistentes / totalInscritos) : 0.0;
        
        trend.add({
          'mes': _getMonthName(monthDate.month),
          'ratio': ratio,
          'asistencias': totalAsistentes,
        });
      }
      return trend;
    } catch (e) {
      debugPrint("Error en getTrainerAttendanceTrend: $e");
      return [];
    }
  }

  String _getMonthName(int month) {
    const names = ['ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC'];
    return names[month - 1];
  }

  Future<void> createClass({
    required String nombre,
    required String instructor,
    required String instructorId,
    required String hora,
    required DateTime fecha,
    required int cupos,
    required String tipo,
  }) async {
    await _db.collection('clases').add({
      'nombre': nombre,
      'instructor': instructor,
      'instructorId': instructorId,
      'hora': hora,
      'fecha': fecha,
      'cupos_totales': cupos,
      'cupos_disponibles': cupos,
      'tipo': tipo,
      'inscritos': [],
      'asistentes': [],
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('notificaciones').add({
      'titulo': '¡Nueva Clase Disponible!',
      'mensaje': 'Se ha programado una nueva clase de $nombre con $instructor a las $hora.',
      'fecha': FieldValue.serverTimestamp(),
      'tipo': 'clase_nueva',
      'leido': false,
    });
  }

  Stream<List<Map<String, dynamic>>> getRoutineTemplates() {
    return _db.collection('rutinas_templates')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> saveRoutineTemplate(Map<String, dynamic> templateData) async {
    await _db.collection('rutinas_templates').add(templateData);
  }

  Stream<List<Map<String, dynamic>>> getStudentRoutines(String studentId) {
    return _db.collection('rutinas')
        .where('alumno_id', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> updateBodyMetrics({
    required String uid,
    required double peso,
    required double grasa,
    required double musculo,
  }) async {
    final batch = _db.batch();
    final userRef = _db.collection('usuarios').doc(uid);
    final historyRef = userRef.collection('metricas_historial').doc();

    batch.set(historyRef, {
      'peso': peso,
      'grasa': grasa,
      'musculo': musculo,
      'fecha': FieldValue.serverTimestamp(),
    });

    batch.update(userRef, {
      'peso_actual': peso,
      'grasa_actual': grasa,
      'musculo_actual': musculo,
      'last_metrics_update': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> deleteRoutine(String studentId, String routineId) async {
    await _db.collection('rutinas').doc(routineId).delete();
  }

  Future<void> cancelClass(String classId) async {
    await _db.collection('clases').doc(classId).delete();
  }

  Future<void> toggleRoutineStatus(String routineId, String studentId, bool active) async {
    final batch = _db.batch();
    
    if (active) {
      final query = await _db.collection('rutinas')
          .where('alumno_id', isEqualTo: studentId)
          .get();
      
      for (var doc in query.docs) {
        batch.update(doc.reference, {'activa': false});
      }
    }
    
    batch.update(_db.collection('rutinas').doc(routineId), {'activa': active});
    await batch.commit();
  }

  Future<void> validateMembership(String uid) async {
    DocumentReference userRef = _db.collection('usuarios').doc(uid);
    DocumentSnapshot userDoc = await userRef.get();
    if (!userDoc.exists) return;
    Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
    if (userData['rol'] == 'cliente' && userData['membresia_activa'] == true) {
      final rawFin = userData['membresia_fin'];
      DateTime? fechaFin;
      if (rawFin is Timestamp) fechaFin = rawFin.toDate();
      if (fechaFin != null && fechaFin.isBefore(DateTime.now())) {
        await userRef.update({'membresia_activa': false});
      }
    }
  }

  Stream<QuerySnapshot> getPaymentHistory(String userId) {
    return _db.collection('pagos')
        .where('usuarioId', isEqualTo: userId)
        .snapshots();
  }

  Stream<DocumentSnapshot> getMembershipPlans() {
    return _db.collection('configuracion').doc('precios').snapshots();
  }
}
