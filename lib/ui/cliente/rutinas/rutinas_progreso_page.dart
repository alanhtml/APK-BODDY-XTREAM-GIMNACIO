import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import './ejecucion_rutina_page.dart';
import './historial_entrenamientos_page.dart';
import '../progreso/registro_metrica_dialog.dart';

class RutinasProgresoPage extends StatefulWidget {
  final int initialTab;
  const RutinasProgresoPage({super.key, this.initialTab = 0});

  @override
  State<RutinasProgresoPage> createState() => _RutinasProgresoPageState();
}

class _RutinasProgresoPageState extends State<RutinasProgresoPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Color neonGreen = const Color(0xFF39FF14);
  final Color accentOrange = const Color(0xFFFF5722);
  final Color bgColor = const Color(0xFF050505);
  final Color cardColor = const Color(0xFF111111);
  final Color borderColor = const Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  String _getDayName(int weekday) {
    const days = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return days[weekday - 1];
  }

  String _getShortDayName(int weekday) {
    const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return days[weekday - 1];
  }

  DateTime _getStartOfWeek() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSegmentedControl(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWorkoutsView(),
                _buildProgressView(),
              ],
            ),
          ),
          _buildBottomTip(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: bgColor,
      elevation: 0,
      title: Text('MI ENTRENO', style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: neonGreen, fontSize: 20)),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_none, color: Colors.white), onPressed: () {}),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(color: neonGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: neonGreen)),
        dividerColor: Colors.transparent,
        labelColor: neonGreen,
        unselectedLabelColor: Colors.white38,
        labelStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold),
        tabs: const [
          Tab(text: 'RUTINAS'),
          Tab(text: 'PROGRESO'),
        ],
      ),
    );
  }

  Widget _buildWorkoutsView() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final now = DateTime.now();
    final todayName = _getDayName(now.weekday);

    return StreamBuilder<QuerySnapshot>(
      stream: authProvider.authService.db
          .collection('rutinas')
          .where('alumno_id', isEqualTo: user?.uid)
          .snapshots(),
      builder: (context, routineSnapshot) {
        if (routineSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final routines = routineSnapshot.data?.docs ?? [];
        if (routines.isEmpty) return _buildEmptyState();

        final routineDoc = routines.first;
        final routineData = routineDoc.data() as Map<String, dynamic>;
        routineData['id'] = routineDoc.id;

        return StreamBuilder<QuerySnapshot>(
          stream: authProvider.authService.db
              .collection('usuarios')
              .doc(user?.uid)
              .collection('entrenamientos_realizados')
              .where('fecha', isGreaterThanOrEqualTo: _getStartOfWeek())
              .snapshots(),
          builder: (context, sessionSnapshot) {
            final sessions = sessionSnapshot.data?.docs ?? [];
            final completedDays = sessions.map((s) {
              final date = (s['fecha'] as Timestamp).toDate();
              return date.weekday;
            }).toSet();

            bool isTodayDone = completedDays.contains(now.weekday);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildWeeklyProgressHeader(routineData, completedDays),
                  const SizedBox(height: 24),
                  _buildTodayRoutineCard(routineData, todayName, isTodayDone),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildWeeklyProgressHeader(Map<String, dynamic> routine, Set<int> completedDays) {
    final now = DateTime.now();
    final todayWeekday = now.weekday;
    final dias = routine['dias'] as List<dynamic>? ?? [];
    
    int trainingDaysCount = dias.where((d) => d['habilitado'] == true).length;
    int completedCount = completedDays.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progreso Semanal', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistorialEntrenamientosPage())),
                    child: Row(
                      children: [
                        Text('Ver historial de sesiones', style: TextStyle(color: neonGreen, fontSize: 10, fontWeight: FontWeight.bold)),
                        Icon(Icons.chevron_right, color: neonGreen, size: 14),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.withValues(alpha: 0.3))),
                child: Row(
                  children: [
                    Icon(Icons.check_box, color: neonGreen, size: 14),
                    const SizedBox(width: 6),
                    Text('$completedCount de $trainingDaysCount completadas', style: TextStyle(color: neonGreen, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              int weekday = index + 1;
              bool isToday = weekday == todayWeekday;
              bool isCompleted = completedDays.contains(weekday);
              
              final dayName = _getDayName(weekday);
              final dayInfo = dias.firstWhere((d) => d['nombre_dia'] == dayName, orElse: () => null);
              bool isTrainingDay = dayInfo?['habilitado'] ?? false;

              return _buildDayCircle(_getShortDayName(weekday), isCompleted, isToday, isTrainingDay);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCircle(String day, bool completed, bool isToday, bool isTrainingDay) {
    return Column(
      children: [
        Text(day, style: TextStyle(color: isToday ? Colors.white : Colors.white24, fontSize: 10)),
        const SizedBox(height: 10),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: isToday ? accentOrange.withValues(alpha: 0.1) : (completed ? Colors.green.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05)),
            border: Border.all(color: isToday ? accentOrange : (completed ? Colors.green.withValues(alpha: 0.4) : (isTrainingDay ? Colors.white10 : borderColor))),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: isToday 
              ? Icon(Icons.local_fire_department, color: accentOrange, size: 22)
              : (completed ? Icon(Icons.check_box, color: neonGreen, size: 18) : Icon(Icons.panorama_fish_eye, color: Colors.white24, size: 18)),
          ),
        ),
      ],
    );
  }

  Widget _buildTodayRoutineCard(Map<String, dynamic> routine, String todayName, bool isCompleted) {
    final dias = routine['dias'] as List<dynamic>? ?? [];
    final todayWorkout = dias.firstWhere(
      (d) => d['nombre_dia'] == todayName, 
      orElse: () => null
    );

    if (todayWorkout == null || todayWorkout['habilitado'] == false) {
      return _buildRestDayCard();
    }

    final exercises = todayWorkout['ejercicios'] as List<dynamic>? ?? [];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.fitness_center, color: accentOrange, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(routine['nombre'] ?? 'Rutina de hoy', 
                      style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1)),
                    Text(routine['objetivo'] ?? 'Entrenamiento', 
                      style: TextStyle(color: accentOrange, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildTag(Icons.speed, routine['dificultad'] ?? 'INTERMEDIO', accentOrange),
              const SizedBox(width: 8),
              _buildTag(Icons.timer, '60 min', Colors.white38),
              const Spacer(),
              ElevatedButton(
                onPressed: isCompleted ? null : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EjecucionRutinaPage(
                        routineData: routine,
                        dayData: todayWorkout,
                        routineId: routine['id'],
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCompleted ? Colors.green.withValues(alpha: 0.2) : accentOrange,
                  foregroundColor: isCompleted ? Colors.green : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: Colors.green.withValues(alpha: 0.1),
                ),
                child: Text(isCompleted ? 'COMPLETADO' : 'INICIAR', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text('EJERCICIOS', style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white30, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          ...exercises.map((ex) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              children: [
                Icon(Icons.fiber_manual_record, size: 8, color: accentOrange),
                const SizedBox(width: 12),
                Text(
                  '${ex['nombre']} ', 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)
                ),
                Text(
                  '${ex['series']}×${ex['reps']}', 
                  style: const TextStyle(color: Colors.white54, fontSize: 15)
                ),
              ],
            ),
          )).toList(),
          const SizedBox(height: 24),
          if (routine['notas'] != null && routine['notas'].toString().isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03), 
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05))
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: accentOrange, size: 18),
                  const SizedBox(width: 12),
                  Expanded(child: Text(routine['notas'], style: const TextStyle(color: Colors.white54, fontSize: 12))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRestDayCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.hotel, color: Colors.white10, size: 64),
          const SizedBox(height: 20),
          Text('¡DÍA DE DESCANSO!', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Tu cuerpo necesita recuperarse para rendir al máximo mañana.', style: TextStyle(color: Colors.white38, fontSize: 13), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildTag(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildProgressView() {
    final auth = Provider.of<AuthProvider>(context);
    final userData = auth.userData;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mi Progreso', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('Visualiza tu evolución física y récords.', 
                    style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
              // Botón eliminado: El alumno no registra sus propias métricas físicas
            ],
          ),
          const SizedBox(height: 24),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _buildMetricCard('Peso Actual', (userData?['peso_actual'] ?? 0).toString(), 'kg', '', Colors.blueAccent, Icons.balance),
              _buildMetricCard('Masa Muscular', (userData?['musculo_actual'] ?? 0).toString(), '%', '', Colors.greenAccent, Icons.fitness_center),
              _buildMetricCard('Grasa Corporal', (userData?['grasa_actual'] ?? 0).toString(), '%', '', Colors.orangeAccent, Icons.local_fire_department),
              _buildMetricCard('Racha Actual', (userData?['racha'] ?? 0).toString(), 'Días', '', Colors.redAccent, Icons.timeline),
            ],
          ),

          const SizedBox(height: 24),
          _buildConsistencyCard(),
          const SizedBox(height: 16),
          _buildVolumeChartCard(),
          const SizedBox(height: 16),
          _buildRecordsCard(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildVolumeChartCard() {
    final auth = Provider.of<AuthProvider>(context);
    final userId = auth.user?.uid ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: neonGreen, size: 18),
              const SizedBox(width: 8),
              Text('Volumen de Carga (kg)', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const Text('Suma de (peso x repeticiones) por sesión', style: TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: auth.authService.getTrainingVolumeData(userId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final dataList = snapshot.data!;
                if (dataList.isEmpty) {
                  return const Center(child: Text('Completa entrenamientos para ver tu volumen', style: TextStyle(color: Colors.white24, fontSize: 12)));
                }

                return BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: dataList.map((e) => e['volumen'] as double).reduce((a, b) => a > b ? a : b) * 1.2,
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
                            if (index >= 0 && index < dataList.length) {
                              final timestamp = dataList[index]['fecha'] as Timestamp?;
                              if (timestamp == null) return const Text('');
                              final date = timestamp.toDate();
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text('${date.day}/${date.month}', style: const TextStyle(color: Colors.white24, fontSize: 9)),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: dataList.asMap().entries.map((entry) {
                      return BarChartGroupData(
                        x: entry.key,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value['volumen'],
                            color: neonGreen,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: entry.value['volumen'] * 1.2,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, String unit, String trend, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4)),
                child: Text(trend, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white38, fontSize: 11)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(width: 4),
                  Text(unit, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConsistencyCard() {
    final auth = Provider.of<AuthProvider>(context);
    final userId = auth.user?.uid ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, color: accentOrange, size: 18),
              const SizedBox(width: 8),
              Text('Evolución de Peso', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const Text('Tu peso en los últimos registros', style: TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: StreamBuilder<QuerySnapshot>(
              stream: auth.authService.getPhysicalProgress(userId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final docs = snapshot.data!.docs.reversed.toList();
                if (docs.isEmpty) {
                  return const Center(child: Text('Sin datos suficientes', style: TextStyle(color: Colors.white24)));
                }

                List<FlSpot> spots = [];
                for (int i = 0; i < docs.length; i++) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  final peso = (data['peso'] ?? 0).toDouble();
                  spots.add(FlSpot(i.toDouble(), peso));
                }

                return LineChart(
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
                            if (value.toInt() >= 0 && value.toInt() < docs.length) {
                              final timestamp = docs[value.toInt()]['fecha'] as Timestamp?;
                              if (timestamp == null) return const Text('');
                              final date = timestamp.toDate();
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text('${date.day}/${date.month}', style: const TextStyle(color: Colors.white24, fontSize: 9)),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: accentOrange,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: accentOrange.withValues(alpha: 0.1),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsCard() {
    final auth = Provider.of<AuthProvider>(context);
    final userId = auth.user?.uid ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 18),
                  const SizedBox(width: 8),
                  Text('Récords Personales', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              InkWell(
                onTap: () => _showAddRecordDialog(context, auth),
                child: Text('+ Añadir', style: TextStyle(color: accentOrange, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          StreamBuilder<QuerySnapshot>(
            stream: auth.authService.getPersonalRecords(userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
              
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) return const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('No hay récords registrados', style: TextStyle(color: Colors.white24, fontSize: 12))));

              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final timestamp = data['fecha'] as Timestamp?;
                  final dateStr = timestamp != null ? _formatDate(timestamp.toDate()) : 'Reciente';
                  
                  return _buildRecordRow(
                    data['ejercicio'] ?? 'Ejercicio', 
                    '${data['valor']} kg', 
                    dateStr, 
                    1.0, 
                    false
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Hoy';
    if (diff.inDays == 1) return 'Ayer';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddRecordDialog(BuildContext context, AuthProvider auth) {
    final nameController = TextEditingController();
    final weightController = TextEditingController();
    final userId = auth.user?.uid ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Text('NUEVO RÉCORD PERSONAL', 
          style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Ejercicio (ej: Press de Banca)',
                labelStyle: const TextStyle(color: Colors.white38),
                prefixIcon: Icon(Icons.fitness_center, color: neonGreen, size: 20),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Peso Máximo (kg)',
                labelStyle: const TextStyle(color: Colors.white38),
                prefixIcon: Icon(Icons.fitness_center, color: neonGreen, size: 20),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white38))
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && weightController.text.isNotEmpty) {
                await auth.authService.updatePersonalRecord(
                  userId, 
                  nameController.text, 
                  double.parse(weightController.text)
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: neonGreen,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('GUARDAR', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordRow(String name, String weight, String date, double progress, bool isTop) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(date, style: const TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ),
              Text(weight, style: GoogleFonts.montserrat(color: accentOrange, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(value: progress, backgroundColor: Colors.white.withValues(alpha: 0.05), color: accentOrange.withValues(alpha: 0.6), minHeight: 4),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomTip() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(color: const Color(0xFF141008), border: Border(top: BorderSide(color: accentOrange.withValues(alpha: 0.2)))),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: accentOrange, size: 20),
          const SizedBox(width: 12),
          const Text('Consejo del día', style: TextStyle(color: Color(0xFFE28B5C), fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Column(
        children: [
          const Icon(Icons.fitness_center, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          const Text('Tu entrenador aún no ha asignado rutinas.', style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}
