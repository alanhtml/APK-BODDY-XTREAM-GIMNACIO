import 'package:bodyxtream/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bodyxtream/ui/entrenador/agenda/agenda_page.dart';
import 'package:bodyxtream/ui/entrenador/clientes/clientes_page.dart';
import 'package:bodyxtream/ui/entrenador/rutinas/rutinas_dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';

class EntrenadorDashboard extends StatefulWidget {
  const EntrenadorDashboard({super.key});

  @override
  State<EntrenadorDashboard> createState() => _EntrenadorDashboardState();
}

class _EntrenadorDashboardState extends State<EntrenadorDashboard> {
  int _selectedIndex = 0;
  final Color neonGreen = const Color(0xFF39FF14);
  final Color borderColor = const Color(0xFF2D2D2D);
  final Color onSurfaceVariant = const Color(0xFFBACCB0);

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _TrainerHomeView(onTabSelected: _onTabSelected),
      const ClientesPage(),
      const RutinasDashboardPage(),
      const AgendaPage(),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 85,
      decoration: BoxDecoration(
        color: const Color(0xFF0C1609),
        border: Border(top: BorderSide(color: const Color(0xFF3C4B35))),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home_outlined, Icons.home, 0, 'INICIO'),
            _navItem(Icons.groups_outlined, Icons.groups, 1, 'ALUMNOS'),
            _navItem(Icons.edit_note_outlined, Icons.edit_note, 2, 'RUTINAS'),
            _navItem(Icons.calendar_month_outlined, Icons.calendar_month, 3, 'AGENDA'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, IconData activeIcon, int index, String label) {
    bool isActive = _selectedIndex == index;
    return GestureDetector(
      key: Key('nav_item_$index'),
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isActive)
            Container(
              width: 24,
              height: 2,
              color: neonGreen,
              margin: const EdgeInsets.only(bottom: 8),
            ),
          Icon(
            isActive ? activeIcon : icon,
            color: isActive ? neonGreen : onSurfaceVariant,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: isActive ? neonGreen : onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainerHomeView extends StatelessWidget {
  final Function(int) onTabSelected;
  const _TrainerHomeView({required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    final Color neonGreen = const Color(0xFF39FF14);
    final Color surfaceColor = const Color(0xFF0C1609);
    final Color cardColor = const Color(0xFF1A1A1A);
    final Color borderColor = const Color(0xFF2D2D2D);
    final Color onSurfaceVariant = const Color(0xFFBACCB0);
    
    final authProvider = Provider.of<AuthProvider>(context);
    final trainerId = authProvider.user?.uid ?? '';
    final AuthService _authService = authProvider.authService;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(surfaceColor, neonGreen, onSurfaceVariant, context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CENTRO DE ENTRENADORES', style: GoogleFonts.montserrat(fontSize: 32, fontWeight: FontWeight.w900, color: neonGreen, height: 1.1, letterSpacing: -1)),
            const SizedBox(height: 8),
            Text('Bienvenido, Coach ${authProvider.userData?['nombre'] ?? ''}', style: GoogleFonts.inter(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 40),

            _buildSectionHeader('ESTADÍSTICAS EN VIVO', neonGreen),
            const SizedBox(height: 16),
            
            // Stats Dinámicas
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _authService.getTrainerStudents(trainerId),
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _buildStatCard('ALUMNOS ACTIVOS', count.toString(), neonGreen, onSurfaceVariant, cardColor, borderColor, showTrend: true);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _authService.getTrainerAgenda(trainerId),
                    builder: (context, snapshot) {
                      final agenda = snapshot.data ?? [];
                      final today = DateTime.now();
                      final count = agenda.where((c) {
                        final d = (c['fecha'] as Timestamp).toDate();
                        return d.year == today.year && d.month == today.month && d.day == today.day;
                      }).length;
                      return _buildStatCard('SESIONES HOY', count.toString(), Colors.white, onSurfaceVariant, cardColor, borderColor);
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            _buildSectionHeader('PRÓXIMAS CLASES', neonGreen),
            const SizedBox(height: 16),
            
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _authService.getTrainerAgenda(trainerId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final clases = snapshot.data!;
                if (clases.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
                    child: Center(child: Text('Sin clases programadas', style: TextStyle(color: onSurfaceVariant))),
                  );
                }

                // Filtrar solo las que no han pasado (hoy y futuro)
                final upcoming = clases.where((c) {
                  final d = (c['fecha'] as Timestamp).toDate();
                  return d.isAfter(DateTime.now().subtract(const Duration(hours: 2)));
                }).toList();
                
                upcoming.sort((a, b) => (a['fecha'] as Timestamp).compareTo(b['fecha'] as Timestamp));

                return Column(
                  children: upcoming.take(3).map((clase) {
                    final fecha = (clase['fecha'] as Timestamp).toDate();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildSessionCard(
                        clase['hora'] ?? '--:--',
                        fecha.day == DateTime.now().day ? 'HOY' : '${fecha.day}/${fecha.month}',
                        clase['nombre'] ?? 'Clase',
                        clase['tipo'] ?? 'General',
                        '${clase['cupos_disponibles']}/${clase['cupos_totales']} Cupos',
                        neonGreen, cardColor, borderColor, onSurfaceVariant
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 40),
            _buildSectionHeader('GESTIÓN RÁPIDA', neonGreen),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildQuickTool(context, 'Nuevo Alumno', Icons.person_add_alt_1, neonGreen, 1)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickTool(context, 'Asignar Rutina', Icons.assignment_ind, neonGreen, 1)),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickTool(context, 'Nueva Clase', Icons.add_alarm, neonGreen, 3)),
              ],
            ),
            
            const SizedBox(height: 40),
            // Panel de Performance Real
            FutureBuilder<Map<String, dynamic>>(
              future: Future.wait([
                _authService.getTrainerPerformanceStats(trainerId),
                _authService.getTrainerAttendanceTrend(trainerId),
              ]).then((results) => {
                'stats': results[0] as Map<String, double>,
                'trend': results[1] as List<Map<String, dynamic>>,
              }),
              builder: (context, snapshot) {
                final data = snapshot.data;
                final stats = data?['stats'] as Map<String, double>? ?? {'asistencia': 0.0, 'rutinas': 0.0};
                final trend = data?['trend'] as List<Map<String, dynamic>>? ?? [];
                final bool isLoading = snapshot.connectionState == ConnectionState.waiting;

                return _buildPerformanceHub(
                  neonGreen, 
                  cardColor, 
                  borderColor, 
                  onSurfaceVariant,
                  rutinasProgreso: stats['rutinas'] ?? 0.0,
                  asistenciaProgreso: stats['asistencia'] ?? 0.0,
                  trendData: trend,
                  isLoading: isLoading,
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Color surfaceColor, Color neonGreen, Color onSurfaceVariant, BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return AppBar(
      backgroundColor: surfaceColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      shape: const Border(bottom: BorderSide(color: Color(0xFF3C4B35))),
      title: Row(
        children: [
          Icon(Icons.bolt, color: neonGreen, size: 28),
          const SizedBox(width: 8),
          Text('BODY XTREAM', style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: -1.5, color: neonGreen)),
        ],
      ),
      actions: [
        GestureDetector(
          onTap: () => _showProfileMenu(context, auth),
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: neonGreen.withOpacity(0.5), width: 1),
            ),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF1A1A1A),
              child: Icon(Icons.person_outline, color: neonGreen, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  void _showProfileMenu(BuildContext context, AuthProvider auth) {
    const Color neonGreen = Color(0xFF39FF14);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0C1609),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 20),
          ListTile(
            leading: Icon(Icons.person_outline, color: neonGreen),
            title: const Text('Mi Perfil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              // Aquí podrías navegar a una página de perfil específica si la tienes
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: () async {
              await auth.logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color neonGreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
        Icon(Icons.arrow_forward_ios, color: neonGreen, size: 14),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color valueColor, Color onSurfaceVariant, Color cardColor, Color borderColor, {bool showTrend = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
        boxShadow: showTrend ? [BoxShadow(color: valueColor.withValues(alpha: 0.05), blurRadius: 10)] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w700, color: onSurfaceVariant, letterSpacing: 1)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(value, style: GoogleFonts.montserrat(fontSize: 32, fontWeight: FontWeight.w900, color: valueColor)),
              if (showTrend) ...[
                const SizedBox(width: 8),
                Icon(Icons.trending_up, color: valueColor, size: 20),
              ]
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(String time, String day, String name, String type, String info, Color neonGreen, Color cardColor, Color borderColor, Color onSurfaceVariant) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black,
              border: Border.all(color: neonGreen.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(time, style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w800, color: neonGreen)),
                Text(day, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(type, style: GoogleFonts.spaceGrotesk(fontSize: 11, color: neonGreen, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Icon(Icons.people_outline, size: 14, color: onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(info, style: GoogleFonts.inter(fontSize: 11, color: onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTool(BuildContext context, String label, IconData icon, Color neon, int index) {
    return InkWell(
      onTap: () => onTabSelected(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF182214),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: neon.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: neon, size: 24),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceHub(
    Color neonGreen, 
    Color cardColor, 
    Color borderColor, 
    Color onSurfaceVariant, {
    double rutinasProgreso = 0.0,
    double asistenciaProgreso = 0.0,
    List<Map<String, dynamic>> trendData = const [],
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [neonGreen.withValues(alpha: 0.05), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('RENDIMIENTO DEL LABORATORIO', style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              if (isLoading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 24),
          
          // Gráfico de Tendencia
          if (trendData.isNotEmpty) ...[
            Text('EVOLUCIÓN DE ASISTENCIA', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w700, color: onSurfaceVariant, letterSpacing: 1)),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          int index = value.toInt();
                          if (index >= 0 && index < trendData.length) {
                            return Text(trendData[index]['mes'], style: const TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.bold));
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: trendData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value['ratio'] * 100)).toList(),
                      isCurved: true,
                      color: neonGreen,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: neonGreen.withValues(alpha: 0.1)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          _buildProgressRow(
            'TASA DE ASISTENCIA ACTUAL', 
            asistenciaProgreso, 
            '${(asistenciaProgreso * 100).toInt()}%', 
            neonGreen, 
            onSurfaceVariant
          ),
          const SizedBox(height: 16),
          _buildProgressRow(
            'RUTINAS COMPLETADAS (ALUMNOS)',
            rutinasProgreso, 
            '${(rutinasProgreso * 100).toInt()}%', 
            neonGreen, 
            onSurfaceVariant
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(String label, double value, String percentage, Color neonGreen, Color onSurfaceVariant) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w700, color: onSurfaceVariant)),
            Text(percentage, style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, color: neonGreen)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: const Color(0xFF3C4B35),
            color: neonGreen,
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
