import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  final Color neonGreen = const Color(0xFF39FF14);
  final Color cardColor = const Color(0xFF111111);
  final Color accentOrange = const Color(0xFFFF5722);
  final AuthService _authService = AuthService();
  
  String _selectedFilter = 'TODAS';

  @override
  void initState() {
    super.initState();
    _markRead();
  }

  void _markRead() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user != null) {
      await _authService.markAllNotificationsAsRead(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('CENTRO DE AVISOS', style: GoogleFonts.montserrat(fontWeight: FontWeight.w900, color: neonGreen, fontStyle: FontStyle.italic)),
        iconTheme: IconThemeData(color: neonGreen),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('usuarios')
                  .doc(user?.uid)
                  .collection('notificaciones')
                  .orderBy('fecha', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allDocs = snapshot.data?.docs ?? [];
                final docs = _selectedFilter == 'TODAS' 
                    ? allDocs 
                    : allDocs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return data['tipo']?.toString().toUpperCase() == _selectedFilter;
                      }).toList();

                if (docs.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return _buildNotificationItem(data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['TODAS', 'RUTINA', 'CLASE', 'MEMBRESIA'];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? neonGreen.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? neonGreen : Colors.white10),
              ),
              child: Center(
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? neonGreen : Colors.white38,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: data['leido'] == true ? Colors.white.withValues(alpha: 0.05) : neonGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _getIcon(data['tipo']),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(data['titulo'] ?? 'Aviso', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                    if (data['leido'] == false)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: neonGreen, shape: BoxShape.circle),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(data['mensaje'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
                const SizedBox(height: 12),
                Text(
                  _formatTimestamp(data['fecha'] as Timestamp?),
                  style: const TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final date = timestamp.toDate();
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) return 'HACE ${diff.inMinutes} MIN';
    if (diff.inHours < 24) return 'HACE ${diff.inHours} HORAS';
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          Text('No hay avisos en esta categoría', style: GoogleFonts.spaceGrotesk(color: Colors.white24, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _getIcon(String? type) {
    IconData icon;
    Color color;

    switch (type?.toLowerCase()) {
      case 'rutina':
        icon = Icons.fitness_center;
        color = Colors.blueAccent;
        break;
      case 'clase':
        icon = Icons.calendar_today;
        color = neonGreen;
        break;
      case 'membresia':
        icon = Icons.credit_card;
        color = Colors.redAccent;
        break;
      default:
        icon = Icons.notifications;
        color = accentOrange;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
