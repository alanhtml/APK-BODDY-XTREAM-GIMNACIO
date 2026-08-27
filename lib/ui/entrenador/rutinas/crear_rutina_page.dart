import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/auth_service.dart';

class CrearRutinaPage extends StatefulWidget {
  final Map<String, dynamic>? initialTemplate;
  const CrearRutinaPage({super.key, this.initialTemplate});

  @override
  State<CrearRutinaPage> createState() => _CrearRutinaPageState();
}

class _CrearRutinaPageState extends State<CrearRutinaPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color bgColor = Colors.black;
  final Color surfaceColor = const Color(0xFF0C1609);
  final Color cardColor = const Color(0xFF1A1A1A);
  final Color borderColor = const Color(0xFF2D2D2D);
  final Color onSurfaceVariant = const Color(0xFFBACCB0);
  final Color outlineVariant = const Color(0xFF3C4B35);

  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  String _selectedCategory = 'Fuerza';
  String selectedDifficulty = 'INTERMEDIO';
  bool _isLoading = false;
  
  // Estructura: List de Días, cada día tiene nombre, estado y lista de ejercicios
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
    if (widget.initialTemplate != null) {
      _nameController.text = widget.initialTemplate!['nombre'] ?? '';
      _selectedCategory = widget.initialTemplate!['categoria'] ?? 'Fuerza';
      selectedDifficulty = widget.initialTemplate!['dificultad'] ?? 'INTERMEDIO';
      if (widget.initialTemplate!['dias'] != null) {
        _trainingDays = List<Map<String, dynamic>>.from(
          widget.initialTemplate!['dias'].map((d) => {
            'nombre_dia': d['nombre_dia'],
            'habilitado': d['habilitado'] ?? true,
            'ejercicios': List<Map<String, dynamic>>.from(d['ejercicios'] ?? []),
          })
        );
      }
    }
  }

  void _addExerciseToDay(int dayIndex) {
    String name = '';
    String series = '';
    String reps = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Text('NUEVO EJERCICIO', 
          style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Nombre del ejercicio', 
                labelStyle: const TextStyle(color: Colors.white54),
                prefixIcon: Icon(Icons.fitness_center, color: neonGreen, size: 20),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (val) => name = val,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Series', 
                      labelStyle: TextStyle(color: Colors.white54),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => series = val,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Reps', 
                      labelStyle: TextStyle(color: Colors.white54),
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.text,
                    onChanged: (val) => reps = val,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: Text('CANCELAR', style: TextStyle(color: onSurfaceVariant))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: neonGreen, 
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              if (name.isNotEmpty) {
                setState(() {
                  _trainingDays[dayIndex]['ejercicios'].add({
                    'nombre': name, 
                    'series': series, 
                    'reps': reps,
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('AÑADIR', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.initialTemplate != null ? 'EDITAR PLANTILLA' : 'CREAR RUTINA',
                  style: GoogleFonts.montserrat(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: neonGreen,
                    letterSpacing: 2,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.copy_all, color: neonGreen),
                  onPressed: _showTemplatesDialog,
                  tooltip: 'Usar Plantilla',
                )
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Organiza tu entrenamiento por días y ejercicios.',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 40),
            _buildInputField('NOMBRE DE LA RUTINA', 'ej. ALPHA STRENGTH FASE 1', _nameController),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildDropdownField('CATEGORÍA', ['Fuerza', 'Cardio', 'Hipertrofia', 'Movilidad'], (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDifficultySelector(),
            const SizedBox(height: 40),
            
            // --- SECCIÓN DE DÍAS ---
            Text('ESTRUCTURA SEMANAL', style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            ..._trainingDays.asMap().entries.map((entry) => _buildDayCard(entry.key, entry.value)).toList(),

            const SizedBox(height: 40),
            _buildSaveButtons(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: surfaceColor,
      elevation: 0,
      automaticallyImplyLeading: true,
      iconTheme: IconThemeData(color: neonGreen),
      shape: Border(bottom: BorderSide(color: outlineVariant)),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: neonGreen, width: 1),
              image: const DecorationImage(
                image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuDNh1jOr_NSm6dM6lOZZLHr2Go6JUySnWo_u-LhIOv7uAp6jr_bvfFBeJTz2NqpGvjzeLdYYDv0PS1RDUdAkIjKxZ2L1lILwi9m7SoOpTedmpK5JJ7k1kdUCwWeTekTXzN8FDuR5lDF99ZRBaD6zJ9SfjBqKIOGQraHRSBC0-684IIoaKnebwZfG9D9WHFjCblM5r2Sx2O33Uc8cjs04HCj8ZM1InErpISoErAWa3eQyX8mr_Jd41GSJU-H990_dAeJFHe2HtFr-w'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'BODY XTREAM',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              letterSpacing: -1,
              color: neonGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(int dayIndex, Map<String, dynamic> dayData) {
    bool isEnabled = dayData['habilitado'] ?? true;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isEnabled ? neonGreen.withValues(alpha: 0.3) : borderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isEnabled ? Colors.white.withValues(alpha: 0.05) : Colors.black,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        dayData['nombre_dia'].toString().toUpperCase(),
                        style: GoogleFonts.montserrat(
                          color: isEnabled ? neonGreen : onSurfaceVariant, 
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (!isEnabled)
                        Text(
                          '(DESACTIVADO)',
                          style: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.5), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: isEnabled,
                    activeColor: neonGreen,
                    inactiveThumbColor: Colors.white24,
                    onChanged: (val) => setState(() => dayData['habilitado'] = val),
                  ),
                ),
              ],
            ),
          ),
          if (isEnabled) ...[
            ... (dayData['ejercicios'] as List).asMap().entries.map((exEntry) {
              final exercise = exEntry.value;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  dense: true,
                  leading: Icon(Icons.fitness_center, color: neonGreen, size: 18),
                  title: Text(exercise['nombre'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text('${exercise['series']} series x ${exercise['reps']} reps', style: TextStyle(color: onSurfaceVariant, fontSize: 11)),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white24, size: 16),
                    onPressed: () => setState(() => dayData['ejercicios'].removeAt(exEntry.key)),
                  ),
                ),
              );
            }).toList(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextButton.icon(
                onPressed: () => _addExerciseToDay(dayIndex),
                icon: Icon(Icons.add, color: neonGreen, size: 20),
                label: Text('AGREGAR EJERCICIO', style: GoogleFonts.spaceGrotesk(color: neonGreen, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showTemplatesDialog() {
    showDialog(
      context: context,
      builder: (context) => StreamBuilder<List<Map<String, dynamic>>>(
        stream: _authService.getRoutineTemplates(),
        builder: (context, snapshot) {
          return AlertDialog(
            backgroundColor: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Colors.white10),
            ),
            title: Text('PLANTILLAS DISPONIBLES', 
              style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
            content: SizedBox(
              width: double.maxFinite,
              child: snapshot.hasData && snapshot.data!.isNotEmpty
                  ? ListView.builder(
                      shrinkWrap: true,
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final template = snapshot.data![index];
                        return ListTile(
                          title: Text(template['nombre'], style: const TextStyle(color: Colors.white)),
                          subtitle: Text('${template['categoria']} - ${template['dificultad']}', style: TextStyle(color: onSurfaceVariant)),
                          onTap: () {
                            setState(() {
                              _nameController.text = template['nombre'];
                              _selectedCategory = template['categoria'];
                              selectedDifficulty = template['dificultad'];
                              if (template['dias'] != null) {
                                _trainingDays = List<Map<String, dynamic>>.from(template['dias'].map((d) => {
                                  'nombre_dia': d['nombre_dia'],
                                  'habilitado': d['habilitado'] ?? true,
                                  'ejercicios': List<Map<String, dynamic>>.from(d['ejercicios']),
                                }));
                              }
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    )
                  : const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No hay plantillas guardadas.', style: TextStyle(color: Colors.white70)),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputField(String label, String placeholder, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w700, color: onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.black, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(4)),
          child: TextField(
            controller: controller,
            style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
            decoration: InputDecoration(hintText: placeholder, hintStyle: TextStyle(color: borderColor), border: InputBorder.none),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, List<String> options, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w700, color: onSurfaceVariant)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: Colors.black, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(4)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              dropdownColor: surfaceColor,
              icon: Icon(Icons.keyboard_arrow_down, color: neonGreen),
              isExpanded: true,
              style: GoogleFonts.inter(fontSize: 18, color: Colors.white),
              items: options.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DIFICULTAD', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w700, color: onSurfaceVariant)),
        const SizedBox(height: 8),
        Row(
          children: ['PRINCIPIANTE', 'INTERMEDIO', 'EXPERTO'].map((label) => _buildDifficultyButton(label)).toList(),
        ),
      ],
    );
  }

  Widget _buildDifficultyButton(String label) {
    bool isSelected = selectedDifficulty == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedDifficulty = label),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2D3828) : Colors.black,
            border: Border.all(color: isSelected ? neonGreen : borderColor),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(child: Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? neonGreen : onSurfaceVariant))),
        ),
      ),
    );
  }

  Widget _buildSaveButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _saveAsTemplate,
            icon: _isLoading 
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save),
            label: Text(_isLoading ? 'PROCESANDO...' : (widget.initialTemplate != null ? 'ACTUALIZAR PLANTILLA' : 'GUARDAR COMO PLANTILLA')),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white10, 
              foregroundColor: Colors.white, 
              padding: const EdgeInsets.symmetric(vertical: 16),
              disabledBackgroundColor: Colors.white10.withOpacity(0.05)
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usa "Diseñar Plan" en el perfil del alumno para asignar.'))),
            icon: const Icon(Icons.assignment_ind),
            label: const Text('ASIGNAR A ATLETA'),
            style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 20)),
          ),
        ),
      ],
    );
  }

  void _saveAsTemplate() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa un nombre.')));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Text('¿GUARDAR PLANTILLA?', 
          style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        content: const Text('Esta rutina estará disponible para asignar a cualquier alumno más tarde.', 
          style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Cerrar confirm dialog
              setState(() => _isLoading = true);
              
              final template = {
                'nombre': _nameController.text,
                'categoria': _selectedCategory,
                'dificultad': selectedDifficulty,
                'dias': _trainingDays,
                'updatedAt': FieldValue.serverTimestamp(),
              };
              
              try {
                if (widget.initialTemplate != null) {
                  await FirebaseFirestore.instance
                      .collection('rutinas_templates')
                      .doc(widget.initialTemplate!['id'])
                      .update(template);
                } else {
                  template['createdAt'] = FieldValue.serverTimestamp();
                  await _authService.saveRoutineTemplate(template);
                }
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(widget.initialTemplate != null 
                        ? 'Plantilla actualizada correctamente' 
                        : 'Plantilla guardada correctamente'), 
                      backgroundColor: Colors.green
                    ),
                  );
                  Navigator.pop(context); // Vuelve a la lista de plantillas
                }
              } catch (e) {
                if (mounted) {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: neonGreen,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('CONFIRMAR', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
