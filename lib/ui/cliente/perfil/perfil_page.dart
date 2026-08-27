import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../membresia/historial_pagos_page.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final TextEditingController _nombreController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Intentar cargar el nombre desde los datos del usuario
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(authProvider.user!.uid).get();
      if (doc.exists) {
        setState(() {
          _nombreController.text = doc.data()?['nombre'] ?? '';
        });
      }
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await FirebaseFirestore.instance.collection('usuarios').doc(authProvider.user!.uid).update({
        'nombre': _nombreController.text.trim(),
      });
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado correctamente')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final Color neonGreen = const Color(0xFF39FF14);
    final Color cardColor = const Color(0xFF1A1A1A);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C1609),
        title: Text('MI PERFIL', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: neonGreen)),
        iconTheme: IconThemeData(color: neonGreen),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit, color: neonGreen),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Color(0xFFf97316), Color(0xFFef4444)]),
                border: Border.all(color: neonGreen, width: 2),
              ),
              child: Center(
                child: Text(
                  authProvider.user?.email?.substring(0, 1).toUpperCase() ?? 'U',
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            // Campo de Nombre
            _buildEditField('NOMBRE COMPLETO', _nombreController, Icons.person_outline, neonGreen, cardColor),
            
            const SizedBox(height: 20),
            
            // Info de solo lectura
            _buildReadOnlyInfo('CORREO ELECTRÓNICO', authProvider.user?.email ?? '', Icons.email_outlined, neonGreen, cardColor),
            const SizedBox(height: 12),
            _buildReadOnlyInfo('ROL ASIGNADO', authProvider.userRole?.toUpperCase() ?? 'CLIENTE', Icons.admin_panel_settings_outlined, neonGreen, cardColor),

            const SizedBox(height: 24),
            
            // Acceso al historial desde perfil como alternativa
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.receipt_long_outlined, color: neonGreen),
              title: Text('HISTORIAL DE PAGOS', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistorialPagosPage())),
            ),
            
            const Divider(color: Colors.white10, height: 40),

            if (_isEditing)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
                  onPressed: _isLoading ? null : _updateProfile,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text('GUARDAR CAMBIOS', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),

            const SizedBox(height: 20),
            
            // Botón Cerrar Sesión
            TextButton.icon(
              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
              label: const Text('CERRAR SESIÓN TOTAL', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              onPressed: () async {
                await authProvider.logout();
                if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, IconData icon, Color neon, Color card) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: _isEditing,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: neon, size: 20),
            filled: true,
            fillColor: _isEditing ? card : Colors.transparent,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.white10)),
            disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyInfo(String label, String value, IconData icon, Color neon, Color card) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.03), borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              Icon(icon, color: neon.withValues(alpha: 0.5), size: 20),
              const SizedBox(width: 12),
              Text(value, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}
