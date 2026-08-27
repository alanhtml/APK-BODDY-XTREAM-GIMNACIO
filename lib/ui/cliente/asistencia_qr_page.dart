import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/asistencia_service.dart';

class AsistenciaQRPage extends StatefulWidget {
  const AsistenciaQRPage({super.key});

  @override
  State<AsistenciaQRPage> createState() => _AsistenciaQRPageState();
}

class _AsistenciaQRPageState extends State<AsistenciaQRPage> {
  final MobileScannerController controller = MobileScannerController();
  final AsistenciaService _asistenciaService = AsistenciaService();
  bool _isProcessing = false;

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? code = barcodes.first.rawValue;
    if (code == null || !code.startsWith('BODY_XTREAM_ACCESS_')) return;

    setState(() => _isProcessing = true);
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final String uid = authProvider.user?.uid ?? '';

    try {
      final result = await _asistenciaService.registrarAsistenciaQR(
        uid: uid,
        qrToken: code,
      );

      if (!mounted) return;

      _showResultDialog(
        success: result['status'] == 'ACCESO PERMITIDO',
        message: result['status'],
        nombre: result['nombre'],
      );
    } catch (e) {
      if (!mounted) return;
      _showResultDialog(
        success: false,
        message: e.toString().replaceAll('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showResultDialog({required bool success, required String message, String? nombre}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0C1609),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: success ? const Color(0xFF39FF14) : Colors.red)),
        title: Icon(
          success ? Icons.check_circle_outline : Icons.error_outline,
          color: success ? const Color(0xFF39FF14) : Colors.red,
          size: 60,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              success ? '¡ACCESO CONCEDIDO!' : 'ACCESO DENEGADO',
              style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (nombre != null) Text(nombre.toUpperCase(), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message, style: TextStyle(color: success ? const Color(0xFF39FF14) : Colors.redAccent, fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (success) Navigator.pop(context); // Volver al dashboard si fue exitoso
            },
            child: Text('CERRAR', style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('ESCANEAR QR', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          // Overlay para guiar el escaneo
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF39FF14), width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Text(
              'Apunta al código QR del mostrador',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500, backgroundColor: Colors.black54),
            ),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator(color: Color(0xFF39FF14))),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
