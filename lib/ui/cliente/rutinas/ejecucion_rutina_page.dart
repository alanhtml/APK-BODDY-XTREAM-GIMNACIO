import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';

class EjecucionRutinaPage extends StatefulWidget {
  final Map<String, dynamic> routineData;
  final Map<String, dynamic> dayData;
  final String routineId;

  const EjecucionRutinaPage({
    super.key,
    required this.routineData,
    required this.dayData,
    required this.routineId,
  });

  @override
  State<EjecucionRutinaPage> createState() => _EjecucionRutinaPageState();
}

class _EjecucionRutinaPageState extends State<EjecucionRutinaPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color accentOrange = const Color(0xFFFF5722);
  final Color bgColor = const Color(0xFF050505);
  final Color cardColor = const Color(0xFF111111);
  
  late Stopwatch _totalStopwatch;
  late Timer _displayTimer;
  String _formattedTotalTime = "00:00:00";
  
  List<Map<String, dynamic>> _ejercicios = [];
  int _currentExerciseIndex = 0;

  // Temporizador para el ejercicio actual
  Timer? _exerciseTimer;
  int _exerciseSecondsRemaining = 0;
  bool _isExerciseTimerActive = false;
  int _initialExerciseSeconds = 0;

  @override
  void initState() {
    super.initState();
    _totalStopwatch = Stopwatch()..start();
    _displayTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _formattedTotalTime = _formatDuration(_totalStopwatch.elapsed);
        });
      }
    });

    final exercises = widget.dayData['ejercicios'] as List<dynamic>? ?? [];
    _ejercicios = exercises.map((ex) {
      return {
        ...ex as Map<String, dynamic>,
        'completado': false,
      };
    }).toList();
  }

  @override
  void dispose() {
    _displayTimer.cancel();
    _exerciseTimer?.cancel();
    _totalStopwatch.stop();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  String _formatSeconds(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  void _startExerciseTimer(int seconds) {
    _exerciseTimer?.cancel();
    setState(() {
      _exerciseSecondsRemaining = seconds;
      _initialExerciseSeconds = seconds;
      _isExerciseTimerActive = true;
    });

    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        if (_exerciseSecondsRemaining > 0) {
          setState(() => _exerciseSecondsRemaining--);
        } else {
          _exerciseTimer?.cancel();
          setState(() => _isExerciseTimerActive = false);
          _showTimeOverDialog();
        }
      }
    });
  }

  void _showTimeOverDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: accentOrange)),
        title: Text('¡TIEMPO AGOTADO!', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900)),
        content: const Text('¿Has terminado este ejercicio?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('NO AÚN', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _markCurrentAsCompleted();
            },
            style: ElevatedButton.styleFrom(backgroundColor: neonGreen),
            child: const Text('SÍ, LISTO', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _markCurrentAsCompleted() {
    setState(() {
      _ejercicios[_currentExerciseIndex]['completado'] = true;
      if (_currentExerciseIndex < _ejercicios.length - 1) {
        _currentExerciseIndex++;
        _exerciseTimer?.cancel();
        _isExerciseTimerActive = false;
        _exerciseSecondsRemaining = 0;
      } else {
        _finishWorkout();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentEx = _ejercicios.isNotEmpty ? _ejercicios[_currentExerciseIndex] : null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => _confirmExit(),
        ),
        title: Text(widget.dayData['nombre_dia']?.toUpperCase() ?? 'ENTRENO', 
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, fontSize: 16, color: accentOrange)),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(_formattedTotalTime, style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildProgressBar(),
          Expanded(
            child: currentEx == null 
                ? const Center(child: Text("No hay ejercicios")) 
                : _buildExerciseView(currentEx),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: (_currentExerciseIndex + 1) / _ejercicios.length,
              backgroundColor: Colors.white10,
              color: neonGreen,
              minHeight: 6,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${_currentExerciseIndex + 1}/${_ejercicios.length}',
            style: GoogleFonts.spaceGrotesk(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseView(Map<String, dynamic> ex) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Text(
            ex['nombre'].toString().toUpperCase(),
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge('${ex['series']} SERIES', neonGreen),
              const SizedBox(width: 8),
              _buildBadge('${ex['reps']} REPS', Colors.white38),
            ],
          ),
          const SizedBox(height: 40),
          
          _isExerciseTimerActive ? _buildActiveTimer() : _buildSetTimerUI(),
          
          const SizedBox(height: 40),
          _buildBottomNavControls(),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: GoogleFonts.spaceGrotesk(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }

  Widget _buildSetTimerUI() {
    return Column(
      children: [
        Text('CONFIGURAR TIEMPO PARA ESTE EJERCICIO', 
          style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontSize: 10, letterSpacing: 1)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _timeOptionButton(1), // 1 min
            _timeOptionButton(3), // 3 min
            _timeOptionButton(5), // 5 min
            _timeOptionButton(10), // 10 min
          ],
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => _startExerciseTimer(5 * 60), // Por defecto 5 mins si no eligen? o forzar elegir
          style: ElevatedButton.styleFrom(
            backgroundColor: neonGreen,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: Text('INICIAR EJERCICIO', style: GoogleFonts.montserrat(fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }

  Widget _timeOptionButton(int mins) {
    return GestureDetector(
      onTap: () => _startExerciseTimer(mins * 60),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: cardColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
        child: Center(
          child: Text('${mins}m', style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildActiveTimer() {
    double progress = _exerciseSecondsRemaining / _initialExerciseSeconds;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
                color: neonGreen,
                backgroundColor: Colors.white10,
              ),
            ),
            Column(
              children: [
                Text(_formatSeconds(_exerciseSecondsRemaining), 
                  style: GoogleFonts.spaceGrotesk(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white)),
                Text('RESTANTE', style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontSize: 10)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => setState(() => _isExerciseTimerActive = false),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.redAccent)),
            ),
            const SizedBox(width: 20),
            ElevatedButton(
              onPressed: _markCurrentAsCompleted,
              style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
              child: const Text('TERMINADO', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNavControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: _currentExerciseIndex > 0 ? () => setState(() => _currentExerciseIndex--) : null,
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white38),
        ),
        TextButton(
          onPressed: _markCurrentAsCompleted,
          child: Text('SALTAR', style: TextStyle(color: Colors.white.withOpacity(0.2))),
        ),
        IconButton(
          onPressed: _currentExerciseIndex < _ejercicios.length - 1 ? () => setState(() => _currentExerciseIndex++) : null,
          icon: const Icon(Icons.arrow_forward_ios, color: Colors.white38),
        ),
      ],
    );
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('¿SALIR?', style: TextStyle(color: Colors.white)),
        content: const Text('Se perderá el progreso de esta sesión.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('SALIR', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }

  void _finishWorkout() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await AuthService().saveRoutineSession(
      userId: auth.user!.uid,
      routineId: widget.routineId,
      nombreRutina: widget.routineData['nombre'],
      ejercicios: _ejercicios,
      duracion: _totalStopwatch.elapsed,
    );
    if (mounted) _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: Color(0xFF39FF14), size: 64),
            const SizedBox(height: 24),
            const Text('¡ENTRENO FINALIZADO!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF39FF14), foregroundColor: Colors.black),
              child: const Text('CONTINUAR'),
            )
          ],
        ),
      ),
    );
  }
}
