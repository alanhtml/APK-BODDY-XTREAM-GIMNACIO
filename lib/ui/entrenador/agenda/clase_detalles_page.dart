import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/auth_service.dart';

class ClaseDetallesPage extends StatefulWidget {
  final Map<String, dynamic> clase;
  const ClaseDetallesPage({super.key, required this.clase});

  @override
  State<ClaseDetallesPage> createState() => _ClaseDetallesPageState();
}

class _ClaseDetallesPageState extends State<ClaseDetallesPage> {
  final AuthService _authService = AuthService();
  final Color neonGreen = const Color(0xFF39FF14);
  final Color cardColor = const Color(0xFF111111);

  @override
  Widget build(BuildContext context) {
    final String classId = widget.clase['id'];
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C1609),
        title: Text(widget.clase['nombre']?.toUpperCase() ?? 'DETALLES DE CLASE', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: neonGreen, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmCancelClass(context, classId),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('clases').doc(classId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final List inscritosIds = data['inscritos'] ?? [];
          final List asistentesIds = data['asistentes'] ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(data),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text('LISTA DE ASISTENCIA', 
                  style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ),
              Expanded(
                child: inscritosIds.isEmpty 
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: inscritosIds.length,
                      itemBuilder: (context, index) {
                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance.collection('usuarios').doc(inscritosIds[index]).get(),
                          builder: (context, userSnap) {
                            if (!userSnap.hasData) return const SizedBox(height: 70);
                            final userData = userSnap.data!.data() as Map<String, dynamic>?;
                            final bool isPresent = asistentesIds.contains(inscritosIds[index]);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isPresent ? neonGreen.withOpacity(0.3) : Colors.white10),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isPresent ? neonGreen : Colors.white10,
                                  child: Text(userData?['nombre']?[0] ?? '?', 
                                    style: TextStyle(color: isPresent ? Colors.black : Colors.white)),
                                ),
                                title: Text(userData?['nombre'] ?? 'Usuario Desconocido', 
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                subtitle: Text(userData?['usuario_app'] ?? 'Sin usuario', 
                                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
                                trailing: Switch(
                                  value: isPresent,
                                  activeColor: neonGreen,
                                  onChanged: (val) => _authService.toggleAttendance(classId, inscritosIds[index], val),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF0C1609),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data['tipo']?.toUpperCase() ?? 'GENERAL', 
                style: GoogleFonts.spaceGrotesk(color: neonGreen, fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 4),
              Text(data['hora'] ?? '--:--', 
                style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('INSCRITOS', style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontSize: 12)),
              Text('${(data['inscritos'] as List?)?.length ?? 0}', 
                style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 48, color: Colors.white10),
          const SizedBox(height: 16),
          Text('Aún no hay alumnos inscritos', style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }

  void _confirmCancelClass(BuildContext context, String classId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Text('¿CANCELAR CLASE?', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 18)),
        content: const Text(
          'Esta acción eliminará la clase de la agenda y notificará a los inscritos que ha sido cancelada.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('VOLVER', style: TextStyle(color: Colors.white54))
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Obtener inscritos para notificar (opcional pero recomendado)
                final snap = await FirebaseFirestore.instance.collection('clases').doc(classId).get();
                final List inscritos = snap.data()?['inscritos'] ?? [];
                
                await _authService.cancelClass(classId);
                
                // Notificar a cada alumno
                for (var uid in inscritos) {
                  await _authService.sendNotification(
                    toUserId: uid,
                    title: 'CLASE CANCELADA',
                    body: 'La clase de ${widget.clase['nombre']} ha sido cancelada por el instructor.',
                    type: 'cancelacion',
                  );
                }

                if (context.mounted) {
                  Navigator.pop(context); // Cerrar Dialog
                  Navigator.pop(context); // Volver a la Agenda
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Clase cancelada correctamente'), backgroundColor: Colors.redAccent),
                  );
                }
              } catch (e) {
                if (context.mounted) Navigator.pop(context);
                debugPrint("Error al cancelar clase: $e");
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: const Text('CANCELAR CLASE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
