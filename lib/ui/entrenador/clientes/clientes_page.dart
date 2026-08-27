import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import './alumno_detalles_page.dart';

class ClientesPage extends StatefulWidget {
  const ClientesPage({super.key});

  @override
  State<ClientesPage> createState() => _ClientesPageState();
}

class _ClientesPageState extends State<ClientesPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color bgColor = Colors.black;
  final Color surfaceColor = const Color(0xFF0C1609);
  final Color cardColor = const Color(0xFF1A1A1A);
  final Color borderColor = const Color(0xFF2D2D2D);
  final Color onSurfaceVariant = const Color(0xFFBACCB0);

  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final trainerUid = authProvider.user?.uid ?? '';
    final authService = authProvider.authService;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_clientes',
        backgroundColor: neonGreen,
        child: const Icon(Icons.person_add_alt_1, color: Colors.black),
        onPressed: () => _showAddStudentBottomSheet(context, trainerUid, authService),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: _buildSearchHeader(),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: authService.getTrainerStudents(trainerUid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14)));
                }
                
                final students = snapshot.data ?? [];
                final filteredStudents = students.where((s) => 
                  s['nombre'].toString().toLowerCase().contains(_searchQuery.toLowerCase())
                ).toList();

                if (filteredStudents.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: filteredStudents.length,
                  itemBuilder: (context, index) => _buildStudentCard(filteredStudents[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MIS ALUMNOS', style: GoogleFonts.montserrat(fontSize: 28, fontWeight: FontWeight.w900, color: neonGreen, fontStyle: FontStyle.italic)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: cardColor, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(4)),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              icon: Icon(Icons.search, color: neonGreen),
              hintText: 'Buscar entre mis alumnos...',
              hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.5)),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: neonGreen.withValues(alpha: 0.1),
                child: Text(student['nombre']?[0] ?? '?', style: TextStyle(color: neonGreen, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student['nombre'] ?? 'Sin Nombre', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(student['objetivo'] ?? 'Sin objetivo definido', style: GoogleFonts.inter(fontSize: 12, color: onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: neonGreen),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniInfo('PESO', '${student['peso'] ?? '--'} kg'),
              _buildMiniInfo('ALTURA', '${student['altura'] ?? '--'} cm'),
              _buildMiniInfo('TIPO', student['tipo_cuerpo']?.split(' ')[0] ?? '--'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showStudentDetails(student),
              style: OutlinedButton.styleFrom(side: BorderSide(color: neonGreen), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
              child: Text('VER PERFIL Y RUTINAS', style: GoogleFonts.spaceGrotesk(color: neonGreen, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMiniInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10, color: onSurfaceVariant, letterSpacing: 1)),
        Text(value, style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }

  void _showAddStudentBottomSheet(BuildContext context, String trainerId, AuthService authService) async {
    final allStudents = await authService.getAllClientes();
    
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AGREGAR ALUMNO', 
                  style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 8),
                Text('Selecciona un atleta inscrito para asignarlo a tu lista.', 
                  style: TextStyle(color: onSurfaceVariant.withOpacity(0.7))),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView.builder(
                    itemCount: allStudents.length,
                    itemBuilder: (context, index) {
                      final student = allStudents[index];
                      bool isAlreadyMine = student['entrenador_id'] == trainerId;
                      
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Text(student['nombre']?[0] ?? '')),
                        title: Text(student['nombre'] ?? 'Sin nombre', style: const TextStyle(color: Colors.white)),
                        subtitle: Text(student['usuario_app'] ?? student['email'] ?? '', style: TextStyle(color: onSurfaceVariant)),
                        trailing: isAlreadyMine 
                          ? OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.redAccent),
                                foregroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onPressed: () async {
                                try {
                                  await authService.unassignStudent(student['id']);
                                  setModalState(() {
                                    student['entrenador_id'] = '';
                                  });
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${student['nombre']} removido de tu lista'),
                                        backgroundColor: Colors.redAccent,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  debugPrint("Error al desasignar: $e");
                                }
                              },
                              child: const Text('QUITAR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            )
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: neonGreen, 
                                foregroundColor: Colors.black,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onPressed: () async {
                                try {
                                  await authService.assignStudentToTrainer(student['id'], trainerId);
                                  setModalState(() {
                                    student['entrenador_id'] = trainerId;
                                  });
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${student['nombre']} agregado correctamente'),
                                        backgroundColor: neonGreen,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Error de permisos: Actualiza las reglas en Firebase'),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text('AGREGAR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showStudentDetails(Map<String, dynamic> student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AlumnoDetallesPage(student: student),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
          children: [
            TextSpan(text: '$label: ', style: TextStyle(color: neonGreen, fontWeight: FontWeight.bold, fontSize: 11)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.groups_outlined, size: 80, color: borderColor),
          const SizedBox(height: 16),
          Text('No tienes alumnos asignados', style: GoogleFonts.montserrat(color: onSurfaceVariant, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Usa el botón + para agregar uno', style: TextStyle(color: onSurfaceVariant)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: surfaceColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text('BODY XTREAM', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic, color: neonGreen)),
      actions: [
        IconButton(
          key: const Key('logout_button'),
          icon: Icon(Icons.logout, color: neonGreen), 
          onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout()
        ),
      ],
    );
  }
}
