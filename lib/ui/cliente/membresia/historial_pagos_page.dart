import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';

class HistorialPagosPage extends StatelessWidget {
  const HistorialPagosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final uid = authProvider.user?.uid;
    final Color neonGreen = const Color(0xFF39FF14);
    final Color surfaceColor = const Color(0xFF0C1609);
    final Color cardColor = const Color(0xFF1A1A1A);
    final Color borderColor = const Color(0xFF2D2D2D);
    final Color onSurfaceVariant = const Color(0xFFBACCB0);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        title: Text(
          'HISTORIAL DE PAGOS',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: neonGreen,
          ),
        ),
        iconTheme: IconThemeData(color: neonGreen),
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: Color(0xFF3C4B35))),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: AuthService().getPaymentHistory(authProvider.userData?['docId'] ?? uid ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error: ${snapshot.error}', 
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)
                ),
              )
            );
          }
          
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 64, color: onSurfaceVariant.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('No se encontraron pagos registrados', style: GoogleFonts.inter(color: onSurfaceVariant)),
                ],
              ),
            );
          }

          // Ordenamos en memoria para evitar el error de índice
          final sortedDocs = List.from(docs);
          sortedDocs.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>;
            final dataB = b.data() as Map<String, dynamic>;
            final dateA = (dataA['fecha'] as Timestamp?)?.toDate() ?? DateTime(2000);
            final dateB = (dataB['fecha'] as Timestamp?)?.toDate() ?? DateTime(2000);
            return dateB.compareTo(dateA);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDocs.length,
            itemBuilder: (context, index) {
              final p = sortedDocs[index].data() as Map<String, dynamic>;
              final date = (p['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
              // Manejo de monto como String o Num
              final monto = p['monto']?.toString() ?? '0';
              final concepto = p['plan'] ?? 'Membresía';
              final metodo = p['metodo'] ?? 'Efectivo'; // 'metodo' segun tu captura

              // Formato manual dd/mm/yyyy para evitar LocaleDataException
              final fechaStr = "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: borderColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.payment, color: neonGreen),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(concepto, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                          Text(fechaStr, style: GoogleFonts.inter(fontSize: 12, color: onSurfaceVariant)),
                          Text('Método: $metodo', style: GoogleFonts.inter(fontSize: 10, color: onSurfaceVariant.withValues(alpha: 0.7))),
                        ],
                      ),
                    ),
                    Text('Bs $monto', style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.bold, color: neonGreen)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
