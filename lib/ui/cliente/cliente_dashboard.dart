import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import 'rutinas/rutinas_progreso_page.dart';
import 'reservas/reservas_page.dart';
import 'perfil/perfil_page.dart';
import 'membresia/membresia_page.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import './notificaciones_page.dart';
import './asistencia_qr_page.dart';
import './inventario/catalogo_productos_page.dart';

class ClienteDashboard extends StatefulWidget {
  const ClienteDashboard({super.key});

  @override
  State<ClienteDashboard> createState() => _ClienteDashboardState();
}

class _ClienteDashboardState extends State<ClienteDashboard> {
  int _selectedIndex = 0;
  final Color neonGreen = const Color(0xFF39FF14);
  final Color onSurfaceVariant = const Color(0xFFBACCB0);
  late final NotificationService _notificationService;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _notificationService = NotificationService(db: authProvider.authService.db);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = authProvider.user;
      if (user != null) {
        _notificationService.listenToNotifications(user.uid, context);
      }
    });
  }

  final List<Widget> _pages = [
    const _HomeView(),
    const RutinasProgresoPage(),
    const MembresiaPage(),
    const ReservasPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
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
            _navItem(Icons.fitness_center, Icons.fitness_center, 1, 'ENTRENO'),
            _navItem(Icons.card_membership, Icons.card_membership, 2, 'PLANES'),
            _navItem(Icons.calendar_month_outlined, Icons.calendar_month, 3, 'RESERVAR'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, IconData activeIcon, int index, String label) {
    bool isActive = _selectedIndex == index;
    return GestureDetector(
      onTap: () => navigateToTab(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isActive) Container(width: 24, height: 2, color: neonGreen, margin: const EdgeInsets.only(bottom: 8)),
          Icon(isActive ? activeIcon : icon, color: isActive ? neonGreen : onSurfaceVariant),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 9, fontWeight: FontWeight.w700, color: isActive ? neonGreen : onSurfaceVariant)),
        ],
      ),
    );
  }

  void navigateToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();
  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMembership());
  }

  Future<void> _checkMembership() async {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final String? identifier = authProvider.user?.uid ?? authProvider.userData?['docId'];
    if (identifier != null) {
      await authProvider.authService.validateMembership(identifier);
      if (mounted) await authProvider.refreshUserData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userData = authProvider.userData;
    final Color neonGreen = const Color(0xFF39FF14);
    final Color onSurfaceVariant = const Color(0xFFBACCB0);

    bool esStaff = userData?['rol'] == 'entrenador' || userData?['rol'] == 'admin';
    bool esActivo = userData?['membresia_activa'] == true;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(const Color(0xFF0C1609), neonGreen, onSurfaceVariant, context, authProvider),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(userData, esStaff, esActivo, neonGreen, onSurfaceVariant),
            const SizedBox(height: 32),
            
            _buildSectionTitle('TU PRÓXIMA CLASE', onSurfaceVariant),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: authProvider.authService.getMyNextClasses(authProvider.user?.uid ?? ''),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyStateCard(
                    'No tienes reservas próximas', 
                    Icons.calendar_today, 
                    () => context.findAncestorStateOfType<_ClienteDashboardState>()?.navigateToTab(3)
                  );
                }
                final clase = snapshot.data![0];
                return _buildClassCard(
                  context, 
                  clase['nombre'] ?? 'Clase', 
                  clase['hora'] ?? '--:--', 
                  'Instructor: ${clase['instructor'] ?? 'Personal'}',
                  Icons.timer_outlined, 
                  neonGreen
                );
              },
            ),

            const SizedBox(height: 32),
            _buildSectionTitle('ENTRENAMIENTO DE HOY', onSurfaceVariant),
            StreamBuilder<QuerySnapshot>(
              stream: authProvider.authService.db
                  .collection('rutinas')
                  .where('alumno_id', isEqualTo: authProvider.user?.uid)
                  .where('activa', isEqualTo: true) // Solo buscar la rutina activa
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyStateCard(
                    'No tienes una rutina activa',
                    Icons.fitness_center, 
                    () => context.findAncestorStateOfType<_ClienteDashboardState>()?.navigateToTab(1)
                  );
                }
                
                final routineDoc = snapshot.data!.docs.first;
                final routineData = routineDoc.data() as Map<String, dynamic>;
                final dias = routineData['dias'] as List<dynamic>? ?? [];
                
                final now = DateTime.now();
                const dayNames = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
                final todayName = dayNames[now.weekday - 1];
                
                final todayWorkout = dias.firstWhere(
                  (d) => d['nombre_dia'] == todayName, 
                  orElse: () => null
                );

                bool isRestDay = todayWorkout == null || todayWorkout['habilitado'] == false;

                return _buildRoutineCard(
                  context, 
                  isRestDay ? 'DÍA DE DESCANSO' : (routineData['nombre'] ?? 'Tu Plan'), 
                  isRestDay ? 'Recupera energías para mañana' : '${todayWorkout['ejercicios']?.length ?? 0} Ejercicios para hoy', 
                  isRestDay ? Colors.white38 : neonGreen,
                  isRestDay: isRestDay
                );
              },
            ),

            const SizedBox(height: 32),
            _buildSectionTitle('ACCESOS RÁPIDOS', onSurfaceVariant),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildQuickAction(context, 'Asistencia', Icons.qr_code_scanner, -1),
                  const SizedBox(width: 12),
                  _buildQuickAction(context, 'Entreno', Icons.fitness_center, 1),
                  const SizedBox(width: 12),
                  _buildQuickAction(context, 'Membresía', Icons.card_membership, 2),
                  const SizedBox(width: 12),
                  _buildQuickAction(context, 'Reservar', Icons.calendar_today, 3),
                ],
              ),
            ),

            const SizedBox(height: 32),
            _buildSectionTitle(
              'CATÁLOGO DE ARTÍCULOS', 
              onSurfaceVariant,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogoProductosPage()))
            ),
            const SizedBox(height: 16),
            StreamBuilder<QuerySnapshot>(
              stream: authProvider.authService.db
                  .collection('inventario')
                  .where('modalidad', isEqualTo: 'venta')
                  .limit(3)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Text('No hay artículos disponibles', style: GoogleFonts.inter(color: Colors.white38));
                }

                final items = snapshot.data!.docs;

                return SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length + 1,
                    separatorBuilder: (context, index) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      if (index == items.length) {
                        return _buildViewMoreCard(context);
                      }
                      final item = items[index].data() as Map<String, dynamic>;
                      return _buildInventoryItem(item);
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryItem(Map<String, dynamic> item) {
    final String? imagenUrl = item['imagenUrl'];
    final bool isBase64 = imagenUrl != null && imagenUrl.startsWith('data:image');

    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF222222)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: SizedBox(
              height: 100,
              width: double.infinity,
              child: imagenUrl != null
                  ? (isBase64
                      ? Image.memory(
                          Uri.parse(imagenUrl).data!.contentAsBytes(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, color: Colors.white24),
                        )
                      : Image.network(
                          imagenUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, color: Colors.white24),
                        ))
                  : const Icon(Icons.image_not_supported, color: Colors.white24),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['nombre'] ?? 'Artículo',
                  style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item['precioVenta'] ?? 0} Bs.',
                  style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFF39FF14)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stock: ${item['stock'] ?? 0}',
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.white38),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic>? userData, bool esStaff, bool esActivo, Color neonGreen, Color onSurfaceVariant) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HOLA, ${userData?['nombre']?.toString().toUpperCase() ?? 'ATLETA'}',
          style: GoogleFonts.montserrat(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1, letterSpacing: -1),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: esActivo ? neonGreen.withAlpha(20) : Colors.red.withAlpha(20),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                esActivo ? 'ESTADO: ACTIVO' : 'ESTADO: INACTIVO',
                style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, color: esActivo ? neonGreen : Colors.redAccent),
              ),
            ),
            if (esStaff) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.blue.withAlpha(20), borderRadius: BorderRadius.circular(4)),
                child: Text('STAFF', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.blueAccent)),
              ),
            ]
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, Color color, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, color: color, letterSpacing: 1.5)),
          Icon(Icons.arrow_forward_ios, size: 12, color: color.withAlpha(50)),
        ],
      ),
    );
  }

  Widget _buildViewMoreCard(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogoProductosPage())),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF222222)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF39FF14).withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Color(0xFF39FF14), size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              'VER MÁS',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassCard(BuildContext context, String title, String time, String coach, IconData icon, Color neonGreen) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF222222)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: neonGreen.withAlpha(20), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: neonGreen, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(coach, style: GoogleFonts.inter(fontSize: 12, color: Colors.white38)),
              ],
            ),
          ),
          Text(time, style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w900, color: neonGreen)),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard(String text, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF222222)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white24, size: 24),
            const SizedBox(width: 16),
            Text(text, style: GoogleFonts.inter(color: Colors.white38, fontSize: 14)),
            const Spacer(),
            const Icon(Icons.add_circle_outline, color: Color(0xFF39FF14), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutineCard(BuildContext context, String title, String subtitle, Color accentColor, {bool isRestDay = false}) {
    return InkWell(
      onTap: () => context.findAncestorStateOfType<_ClienteDashboardState>()?.navigateToTab(1),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF111111), // Fondo sólido para evitar NetworkImage en tests
          gradient: const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black, Colors.transparent]
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(title, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(isRestDay ? Icons.nightlight_round : Icons.bolt, color: accentColor, size: 16),
                const SizedBox(width: 8),
                Text(subtitle, style: GoogleFonts.inter(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String label, IconData icon, int index) {
    return InkWell(
      onTap: () {
        if (index == -1) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AsistenciaQRPage()));
        } else {
          context.findAncestorStateOfType<_ClienteDashboardState>()?.navigateToTab(index);
        }
      },
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2D2D2D))),
        child: Column(children: [Icon(icon, color: const Color(0xFF39FF14), size: 24), const SizedBox(height: 8), Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white))]),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Color bgColor, Color neonGreen, Color onSurfaceVariant, BuildContext context, AuthProvider authProvider) {
    return AppBar(
      backgroundColor: bgColor,
      elevation: 0,
      title: Image.asset(
        'assets/LogoBodyX.png',
        height: 40,
        errorBuilder: (context, error, stackTrace) => Text(
          'BODY XTREAM',
          style: GoogleFonts.blackOpsOne(color: neonGreen, fontSize: 22, letterSpacing: 1.5),
        ),
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: Icon(Icons.notifications_none, color: onSurfaceVariant), 
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificacionesPage()))
            ),
            StreamBuilder<int>(
              stream: authProvider.authService.getUnreadCount(authProvider.user?.uid ?? ''),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data! > 0) {
                  return Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '${snapshot.data}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        Padding(padding: const EdgeInsets.only(right: 12.0), child: GestureDetector(onTap: () => _showProfileMenu(context, authProvider), child: CircleAvatar(radius: 16, backgroundColor: neonGreen.withAlpha(25), child: Icon(Icons.person, color: neonGreen, size: 20)))),
      ],
    );
  }

  void _showProfileMenu(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0C1609),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          ListTile(leading: const Icon(Icons.person_outline, color: Color(0xFF39FF14)), title: const Text('Mi Perfil', style: TextStyle(color: Colors.white)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PerfilPage()))),
          ListTile(leading: const Icon(Icons.logout, color: Colors.redAccent), title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent)), onTap: () => auth.logout()),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
