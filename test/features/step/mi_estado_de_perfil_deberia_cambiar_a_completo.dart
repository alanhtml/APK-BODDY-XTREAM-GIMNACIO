import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bodyxtream/providers/auth_provider.dart';
import 'package:flutter/material.dart';

/// Usage: mi estado de perfil deberia cambiar a completo
Future<void> miEstadoDePerfilDeberiaCambiarACompleto(
    WidgetTester tester) async {
  final authProvider = Provider.of<AuthProvider>(tester.element(find.byType(MaterialApp).first), listen: false);
  expect(authProvider.isProfileComplete, isTrue);
}
