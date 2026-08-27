import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'welcome_page.dart';
import 'perfil_fisico_page.dart';
import 'membership_expired_page.dart';
import '../cliente/cliente_dashboard.dart';
import '../entrenador/entrenador_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // 1. Si no hay usuario, ir a Bienvenida
    if (authProvider.user == null) {
      return const WelcomePage();
    }

    // 2. Esperar a que se cargue el rol desde Firestore
    if (authProvider.userRole == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF39FF14)),
        ),
      );
    }

    final String role = authProvider.userRole!.toLowerCase();

    // 3. Redirección por Rol
    if (role == 'entrenador') {
      return const EntrenadorDashboard();
    } else if (role == 'cliente') {
      // Validar Membresía
      if (!authProvider.membresiaActiva) {
        return const MembershipExpiredPage();
      }

      // Si es cliente, verificamos si completó su perfil físico
      if (!authProvider.isProfileComplete) {
        return const PerfilFisicoPage();
      }
      return const ClienteDashboard();
    } else if (role == 'admin') {
      // Por ahora los admin van al dashboard de cliente o uno propio si lo creas
      return const ClienteDashboard();
    }

    // Si el rol no es reconocido
    return const WelcomePage();
  }
}
