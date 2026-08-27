import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import 'historial_pagos_page.dart';

class MembresiaPage extends StatelessWidget {
  const MembresiaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userData = authProvider.userData;
    final Color neonGreen = const Color(0xFF39FF14);
    final Color surfaceColor = const Color(0xFF0C1609);

    // 1. Datos del Plan
    final String planActual = userData?['plan'] ?? 'SIN PLAN';
    
    // 2. Lógica de Fecha de Vencimiento (Más robusta para evitar N/A)
    String vencimientoStr = 'N/A';
    int diasRestantes = 0;
    
    if (userData != null && userData['membresia_fin'] != null) {
      DateTime? fechaFin;
      final rawFin = userData['membresia_fin'];
      
      try {
        if (rawFin is Timestamp) {
          fechaFin = rawFin.toDate();
        } else if (rawFin is String) {
          List<String> parts = rawFin.split('/');
          if (parts.length == 3) {
            fechaFin = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          }
        } else {
          // Intento desesperado: si tiene el método toDate (como los objetos de Firebase)
          fechaFin = (rawFin as dynamic).toDate();
        }
      } catch (e) {
        debugPrint("Error parseando fecha: $e");
      }
      
      if (fechaFin != null) {
        vencimientoStr = "${fechaFin.day.toString().padLeft(2, '0')}/${fechaFin.month.toString().padLeft(2, '0')}/${fechaFin.year}";
        diasRestantes = fechaFin.difference(DateTime.now()).inDays;
        if (diasRestantes < 0) diasRestantes = 0;
      }
    }

    // 3. Estado Activo
    final bool esActivo = userData?['membresia_activa'] == true;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        title: Text(
          'MI MEMBRESÍA',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            color: neonGreen,
            letterSpacing: -1,
          ),
        ),
        shape: const Border(bottom: BorderSide(color: Color(0xFF3C4B35))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card de Estatus
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF182214), Colors.black],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: esActivo ? neonGreen.withValues(alpha: 0.5) : Colors.redAccent.withValues(alpha: 0.5)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PLAN ACTUAL', style: GoogleFonts.spaceGrotesk(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(planActual, style: GoogleFonts.montserrat(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: (esActivo ? neonGreen : Colors.redAccent).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: (esActivo ? neonGreen : Colors.redAccent).withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          esActivo ? 'ACTIVO' : 'VENCIDO',
                          style: TextStyle(color: esActivo ? neonGreen : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10, height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoCol('VENCIMIENTO', vencimientoStr, Icons.calendar_today_outlined),
                      _buildInfoCol('DÍAS RESTANTES', '$diasRestantes Días', Icons.timer_outlined),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            Text('PLANES DISPONIBLES', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFFBACCB0), letterSpacing: 2)),
            const SizedBox(height: 16),
            
            StreamBuilder<DocumentSnapshot>(
              stream: authProvider.authService.getMembershipPlans(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Text('Error al cargar planes', style: TextStyle(color: Colors.red));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final data = snapshot.data!.data() as Map<String, dynamic>?;
                final List<dynamic> planes = data?['lista'] ?? [];
                
                if (planes.isEmpty) return const Text('No hay planes configurados', style: TextStyle(color: Colors.white38));

                return Column(
                  children: planes.map((plan) {
                    final nombre = plan['nombre']?.toString().toUpperCase() ?? 'PLAN';
                    final precio = plan['precio']?.toString() ?? '0';
                    final meses = plan['meses']?.toString() ?? '1';
                    
                    // Descripción dinámica basada en el tiempo
                    String desc = 'Acceso total por $meses ${int.parse(meses) == 1 ? 'mes' : 'meses'}';
                    if (meses == "12") desc = 'Todo incluido + Beneficios anuales';
                    
                    return _buildPlanItem(
                      'PLAN $nombre', 
                      'Bs $precio', 
                      desc, 
                      neonGreen, 
                      isPromo: meses == "12" // Resaltar el anual como promo
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 32),
            Text('HISTORIAL DE PAGOS', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFFBACCB0), letterSpacing: 2)),
            const SizedBox(height: 16),
            const HistorialPagosList(),

            const SizedBox(height: 32),
            Center(child: Text('Para renovar tu plan, por favor acércate a recepción.', textAlign: TextAlign.center, style: GoogleFonts.inter(color: Colors.white38, fontSize: 12))),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCol(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: const Color(0xFF39FF14)),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.spaceGrotesk(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildPlanItem(String name, String price, String features, Color neon, {bool isPromo = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isPromo ? neon.withValues(alpha: 0.5) : const Color(0xFF2D2D2D)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isPromo)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: neon, borderRadius: BorderRadius.circular(4)),
                    child: const Text('RECOMENDADO', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                  ),
                Text(name, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: Colors.white)),
                Text(features, style: GoogleFonts.inter(fontSize: 11, color: Colors.white54)),
              ],
            ),
          ),
          Text(price, style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: neon, fontSize: 16)),
        ],
      ),
    );
  }
}

class HistorialPagosList extends StatelessWidget {
  const HistorialPagosList({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final userId = auth.userData?['docId'] ?? auth.user?.uid ?? '';
    final Color neonGreen = const Color(0xFF39FF14);

    return StreamBuilder<QuerySnapshot>(
      stream: auth.authService.getPaymentHistory(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint("Error en HistorialPagosList: ${snapshot.error}");
          return Column(
            children: [
              const Text('Error al cargar pagos', style: TextStyle(color: Colors.red, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                snapshot.error.toString().contains('index') 
                  ? 'Falta crear un índice en Firestore' 
                  : snapshot.error.toString(),
                style: const TextStyle(color: Colors.white24, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ],
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(strokeWidth: 2),
          ));
        }
        
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF121212), 
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Column(
              children: [
                Icon(Icons.receipt_long, color: Colors.white10, size: 32),
                const SizedBox(height: 8),
                const Text('No hay registros de pagos', style: TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          );
        }

        // Ordenamos en memoria para evitar el error de índice de Firestore
        final sortedDocs = List.from(docs);
        sortedDocs.sort((a, b) {
          final dataA = a.data() as Map<String, dynamic>;
          final dataB = b.data() as Map<String, dynamic>;
          final dateA = (dataA['fecha'] as Timestamp?)?.toDate() ?? DateTime(2000);
          final dateB = (dataB['fecha'] as Timestamp?)?.toDate() ?? DateTime(2000);
          return dateB.compareTo(dateA); // Descendente
        });

        final recentDocs = sortedDocs.take(3).toList();

        return Column(
          children: [
            ...recentDocs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              DateTime? fecha;
              if (data['fecha'] is Timestamp) fecha = (data['fecha'] as Timestamp).toDate();
              fecha ??= DateTime.now();

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data['plan'] ?? 'Pago', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                    Text('Bs ${data['monto']}', style: GoogleFonts.spaceGrotesk(color: neonGreen, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }),
            if (docs.length > 3)
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistorialPagosPage())),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Ver todo el historial', style: TextStyle(color: neonGreen, fontSize: 12)),
                    Icon(Icons.arrow_forward_ios, size: 10, color: neonGreen),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
