import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';

class RegistroMetricaDialog extends StatefulWidget {
  const RegistroMetricaDialog({super.key});

  @override
  State<RegistroMetricaDialog> createState() => _RegistroMetricaDialogState();
}

class _RegistroMetricaDialogState extends State<RegistroMetricaDialog> {
  final _pesoController = TextEditingController();
  final _grasaController = TextEditingController();
  final _musculoController = TextEditingController();
  final Color neonGreen = const Color(0xFF39FF14);
  final Color accentOrange = const Color(0xFFFF5722);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF111111),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.white10),
      ),
      title: Text('REGISTRAR MÉTRICAS', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildField('Peso Corporal (kg)', _pesoController, Icons.balance),
          const SizedBox(height: 16),
          _buildField('% Grasa Corporal', _grasaController, Icons.local_fire_department),
          const SizedBox(height: 16),
          _buildField('% Masa Muscular', _musculoController, Icons.fitness_center),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR', style: TextStyle(color: Colors.white38))),
        ElevatedButton(
          onPressed: _saveMetrics,
          style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
          child: const Text('GUARDAR', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: neonGreen, size: 20),
        filled: true,
        fillColor: Colors.black,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  void _saveMetrics() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final service = AuthService();

    try {
      await service.updateBodyMetrics(
        uid: auth.user!.uid,
        peso: double.parse(_pesoController.text),
        grasa: double.parse(_grasaController.text),
        musculo: double.parse(_musculoController.text),
      );
      if (mounted) {
        auth.refreshUserData();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Métricas actualizadas con éxito')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
