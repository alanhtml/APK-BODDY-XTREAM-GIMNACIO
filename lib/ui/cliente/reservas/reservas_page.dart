import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';

class ReservasPage extends StatefulWidget {
  const ReservasPage({super.key});

  @override
  State<ReservasPage> createState() => _ReservasPageState();
}

class _ReservasPageState extends State<ReservasPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color accentOrange = const Color(0xFFFF5722);
  final Color bgColor = const Color(0xFF050505);
  final Color cardColor = const Color(0xFF111111);
  final Color borderColor = const Color(0xFF1E1E1E);
  
  DateTime _selectedDate = DateTime.now();

  // Formateador que siempre detecta si es el día actual del sistema
  String _formatDateManual(DateTime date) {
    final now = DateTime.now();
    final isToday = date.day == now.day && 
                    date.month == now.month && 
                    date.year == now.year;
    
    final meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    String formatted = "${date.day} de ${meses[date.month - 1]} de ${date.year}";
    
    return isToday ? "Hoy, $formatted" : formatted;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text('Clases Grupales', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 24)),
        actions: [
          GestureDetector(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 30)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: accentOrange,
                        onPrimary: Colors.white,
                        surface: cardColor,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null && picked != _selectedDate) {
                setState(() => _selectedDate = picked);
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: accentOrange.withValues(alpha: 0.1), 
                borderRadius: BorderRadius.circular(20), 
                border: Border.all(color: accentOrange.withValues(alpha: 0.3))
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: accentOrange, size: 14),
                  const SizedBox(width: 8),
                  Text(
                    _formatDateManual(_selectedDate),
                    style: TextStyle(color: accentOrange, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _selectedDate.day == DateTime.now().day ? 'Reserva tu lugar en nuestras sesiones guiadas de hoy.' : 'Sesiones disponibles para el ${_formatDateManual(_selectedDate)}',
              style: const TextStyle(color: Colors.white38, fontSize: 13)
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: authProvider.authService.getClasesByDate(_selectedDate),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14)));
                }
                
                final allClases = snapshot.data ?? [];
                
                // Filtro ultra-flexible para asegurar que se vean
                final clases = allClases.where((c) {
                  try {
                    final dynamic rawFecha = c['fecha'];
                    DateTime? fechaClase;
                    
                    if (rawFecha is Timestamp) {
                      fechaClase = rawFecha.toDate();
                    } else if (rawFecha is String) {
                      // Por si acaso se guardó como texto
                      fechaClase = DateTime.parse(rawFecha);
                    }

                    if (fechaClase == null) return false;

                    // SOLO filtramos que sea el mismo día (Año, Mes, Día)
                    return fechaClase.year == _selectedDate.year && 
                           fechaClase.month == _selectedDate.month && 
                           fechaClase.day == _selectedDate.day;
                  } catch (e) {
                    debugPrint("Error filtrando clase: $e");
                    return false;
                  }
                }).toList();
                
                if (clases.isEmpty) {
                  return _buildEmptyState();
                }

                // Ordenar clases por hora
                clases.sort((a, b) => (a['hora'] ?? '').compareTo(b['hora'] ?? ''));

                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  color: neonGreen,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: clases.length,
                    itemBuilder: (context, index) => _buildClassCard(clases[index], user?.uid ?? ''),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassCard(Map<String, dynamic> data, String userId) {
    final List inscritos = (data['inscritos'] as List?) ?? [];
    final bool isBooked = inscritos.contains(userId);
    final int cuposTotales = data['cupos_totales'] ?? 0;
    final int cuposLibres = data['cupos_disponibles'] ?? 0;
    final bool isFull = cuposLibres <= 0;

    // Validación de tiempo expirado
    bool isExpired = false;
    try {
      final fechaDoc = (data['fecha'] as Timestamp).toDate();
      final horaPartes = (data['hora'] as String).split(':');
      final DateTime claseDateTime = DateTime(
        fechaDoc.year,
        fechaDoc.month,
        fechaDoc.day,
        int.parse(horaPartes[0]),
        int.parse(horaPartes[1]),
      );
      isExpired = claseDateTime.isBefore(DateTime.now());
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBooked ? neonGreen.withValues(alpha: 0.5) : (isExpired ? Colors.white10 : borderColor),
          width: isBooked ? 2 : 1,
        ),
        boxShadow: isBooked ? [
          BoxShadow(color: neonGreen.withValues(alpha: 0.1), blurRadius: 10, spreadRadius: 1)
        ] : [],
      ),
      child: Opacity(
        opacity: (isExpired && !isBooked) ? 0.5 : 1.0,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(data['nombre'] ?? 'Sin Nombre', 
                            style: GoogleFonts.montserrat(
                              fontSize: 18, 
                              fontWeight: FontWeight.bold, 
                              color: isExpired && !isBooked ? Colors.white38 : Colors.white
                            )),
                          if (isBooked) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check_circle, color: neonGreen, size: 18),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(data['instructor'] ?? 'Instructor', 
                        style: const TextStyle(color: Colors.white38, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isBooked ? neonGreen.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05), 
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child: Text(data['hora'] ?? '--:--', 
                    style: TextStyle(color: isBooked ? neonGreen : (isExpired ? Colors.white38 : Colors.white), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Disponibilidad', style: TextStyle(color: Colors.white38, fontSize: 11)),
                    Text(isExpired ? 'Clase iniciada' : '$cuposLibres de $cuposTotales cupos',
                      style: TextStyle(
                        color: isExpired ? Colors.white24 : (isFull ? Colors.redAccent : (cuposLibres < 5 ? Colors.orange : Colors.white70)),
                        fontWeight: FontWeight.bold, 
                        fontSize: 13
                      )
                    ),
                  ],
                ),
                SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: (isBooked || isFull || isExpired) ? null : () => _handleBooking(Provider.of<AuthProvider>(context, listen: false).authService, data['id'], userId, data['nombre']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBooked ? Colors.transparent : (isFull || isExpired ? Colors.white10 : accentOrange),
                      foregroundColor: Colors.white,
                      side: isBooked ? BorderSide(color: neonGreen) : BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: Text(
                      isBooked ? 'ESTÁS INSCRITO' : (isExpired ? 'EXPIRADO' : (isFull ? 'AGOTADO' : 'RESERVAR LUGAR')),
                      style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getTagColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'crossfit': return Colors.redAccent;
      case 'yoga': return Colors.greenAccent;
      case 'spinning': return Colors.blueAccent;
      default: return accentOrange;
    }
  }

  void _handleBooking(AuthService authService, String classId, String userId, String className) async {
    try {
      await authService.reserveClass(classId, userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Lugar reservado en $className!'),
            backgroundColor: neonGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al reservar: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 64, color: Colors.white10),
          SizedBox(height: 16),
          Text('No hay clases disponibles para esta fecha', style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}
