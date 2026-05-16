// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final String? errorMessage;

  const SplashScreen({super.key, this.errorMessage});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Creates the futuristic terminal loading effect
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Colors based on your DESIGN.md
    const Color bg = Color(0xFF000000);
    const Color outline = Color(0xFF988E90);
    const Color surfaceVariant = Color(0xFF353535);

    return Scaffold(
      backgroundColor: bg,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            // ── LOGO ─────────────────────────────────────────
            Image.asset(
              'assets/app_logo.png', // Ensure your cropped logo is placed here
              height: 160,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if image isn't found
                return Container(
                  height: 160,
                  width: 160,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Add assets/app_logo.png',
                      style: TextStyle(color: outline)),
                );
              },
            ),
            const SizedBox(height: 32),

            // ── TITLES ───────────────────────────────────────
            const Text(
              'SENTINEL CORE',
              style: TextStyle(
                fontFamily: 'HankenGrotesk',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.02,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'CRIME PREDICTION ENGINE',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: outline,
                letterSpacing: 2.5, // High tracking for technical blueprint aesthetic
              ),
            ),

            const SizedBox(height: 80),

            // ── PROGRESS BAR & STATUS ────────────────────────
            if (widget.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF93000A).withOpacity(0.2), // Error container
                  border: Border.all(color: const Color(0xFFFFB4AB)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'SYSTEM FAILURE: ${widget.errorMessage!}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    color: Color(0xFFFFB4AB),
                    fontSize: 12,
                  ),
                ),
              )
            else
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final progress = _controller.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'INITIALIZING_CORE',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: outline,
                            ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: const TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: const Color(0xFF1B1B1B),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 2,
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.shield_outlined,
                            color: outline,
                            size: 14,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'LEVEL 4 AUTHENTICATION REQUIRED',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: outline,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

            const Spacer(),

            // ── TERMINAL FOOTER ──────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _TerminalText('SYS_STATUS: ACTIVE'),
                    SizedBox(height: 6),
                    _TerminalText('LATENCY: 0.042ms'),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    _TerminalText('ENCRYPTION: AES-256-GCM'),
                    SizedBox(height: 6),
                    _TerminalText('NODE: PR-77-DELTA'),
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// Helper widget for the faint footer text
class _TerminalText extends StatelessWidget {
  final String text;
  const _TerminalText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: 9,
        fontWeight: FontWeight.w500,
        color: Color(0xFF353535), // Faint surface-variant color
        letterSpacing: 0.5,
      ),
    );
  }
}