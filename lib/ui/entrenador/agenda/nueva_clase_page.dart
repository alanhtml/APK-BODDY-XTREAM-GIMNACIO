import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';

class NuevaClasePage extends StatefulWidget {
  const NuevaClasePage({super.key});

  @override
  State<NuevaClasePage> createState() => _NuevaClasePageState();
}

class _NuevaClasePageState extends State<NuevaClasePage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  
  final Color neonGreen = const Color(0xFF39FF14);
  final Color cardColor = const Color(0xFF111111);
  final Color borderColor = const Color(0xFF2D2D2D);

  String _nombre = '';
  String _tipo = 'Crossfit';
  int _cupos = 15;
  DateTime _fecha = DateTime.now();
  TimeOfDay _hora = const TimeOfDay(hour: 8, minute: 0);

  final List<String> _tiposClase = ['Crossfit', 'Yoga', 'Spinning', 'Funcional', 'Boxeo', 'Zumba'];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: neonGreen,
              onPrimary: Colors.black,
              surface: const Color(0xFF1A1A1A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _fecha) {
      setState(() {
        _fecha = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _hora,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: neonGreen,
              onPrimary: Colors.black,
              surface: const Color(0xFF1A1A1A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _hora) {
      setState(() {
        _hora = picked;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      _formKey.currentState!.save();
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final trainer = authProvider.userData;
      final trainerId = authProvider.user?.uid;

      if (trainerId == null) return;

      try {
        String horaStr = "${_hora.hour.toString().padLeft(2, '0')}:${_hora.minute.toString().padLeft(2, '0')}";
        
        await _authService.createClass(
          nombre: _nombre,
          instructor: trainer?['nombre'] ?? 'Entrenador',
          instructorId: trainerId,
          hora: horaStr,
          fecha: _fecha,
          cupos: _cupos,
          tipo: _tipo,
        );

        // Notificar a todos sus alumnos sobre la nueva clase
        final students = await _authService.getTrainerStudents(trainerId).first;
        for (var student in students) {
          await _authService.sendNotification(
            toUserId: student['id'],
            title: 'NUEVA CLASE DISPONIBLE',
            body: 'Se ha programado una clase de $_tipo: $_nombre para el ${_fecha.day}/${_fecha.month}.',
            type: 'clase',
          );
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Clase "$_nombre" creada y alumnos notificados'), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('NUEVA CLASE', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: neonGreen)),
        backgroundColor: const Color(0xFF0C1609),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DETALLES DE LA SESIÓN', 
                style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
              const SizedBox(height: 24),
              
              // Nombre de la Clase
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Nombre de la Clase', Icons.fitness_center),
                validator: (val) => val == null || val.isEmpty ? 'Ingresa un nombre' : null,
                onSaved: (val) => _nombre = val ?? '',
              ),
              const SizedBox(height: 20),

              // Tipo de Clase (Dropdown)
              DropdownButtonFormField<String>(
                value: _tipo,
                dropdownColor: cardColor,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Tipo de Actividad', Icons.category),
                items: _tiposClase.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _tipo = val!),
              ),
              const SizedBox(height: 20),

              // Cupos
              TextFormField(
                initialValue: '15',
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Cupos Disponibles', Icons.people),
                validator: (val) => val == null || int.tryParse(val) == null ? 'Ingresa un número válido' : null,
                onSaved: (val) => _cupos = int.parse(val!),
              ),
              const SizedBox(height: 32),

              Text('FECHA Y HORARIO', 
                style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Fecha', style: TextStyle(color: Colors.white38, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text("${_fecha.day}/${_fecha.month}/${_fecha.year}", 
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Hora', style: TextStyle(color: Colors.white38, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(_hora.format(context), 
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 48),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: neonGreen,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: neonGreen.withOpacity(0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3),
                      )
                    : Text('CREAR CLASE PROGRAMADA', 
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white38),
      prefixIcon: Icon(icon, color: neonGreen, size: 20),
      fillColor: cardColor,
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: neonGreen),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
