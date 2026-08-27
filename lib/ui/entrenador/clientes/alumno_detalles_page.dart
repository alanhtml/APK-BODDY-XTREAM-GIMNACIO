import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/auth_service.dart';
import '../rutinas/disenar_rutina_page.dart';

class AlumnoDetallesPage extends StatefulWidget {
  final Map<String, dynamic> student;
  const AlumnoDetallesPage({super.key, required this.student});

  @override
  State<AlumnoDetallesPage> createState() => _AlumnoDetallesPageState();
}

class _AlumnoDetallesPageState extends State<AlumnoDetallesPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color bgColor = Colors.black;
  final Color cardColor = const Color(0xFF1A1A1A);
  final Color borderColor = const Color(0xFF2D2D2D);
  final Color onSurfaceVariant = const Color(0xFFBACCB0);
  final Color accentOrange = const Color(0xFFFF5722);

  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final studentId = widget.student['id'];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.student['nombre']?.toUpperCase() ?? 'DETALLES', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: neonGreen)),
        iconTheme: IconThemeData(color: neonGreen),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('RUTINAS ASIGNADAS', 
                  style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DisenarRutinaPage(initialStudent: widget.student)),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('NUEVA'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: neonGreen,
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _authService.getStudentRoutines(studentId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final routines = snapshot.data ?? [];
                if (routines.isEmpty) {
                  return _buildEmptyRoutines();
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: routines.length,
                  itemBuilder: (context, index) => _buildRoutineCard(routines[index]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: neonGreen.withValues(alpha: 0.1),
                child: Text(widget.student['nombre']?[0] ?? '?', 
                  style: TextStyle(color: neonGreen, fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.student['nombre'] ?? 'Sin Nombre', 
                      style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(widget.student['email'] ?? widget.student['usuario_app'] ?? '', 
                      style: TextStyle(color: onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 32, color: Colors.white10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric('PESO', '${widget.student['peso'] ?? '--'} kg'),
              _buildMetric('ALTURA', '${widget.student['altura'] ?? '--'} cm'),
              _buildMetric('GRASA', '${widget.student['grasa_actual'] ?? '--'} %'),
            ],
          ),
          const SizedBox(height: 24),
          _buildMetricsUpdateButton(),
          const SizedBox(height: 16),
          _buildInfoRow('OBJETIVO', widget.student['objetivo'] ?? 'No definido'),
          _buildInfoRow('LESIONES', widget.student['lesiones'] ?? 'Ninguna'),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10, color: onSurfaceVariant)),
        Text(value, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: TextStyle(color: neonGreen, fontWeight: FontWeight.bold, fontSize: 12)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white70, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildRoutineCard(Map<String, dynamic> routine) {
    final days = routine['dias'] as List<dynamic>? ?? [];
    final legacyExercises = routine['ejercicios'] as List<dynamic>? ?? [];
    final bool isActive = routine['activa'] == true;
    
    int totalExercises = 0;
    if (days.isNotEmpty) {
      for (var day in days) {
        totalExercises += (day['ejercicios'] as List? ?? []).length;
      }
    } else {
      totalExercises = legacyExercises.length;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: isActive ? neonGreen : borderColor, width: isActive ? 2 : 1),
        borderRadius: BorderRadius.circular(8),
        boxShadow: isActive ? [BoxShadow(color: neonGreen.withOpacity(0.1), blurRadius: 10)] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(routine['nombre'] ?? 'Rutina', 
                      style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    if (isActive) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: neonGreen, borderRadius: BorderRadius.circular(4)),
                        child: const Text('ACTIVA', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
              ),
              Switch(
                value: isActive,
                activeColor: neonGreen,
                onChanged: (val) async {
                  try {
                    await _authService.toggleRoutineStatus(routine['id'], widget.student['id'], val);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(val ? 'Rutina Activada' : 'Rutina Desactivada'),
                          backgroundColor: val ? neonGreen : Colors.redAccent,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  } catch (e) {
                    debugPrint("Error al cambiar estado: $e");
                  }
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white54),
                color: cardColor,
                onSelected: (val) {
                  if (val == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DisenarRutinaPage(
                          initialStudent: widget.student,
                          initialRoutine: routine,
                        ),
                      ),
                    );
                  } else if (val == 'delete') {
                    _confirmDelete(routine['id']);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Editar', style: TextStyle(color: Colors.white))),
                  const PopupMenuItem(value: 'delete', child: Text('Eliminar', style: TextStyle(color: Colors.redAccent))),
                ],
              ),
            ],
          ),
          Text(routine['objetivo'] ?? '', style: TextStyle(color: accentOrange, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_view_week, color: onSurfaceVariant, size: 14),
              const SizedBox(width: 4),
              Text(days.isNotEmpty ? '${days.length} Días' : 'Plan Simple', style: const TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(width: 16),
              Icon(Icons.fitness_center, color: onSurfaceVariant, size: 14),
              const SizedBox(width: 4),
              Text('$totalExercises Ejercicios', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          if (days.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: days.map((d) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: neonGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(d['nombre_dia'] ?? '', style: TextStyle(color: neonGreen, fontSize: 9, fontWeight: FontWeight.bold)),
              )).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyRoutines() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, style: BorderStyle.none),
      ),
      child: Column(
        children: [
          const Icon(Icons.fitness_center, size: 48, color: Colors.white10),
          const SizedBox(height: 16),
          const Text('No tiene rutinas asignadas', style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  void _confirmDelete(String routineId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Text('¿ELIMINAR RUTINA?', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 18)),
        content: const Text('Esta acción no se puede deshacer.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _authService.deleteRoutine(widget.student['id'], routineId);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rutina eliminada correctamente'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al eliminar: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: const Text('ELIMINAR', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsUpdateButton() {
    final lastUpdate = widget.student['last_metrics_update'] as Timestamp?;
    bool canUpdate = true;
    String message = 'ACTUALIZAR MÉTRICAS FÍSICAS';
    
    if (lastUpdate != null) {
      final lastDate = lastUpdate.toDate();
      final nextAllowedDate = DateTime(lastDate.year, lastDate.month + 1, lastDate.day);
      if (DateTime.now().isBefore(nextAllowedDate)) {
        canUpdate = false;
        final diff = nextAllowedDate.difference(DateTime.now());
        message = 'PRÓXIMA EVALUACIÓN EN ${diff.inDays} DÍAS';
      }
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: canUpdate ? () => _showUpdateMetricsDialog() : null,
        icon: Icon(canUpdate ? Icons.add_chart : Icons.lock_clock, size: 18),
        label: Text(message, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: canUpdate ? Colors.white10 : Colors.transparent,
          foregroundColor: canUpdate ? neonGreen : onSurfaceVariant.withOpacity(0.5),
          side: BorderSide(color: canUpdate ? neonGreen.withOpacity(0.3) : borderColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  void _showUpdateMetricsDialog() {
    final pesoController = TextEditingController(text: widget.student['peso']?.toString() ?? '');
    final grasaController = TextEditingController(text: widget.student['grasa_actual']?.toString() ?? '');
    final musculoController = TextEditingController(text: widget.student['musculo_actual']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.white10)),
        title: Text('EVALUACIÓN MENSUAL', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildMetricField('Peso (kg)', pesoController),
            const SizedBox(height: 12),
            _buildMetricField('% Grasa', grasaController),
            const SizedBox(height: 12),
            _buildMetricField('% Músculo', musculoController),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('CANCELAR', style: TextStyle(color: onSurfaceVariant))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
            onPressed: () async {
              try {
                await _authService.updateBodyMetrics(
                  uid: widget.student['id'],
                  peso: double.parse(pesoController.text),
                  grasa: double.parse(grasaController.text),
                  musculo: double.parse(musculoController.text),
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Métricas actualizadas correctamente')));
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('GUARDAR EVALUACIÓN', style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildMetricField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: neonGreen)),
      ),
    );
  }
}
