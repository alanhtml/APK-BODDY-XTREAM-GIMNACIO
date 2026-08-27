import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class PerfilFisicoPage extends StatefulWidget {
  const PerfilFisicoPage({super.key});

  @override
  State<PerfilFisicoPage> createState() => _PerfilFisicoPageState();
}

class _PerfilFisicoPageState extends State<PerfilFisicoPage> {
  final _formKey = GlobalKey<FormState>();
  final _pesoController = TextEditingController();
  final _alturaController = TextEditingController();
  String _tipoCuerpo = 'Ectomorfo';
  String _objetivo = 'Ganar Músculo';
  final _lesionesController = TextEditingController();

  final List<String> _tipos = ['Ectomorfo', 'Mesomorfo', 'Endomorfo'];
  final List<String> _objetivos = ['Perder Grasa', 'Ganar Músculo', 'Resistencia', 'Salud/Bienestar'];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final Color neonGreen = const Color(0xFF39FF14);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PERFIL FÍSICO',
                  style: GoogleFonts.montserrat(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: neonGreen,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cuéntanos sobre ti para que tu entrenador pueda diseñar el mejor plan.',
                  style: GoogleFonts.inter(color: const Color(0xFFBACCB0), fontSize: 16),
                ),
                const SizedBox(height: 32),

                _buildLabel('PESO ACTUAL (KG)'),
                _buildTextField(_pesoController, 'Ej: 75.5', Icons.monitor_weight_outlined, isNumber: true),
                
                const SizedBox(height: 20),
                _buildLabel('ALTURA (CM)'),
                _buildTextField(_alturaController, 'Ej: 175', Icons.height, isNumber: true),

                const SizedBox(height: 20),
                _buildLabel('TIPO DE CUERPO'),
                _buildDropdown(_tipos, _tipoCuerpo, (val) => setState(() => _tipoCuerpo = val!)),

                const SizedBox(height: 20),
                _buildLabel('OBJETIVO PRINCIPAL'),
                _buildDropdown(_objetivos, _objetivo, (val) => setState(() => _objetivo = val!)),

                const SizedBox(height: 20),
                _buildLabel('¿ALGUNA LESIÓN O CONDICIÓN?'),
                _buildTextField(_lesionesController, 'Ej: Dolor en rodilla derecha...', Icons.medical_services_outlined, maxLines: 3),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: authProvider.isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: neonGreen,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    child: authProvider.isLoading 
                      ? const CircularProgressIndicator(color: Colors.black)
                      : Text('GUARDAR Y COMENZAR', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      try {
        await auth.updatePhysicalProfile(
          peso: _pesoController.text,
          altura: _alturaController.text,
          tipoCuerpo: _tipoCuerpo,
          objetivo: _objetivo,
          lesiones: _lesionesController.text,
        );
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll("Exception: ", "")),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF39FF14), letterSpacing: 1),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white24),
        prefixIcon: Icon(icon, color: const Color(0xFFBACCB0)),
        filled: true,
        fillColor: const Color(0xFF121212),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Color(0xFF3C4B35))),
      ),
    );
  }

  Widget _buildDropdown(List<String> items, String value, Function(String?) onChanged) {
    // Validar que el valor actual exista en la lista para evitar crash
    final String effectiveValue = items.contains(value) ? value : items.first;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF3C4B35)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: effectiveValue,
          isExpanded: true,
          dropdownColor: const Color(0xFF121212),
          style: const TextStyle(color: Colors.white),
          items: items.map((String item) => DropdownMenuItem(
            value: item,
            child: Text(item),
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
