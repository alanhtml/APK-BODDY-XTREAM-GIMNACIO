import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';

class HistorialEntrenamientosPage extends StatelessWidget {
  const HistorialEntrenamientosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final userId = auth.user?.uid ?? '';
    final Color neonGreen = const Color(0xFF39FF14);
    final Color bgColor = const Color(0xFF050505);
    final Color cardColor = const Color(0xFF111111);
    final Color borderColor = const Color(0xFF1E1E1E);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: Text('HISTORIAL DE SESIONES', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: neonGreen, fontSize: 16)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(userId)
            .collection('historial_entrenamientos')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 64, color: Colors.white10),
                  const SizedBox(height: 16),
                  Text('No hay sesiones registradas aún.', 
                    style: GoogleFonts.inter(color: Colors.white38)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final fecha = (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
              final duracion = data['duracion_minutos'] ?? 0;
              final nombre = data['nombre'] ?? 'Rutina';
              final ejercicios = data['ejercicios'] as List<dynamic>? ?? [];
              final completados = ejercicios.where((e) => e['completado'] == true).length;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}',
                          style: GoogleFonts.spaceGrotesk(color: neonGreen, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 14, color: Colors.white38),
                            const SizedBox(width: 4),
                            Text('$duracion min', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(nombre, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildBadge(Icons.fitness_center, '$completados ejercicios', Colors.blueAccent),
                        const SizedBox(width: 8),
                        if (duracion > 30)
                          _buildBadge(Icons.bolt, 'Intenso', Colors.orangeAccent),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
