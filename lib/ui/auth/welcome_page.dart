import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuADMSuL4t49mUymXsu9TX0voX8uiGD3fgjhK7iMckDZZI_RiBd1Ue9hfBti2EyfBNugCCY__7IuI0nSn4tITTfOoW23Bm4WOSoaR7Icx17JQaNWIUDRBPWY0Cp72cZa7WSeDl4Viyk-bhnyUP2TZi5FlRyL8Ji2b5OU6VMgbv9grwdV6BurxKhlp66pz9SOSlrE4hlme1Y12seJaGnTnFqL-RTs3Nd_nih3N2JldCNbe0nugZgBpuCSousYIQwD_hWusjxamgZzhg',
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.6),
                    Colors.black,
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Top Brand Identity
                  Column(
                    children: [
                      Image.asset(
                        'assets/LogoBodyX.png',
                        height: 80,
                        errorBuilder: (context, error, stackTrace) => Text(
                          'BODY XTREAM',
                          style: GoogleFonts.montserrat(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -2,
                            color: const Color(0xFF39FF14),
                            shadows: [
                              const Shadow(
                                color: Color(0x6639FF14),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 4,
                        width: 48,
                        color: const Color(0xFF39FF14),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Center Text
                  Column(
                    children: [
                      Text(
                        'PATEA TUS LÍMITES',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -2,
                          color: const Color(0xFF39FF14),
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Alcanza tu máximo rendimiento con el rastreador de fuerza más preciso del mundo digital. Sin excusas.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFFBACCB0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // Action Buttons
                  _NeonButton(
                    text: 'INICIAR SESIÓN',
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    isPrimary: true,
                    icon: Icons.login,
                  ),
                  const SizedBox(height: 24),
                  // Decorative Element
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(height: 1, width: 32, color: const Color(0xFF85967C).withValues(alpha: 0.4)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          'ELITE PERFORMANCE TRACKING',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: const Color(0xFFBACCB0).withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      Container(height: 1, width: 32, color: const Color(0xFF85967C).withValues(alpha: 0.4)),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;
  final IconData? icon;

  const _NeonButton({
    required this.text,
    required this.onPressed,
    required this.isPrimary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFF39FF14) : Colors.transparent,
          foregroundColor: isPrimary ? Colors.black : const Color(0xFF39FF14),
          elevation: isPrimary ? 8 : 0,
          shadowColor: isPrimary ? const Color(0xFF39FF14).withValues(alpha: 0.4) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: isPrimary ? BorderSide.none : const BorderSide(color: Color(0xFF39FF14)),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(text),
          ],
        ),
      ),
    );
  }
}
