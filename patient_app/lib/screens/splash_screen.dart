import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../services/sync_service.dart';
import '../../services/tts_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrapApp();
  }

  Future<void> _bootstrapApp() async {
    // Initialize TTS and Sync Service
    await TTSService().init();
    SyncService().initialize();

    // Small delay to present the calming brand visual
    await Future.delayed(const Duration(milliseconds: 1800));

    // Check if patient exists in local SQLite
    final patient = await DatabaseHelper().getPatient();
    if (!mounted) return;

    if (patient != null) {
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: ElderlyTheme.primaryLight,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ElderlyTheme.primary.withOpacity(0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.psychology_rounded,
                  size: 84,
                  color: ElderlyTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "CogniGym",
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: ElderlyTheme.primary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Aapka Rozana Dimagi Sathi",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: ElderlyTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 48),
            // Minimal non-distracting breathing pulse indicator
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                valueColor: AlwaysStoppedAnimation<Color>(ElderlyTheme.primary.withOpacity(0.7)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
