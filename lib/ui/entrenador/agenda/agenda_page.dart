import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import 'nueva_clase_page.dart';
import 'clase_detalles_page.dart';

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  DateTime _selectedDate = DateTime.now();
  final Color neonGreen = const Color(0xFF39FF14);

  // Formateador manual robusto
  String _formatFullDate(DateTime date) {
    final dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    final meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    return "${dias[date.weekday - 1]}, ${date.day} de ${meses[date.month - 1]} de ${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final trainerId = authProvider.user?.uid ?? '';
    final authService = authProvider.authService;
    final Color onSurfaceVariant = const Color(0xFFBACCB0);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('MI AGENDA', style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: neonGreen, fontStyle: FontStyle.italic, letterSpacing: -1)),
        backgroundColor: const Color(0xFF0C1609),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month, color: neonGreen),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.dark().copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: neonGreen,
                        onPrimary: Colors.black,
                        surface: const Color(0xFF1A1A1A),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) setState(() => _selectedDate = picked);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_agenda',
        backgroundColor: neonGreen,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NuevaClasePage()),
          );
        },
        icon: const Icon(Icons.add, color: Colors.black),
        label: Text('NUEVA CLASE', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.black)),
      ),
      body: Column(
        children: [
          // Selector de Fecha Visual
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF0C1609),
              border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white38, size: 16),
                  onPressed: () => setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1))),
                ),
                Column(
                  children: [
                    Text(
                      _formatFullDate(_selectedDate).split(',')[0].toUpperCase(),
                      style: GoogleFonts.spaceGrotesk(color: neonGreen, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatFullDate(_selectedDate).split(',')[1].trim(),
                      style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
                  onPressed: () => setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1))),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: authService.getClasesByDate(_selectedDate), // Usamos el filtro por fecha
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14)));
                }
                
                final clases = snapshot.data ?? [];
                
                if (clases.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_available, size: 64, color: Colors.white.withOpacity(0.05)),
                        const SizedBox(height: 16),
                        Text('Sin clases para este día', style: GoogleFonts.inter(color: Colors.white24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }

                // Ordenar por hora
                clases.sort((a, b) => (a['hora'] ?? '').compareTo(b['hora'] ?? ''));

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: clases.length,
                  itemBuilder: (context, index) => _buildEnhancedClassCard(clases[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedClassCard(Map<String, dynamic> clase) {
    final int inscritos = (clase['inscritos'] as List?)?.length ?? 0;
    final int cupos = clase['cupos_totales'] ?? 15;
    final double pct = inscritos / cupos;
    final Color onSurfaceVariant = const Color(0xFFBACCB0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => ClaseDetallesPage(clase: clase))
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: neonGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.timer_outlined, color: neonGreen, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(clase['nombre']?.toUpperCase() ?? 'CLASE', 
                            style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 16)),
                          Text(clase['tipo'] ?? 'General', 
                            style: GoogleFonts.inter(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(clase['hora'] ?? '--:--', 
                          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, color: neonGreen, fontSize: 20)),
                        Text('HORARIO', style: GoogleFonts.spaceGrotesk(color: Colors.white24, fontSize: 8, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              // Barra de progreso de cupos
              Container(
                height: 4,
                width: double.infinity,
                color: Colors.white.withOpacity(0.05),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: pct > 1 ? 1 : pct,
                  child: Container(color: pct >= 1 ? Colors.redAccent : neonGreen),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.people_alt_outlined, size: 14, color: onSurfaceVariant),
                        const SizedBox(width: 6),
                        Text('$inscritos Alumnos inscritos', 
                          style: GoogleFonts.inter(color: onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$inscritos / $cupos',
                        style: GoogleFonts.spaceGrotesk(color: pct >= 1 ? Colors.redAccent : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
