import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  User? _user;
  String? _userRole;
  Map<String, dynamic>? _userData;
  List<Map<String, dynamic>> _trainingHistory = [];
  bool _isLoading = false;
  bool _isProfileComplete = false;
  bool _membresiaActiva = true;
  bool _pinVerified = false;

  User? get user => _user;
  String? get userRole => _userRole;
  Map<String, dynamic>? get userData => _userData;
  List<Map<String, dynamic>> get trainingHistory => _trainingHistory;
  bool get isLoading => _isLoading;
  bool get isProfileComplete => _isProfileComplete;
  bool get membresiaActiva => _membresiaActiva;
  bool get pinVerified => _pinVerified;
  AuthService get authService => _authService;

  AuthProvider({AuthService? authService}) : _authService = authService ?? AuthService() {
    _authService.user.listen((User? user) async {
      _user = user;
      if (user != null) {
        await _checkStatus(user.uid);
      } else {
        _userRole = null;
        _userData = null;
        _isProfileComplete = false;
        _pinVerified = false;
        _trainingHistory = [];
      }
      notifyListeners();
    });
  }

  Future<void> refreshUserData() async {
    if (_user == null) return;
    await _checkStatus(_user!.uid);
    notifyListeners();
  }

  Future<void> _checkStatus(String uid) async {
    DocumentSnapshot doc = await _authService.getUserData(uid);
    if (doc.exists) {
      _userData = doc.data() as Map<String, dynamic>;
      _userRole = _userData?['rol'];

      if (_userData != null && _userData?['tipo_cuerpo'] != null) {
        String tipo = _userData!['tipo_cuerpo'].toString();
        if (tipo.contains('(')) {
          _userData!['tipo_cuerpo'] = tipo.split(' ')[0];
        }
      }

      _isProfileComplete = _userData?['perfil_fisico_completo'] == true;
      _membresiaActiva = _userData?['membresia_activa'] ?? true;
      
      if (_userRole == 'cliente') {
        await _authService.validateMembership(uid);
        // Recargar el doc después de validar si es necesario
        doc = await _authService.getUserData(uid);
        _userData = doc.data() as Map<String, dynamic>?;
        _membresiaActiva = _userData?['membresia_activa'] ?? true;

        await fetchTrainingHistory();
      }
    } else {
      _userData = null;
      _userRole = null;
      _isProfileComplete = false;
    }
    notifyListeners();
  }

  Future<void> updatePhysicalProfile({
    required String peso,
    required String altura,
    required String tipoCuerpo,
    required String objetivo,
    required String lesiones,
  }) async {
    if (_user == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.updatePhysicalProfile(
        uid: _user!.uid,
        peso: peso,
        altura: altura,
        tipoCuerpo: tipoCuerpo,
        objetivo: objetivo,
        lesiones: lesiones,
      );
      
      if (_userData != null) {
        _userData!['tipo_cuerpo'] = tipoCuerpo;
        _userData!['objetivo'] = objetivo;
        _userData!['perfil_fisico_completo'] = true;
      }
      
      _isProfileComplete = true;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final String idClean = identifier.trim();
      debugPrint("🔑 Intentando login para: $idClean");

      var authData = await _authService.checkAuthorization(idClean);
      
      if (authData == null) {
        throw Exception("El usuario o DNI '$idClean' no fue encontrado.");
      }

      _userData = authData;
      _userRole = authData['rol'];
      String? emailToLogin = authData['email'] ?? authData['correo'];

      if (emailToLogin == null || emailToLogin.isEmpty) {
        throw Exception("El usuario no tiene un correo asociado.");
      }

      try {
        UserCredential? cred = await _authService.signIn(emailToLogin, password);
        if (cred != null && cred.user != null) {
          await _checkStatus(cred.user!.uid);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      } catch (e) {
        if (e.toString().contains('user-not-found') && authData['temp_password'] == password) {
          UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: emailToLogin,
            password: password,
          );
          await _authService.linkAccount(cred.user!.uid, emailToLogin);
          await _checkStatus(cred.user!.uid);
          _isLoading = false;
          notifyListeners();
          return true;
        }
        rethrow;
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
  }

  Future<void> fetchTrainingHistory() async {
    if (_user == null) return;
    try {
      QuerySnapshot query = await _authService.db
          .collection('usuarios')
          .doc(_user!.uid)
          .collection('historial_entrenamientos')
          .orderBy('fecha', descending: true)
          .limit(20)
          .get();
      
      _trainingHistory = query.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint("Error al cargar historial: $e");
    }
  }

  int get trainingStreak {
    if (_userData == null) return 0;
    return _userData!['racha'] ?? 0;
  }
}
