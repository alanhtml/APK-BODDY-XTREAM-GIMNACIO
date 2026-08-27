import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/auth_service.dart';
import 'crear_rutina_page.dart';

class DisenarRutinaPage extends StatefulWidget {
  final Map<String, dynamic> initialStudent;
  final Map<String, dynamic>? initialRoutine;

  const DisenarRutinaPage({
    super.key, 
    required this.initialStudent,
    this.initialRoutine,
  });

  @override
  State<DisenarRutinaPage> createState() => _DisenarRutinaPageState();
}

class _DisenarRutinaPageState extends State<DisenarRutinaPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color bgColor = Colors.black;
  final Color cardColor = const Color(0xFF111111);
  final Color borderColor = const Color(0xFF222222);
  final Color onSurfaceVariant = const Color(0xFFBACCB0);
  
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  String _selectedCategory = 'Fuerza';
  String selectedDifficulty = 'INTERMEDIO';
  bool _isSaving = false;
  
  List<Map<String, dynamic>> _trainingDays = [
    {'nombre_dia': 'Lunes', 'habilitado': true, 'ejercicios': []},
    {'nombre_dia': 'Martes', 'habilitado': true, 'ejercicios': []},
    {'nombre_dia': 'Miércoles', 'habilitado': true, 'ejercicios': []},
    {'nombre_dia': 'Jueves', 'habilitado': true, 'ejercicios': []},
    {'nombre_dia': 'Viernes', 'habilitado': true, 'ejercicios': []},
    {'nombre_dia': 'Sábado', 'habilitado': false, 'ejercicios': []},
    {'nombre_dia': 'Domingo', 'habilitado': false, 'ejercicios': []},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialRoutine != null) {
      _nameController.text = widget.initialRoutine!['nombre'] ?? '';
      _selectedCategory = widget.initialRoutine!['categoria'] ?? 'Fuerza';
      selectedDifficulty = widget.initialRoutine!['dificultad'] ?? 'INTERMEDIO';
      if (widget.initialRoutine!['dias'] != null) {
        _trainingDays = List<Map<String, dynamic>>.from(
          widget.initialRoutine!['dias'].map((d) => {
            'nombre_dia': d['nombre_dia'],
            'habilitado': d['habilitado'] ?? true,
            'ejercicios': List<Map<String, dynamic>>.from(d['ejercicios'] ?? []),
          })
        );
      }
    }
  }

  void _applyTemplate(Map<String, dynamic> template) {
    setState(() {
      _nameController.text = template['nombre'] ?? '';
      _selectedCategory = template['categoria'] ?? 'Fuerza';
      selectedDifficulty = template['dificultad'] ?? 'INTERMEDIO';
      if (template['dias'] != null) {
        _trainingDays = List<Map<String, dynamic>>.from(
          template['dias'].map((d) => {
            'nombre_dia': d['nombre_dia'],
            'habilitado': d['habilitado'] ?? true,
            'ejercicios': List<Map<String, dynamic>>.from(d['ejercicios'] ?? []),
          })
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('ASIGNAR RUTINA', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: neonGreen, fontStyle: FontStyle.italic)),
        iconTheme: IconThemeData(color: neonGreen),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildActionCards(),
            const SizedBox(height: 32),
            Text('CONFIGURACIÓN DEL PLAN', 
              style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
            const SizedBox(height: 16),
            _buildForm(),
            const SizedBox(height: 32),
            _buildDaysList(),
            const SizedBox(height: 40),
            _buildSaveButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCards() {
    return Row(
      children: [
        Expanded(
          child: _buildSquareAction(
            'USAR\nPLANTILLA', 
            Icons.copy_all, 
            neonGreen, 
            _showTemplatesDialog
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSquareAction(
            'NUEVA\nPERSONALIZADA', 
            Icons.edit_note, 
            Colors.white, 
            () {
              setState(() {
                _nameController.clear();
                for (var day in _trainingDays) {
                  day['ejercicios'] = [];
                }
              });
            }
          ),
        ),
      ],
    );
  }

  Widget _buildSquareAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, 
              style: GoogleFonts.spaceGrotesk(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'NOMBRE DE LA RUTINA',
              labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: neonGreen)),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            dropdownColor: cardColor,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'CATEGORÍA',
              labelStyle: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            items: ['Fuerza', 'Cardio', 'Hipertrofia', 'Movilidad'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (val) => setState(() => _selectedCategory = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysList() {
    return Column(
      children: _trainingDays.asMap().entries.map((entry) {
        final index = entry.key;
        final day = entry.value;
        bool isEnabled = day['habilitado'];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isEnabled ? neonGreen.withOpacity(0.1) : Colors.transparent),
          ),
          child: ExpansionTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: Switch(
              value: isEnabled,
              activeColor: neonGreen,
              onChanged: (val) => setState(() => day['habilitado'] = val),
            ),
            title: Text(day['nombre_dia'].toUpperCase(), 
              style: GoogleFonts.montserrat(color: isEnabled ? Colors.white : Colors.white24, fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text('${(day['ejercicios'] as List).length} Ejercicios', 
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
            children: [
              if (isEnabled) ...[
                ... (day['ejercicios'] as List).asMap().entries.map((exEntry) => ListTile(
                  dense: true,
                  title: Text(exEntry.value['nombre'], style: const TextStyle(color: Colors.white)),
                  subtitle: Text('${exEntry.value['series']} x ${exEntry.value['reps']}', style: TextStyle(color: onSurfaceVariant)),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 18),
                    onPressed: () => setState(() => day['ejercicios'].removeAt(exEntry.key)),
                  ),
                )).toList(),
                TextButton.icon(
                  onPressed: () => _addExerciseToDay(index),
                  icon: Icon(Icons.add, color: neonGreen, size: 18),
                  label: Text('AÑADIR EJERCICIO', style: TextStyle(color: neonGreen, fontSize: 11)),
                ),
              ]
            ],
          ),
        );
      }).toList(),
    );
  }

  void _addExerciseToDay(int dayIndex) {
    String name = '';
    String series = '';
    String reps = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('NUEVO EJERCICIO', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Nombre', labelStyle: TextStyle(color: Colors.white38)),
              style: const TextStyle(color: Colors.white),
              onChanged: (val) => name = val,
            ),
            Row(
              children: [
                Expanded(child: TextField(
                  decoration: const InputDecoration(labelText: 'Series', labelStyle: TextStyle(color: Colors.white38)),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (val) => series = val,
                )),
                const SizedBox(width: 12),
                Expanded(child: TextField(
                  decoration: const InputDecoration(labelText: 'Reps', labelStyle: TextStyle(color: Colors.white38)),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (val) => reps = val,
                )),
              ],
            )
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
            onPressed: () {
              if (name.isNotEmpty) {
                setState(() => _trainingDays[dayIndex]['ejercicios'].add({'nombre': name, 'series': series, 'reps': reps}));
                Navigator.pop(context);
              }
            },
            child: const Text('AÑADIR'),
          )
        ],
      ),
    );
  }

  void _showTemplatesDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0C1609),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PLANTILLAS DISPONIBLES', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _authService.getRoutineTemplates(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final templates = snapshot.data!;
                  if (templates.isEmpty) return const Center(child: Text('No hay plantillas guardadas', style: TextStyle(color: Colors.white38)));
                  
                  return ListView.builder(
                    itemCount: templates.length,
                    itemBuilder: (context, index) {
                      final t = templates[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(t['nombre'], style: const TextStyle(color: Colors.white)),
                        subtitle: Text('${t['categoria']} - ${t['dificultad']}', style: TextStyle(color: onSurfaceVariant)),
                        trailing: Icon(Icons.arrow_forward_ios, color: neonGreen, size: 14),
                        onTap: () {
                          _applyTemplate(t);
                          Navigator.pop(context);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: neonGreen, 
          foregroundColor: Colors.black, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          disabledBackgroundColor: neonGreen.withOpacity(0.5)
        ),
        onPressed: _isSaving ? null : _saveRoutine,
        child: _isSaving 
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3))
          : Text(widget.initialRoutine != null ? 'ACTUALIZAR RUTINA' : 'ASIGNAR RUTINA AL ALUMNO', 
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, fontSize: 14)),
      ),
    );
  }

  void _saveRoutine() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa un nombre para la rutina')));
      return;
    }

    setState(() => _isSaving = true);

    final routineData = {
      'nombre': _nameController.text,
      'categoria': _selectedCategory,
      'dificultad': selectedDifficulty,
      'dias': _trainingDays,
      'alumno_id': widget.initialStudent['id'],
      'entrenador_id': widget.initialStudent['entrenador_id'],
      'fecha_creacion': FieldValue.serverTimestamp(),
      'activa': widget.initialRoutine?['activa'] ?? false,
    };

    try {
      if (widget.initialRoutine != null) {
        await FirebaseFirestore.instance.collection('rutinas').doc(widget.initialRoutine!['id']).update(routineData);
      } else {
        await FirebaseFirestore.instance.collection('rutinas').add(routineData);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.initialRoutine != null ? 'Rutina actualizada' : 'Rutina asignada correctamente'),
            backgroundColor: neonGreen,
          )
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
