import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bodyxtream/providers/auth_provider.dart';
import 'package:flutter/material.dart';

/// Usage: el cliente no tiene el perfil fisico completo
Future<void> elClienteNoTieneElPerfilFisicoCompleto(WidgetTester tester) async {
  // Buscamos un widget que sepamos que está en pantalla para obtener el context
  final authProvider = Provider.of<AuthProvider>(tester.element(find.byType(MaterialApp).first), listen: false);
  expect(authProvider.isProfileComplete, isFalse);
}
