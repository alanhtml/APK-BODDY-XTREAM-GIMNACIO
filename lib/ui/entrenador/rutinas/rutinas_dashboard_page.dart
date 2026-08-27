import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import 'crear_rutina_page.dart';

class RutinasDashboardPage extends StatefulWidget {
  const RutinasDashboardPage({super.key});

  @override
  State<RutinasDashboardPage> createState() => _RutinasDashboardPageState();
}

class _RutinasDashboardPageState extends State<RutinasDashboardPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color cardColor = const Color(0xFF111111);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthProvider>(context).authService;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C1609),
        title: Text('MIS PLANTILLAS', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: neonGreen, fontStyle: FontStyle.italic)),
        actions: [
          IconButton(
            icon: Icon(Icons.add_box, color: neonGreen),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrearRutinaPage())),
          )
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: authService.getRoutineTemplates(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final templates = snapshot.data ?? [];
          if (templates.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.copy_all, size: 64, color: Colors.white10),
                  const SizedBox(height: 16),
                  const Text('No has creado plantillas predeterminadas', style: TextStyle(color: Colors.white38)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CrearRutinaPage())),
                    style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
                    child: const Text('CREAR MI PRIMERA PLANTILLA'),
                  )
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final t = templates[index];
              final days = (t['dias'] as List?)?.length ?? 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: neonGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.fitness_center, color: neonGreen),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t['nombre']?.toUpperCase() ?? 'PLANTILLA', 
                            style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text('${t['categoria']} • $days días', 
                            style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_note, color: neonGreen, size: 24),
                      onPressed: () => Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (_) => CrearRutinaPage(initialTemplate: t))
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                      onPressed: () => _confirmDeleteTemplate(t['id'], authService),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDeleteTemplate(String id, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('¿ELIMINAR PLANTILLA?', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () async {
              await authService.db.collection('rutinas_templates').doc(id).delete();
              if (mounted) Navigator.pop(context);
            }, 
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    );
  }
}
