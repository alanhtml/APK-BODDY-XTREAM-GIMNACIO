import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class CatalogoProductosPage extends StatefulWidget {
  const CatalogoProductosPage({super.key});

  @override
  State<CatalogoProductosPage> createState() => _CatalogoProductosPageState();
}

class _CatalogoProductosPageState extends State<CatalogoProductosPage> {
  String _whatsappNumber = "59171250985"; // Número por defecto

  @override
  void initState() {
    super.initState();
    _fetchContactConfig();
  }

  Future<void> _fetchContactConfig() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('configuracion')
          .doc('contacto')
          .get();
      if (doc.exists && doc.data()?['whatsapp'] != null) {
        if (mounted) {
          setState(() {
            _whatsappNumber = doc.data()!['whatsapp'];
          });
        }
      }
    } catch (e) {
      debugPrint("Error al obtener configuración de contacto: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color neonGreen = Color(0xFF39FF14);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('CATÁLOGO', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('inventario')
            .where('modalidad', isEqualTo: 'venta')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: neonGreen));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text('No hay artículos disponibles', style: GoogleFonts.inter(color: Colors.white38)),
            );
          }

          final docs = snapshot.data!.docs;
          Map<String, List<Map<String, dynamic>>> groupedItems = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final categoria = data['categoria'] ?? 'GENERAL';
            if (!groupedItems.containsKey(categoria)) {
              groupedItems[categoria] = [];
            }
            groupedItems[categoria]!.add(data);
          }

          final categories = groupedItems.keys.toList()..sort();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final categoria = categories[index];
              final items = groupedItems[categoria]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      categoria.toUpperCase(),
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: neonGreen,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return InkWell(
                        onTap: () => _showProductDetails(context, item),
                        child: _buildProductCard(item),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> item) {
    final String? imagenUrl = item['imagenUrl'];
    final bool isBase64 = imagenUrl != null && imagenUrl.startsWith('data:image');

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF222222)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                width: double.infinity,
                child: imagenUrl != null
                    ? (isBase64
                        ? Image.memory(
                            base64Decode(imagenUrl.split(',').last),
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

  void _showProductDetails(BuildContext context, Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0C1609),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        final String? imagenUrl = item['imagenUrl'];
        final bool isBase64 = imagenUrl != null && imagenUrl.startsWith('data:image');

        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    child: SizedBox(
                      width: double.infinity,
                      height: 350,
                      child: imagenUrl != null
                          ? (isBase64
                              ? Image.memory(
                                  base64Decode(imagenUrl.split(',').last),
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  imagenUrl,
                                  fit: BoxFit.cover,
                                ))
                          : const Icon(Icons.image_not_supported, color: Colors.white24, size: 100),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item['nombre']?.toUpperCase() ?? 'ARTÍCULO',
                                style: GoogleFonts.montserrat(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF39FF14).withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item['categoria'] ?? 'GENERAL',
                                style: GoogleFonts.spaceGrotesk(
                                  color: const Color(0xFF39FF14),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'PRECIO',
                          style: GoogleFonts.spaceGrotesk(
                            color: Colors.white38,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          '${item['precioVenta'] ?? 0} Bs.',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF39FF14),
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (item['descripcion'] != null) ...[
                          Text(
                            'DESCRIPCIÓN',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.white38,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item['descripcion'],
                            style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        Text(
                          'DISPONIBILIDAD: ${item['stock'] ?? 0} UNIDADES',
                          style: GoogleFonts.spaceGrotesk(
                            color: (item['stock'] ?? 0) > 0 ? Colors.white54 : Colors.redAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: (item['stock'] ?? 0) > 0 
                              ? () => _confirmPurchase(context, item)
                              : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF39FF14),
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              (item['stock'] ?? 0) > 0 ? 'COMPRAR AHORA' : 'SIN STOCK',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmPurchase(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0C1609),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF39FF14), width: 1),
        ),
        title: Text(
          '¿CONFIRMAR COMPRA?',
          style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Serás redirigido a WhatsApp para coordinar la entrega de "${item['nombre']}" con nuestro recepcionista.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'CANCELAR',
              style: GoogleFonts.spaceGrotesk(color: Colors.white38, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _launchWhatsApp(item);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF39FF14),
              foregroundColor: Colors.black,
            ),
            child: Text(
              'SÍ, CONTINUAR',
              style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _launchWhatsApp(Map<String, dynamic> item) async {
    final String cleanPhone = _whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final String message = "Hola! Estoy interesado en comprar el producto: *${item['nombre']}* \nPrecio: *${item['precioVenta']} Bs.* \nCategoría: ${item['categoria'] ?? 'General'} \n\n¿Podrían darme más información para completar la compra?";
    
    final Uri url = Uri.parse("https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}");
    
    try {
      bool launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("Error al lanzar WhatsApp: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir WhatsApp')),
        );
      }
    }
  }
}
