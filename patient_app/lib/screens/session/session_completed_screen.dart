import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../services/sync_service.dart';
import '../../services/tts_service.dart';
import '../../widgets/senior_button.dart';

class SessionCompletedScreen extends StatefulWidget {
  const SessionCompletedScreen({Key? key}) : super(key: key);

  @override
  State<SessionCompletedScreen> createState() => _SessionCompletedScreenState();
}

class _SessionCompletedScreenState extends State<SessionCompletedScreen> {
  @override
  void initState() {
    super.initState();
    SyncService().flushPendingQueue();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Shabash! Aaj aapne teeno dimagi activities safaltapoorvak poori kar li hain. Aapka dimaag active aur swasth hai!");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: ElderlyTheme.successLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: ElderlyTheme.success, width: 4),
                ),
                child: const Center(
                  child: Icon(
                    Icons.emoji_events_rounded,
                    size: 84,
                    color: ElderlyTheme.success,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                "Shabash Ram Ji! 🎉",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: ElderlyTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "Aaj Ka Session Poora Hua",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: ElderlyTheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "Aapne sabhi teeno activities poori kar li hain. Aapka abhyas darj ho gaya hai.",
                style: TextStyle(
                  fontSize: 18,
                  color: ElderlyTheme.textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: ElderlyTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ElderlyTheme.borderLight, width: 2),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("🔥", style: TextStyle(fontSize: 32)),
                    SizedBox(width: 12),
                    Text(
                      "5 Din Lagatar Abhyas!",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ElderlyTheme.warning,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SeniorButton(
                label: "WAPAS HOME JAYEIN (Home) ➔",
                spokenText: "Home screen par wapas chalte hain.",
                backgroundColor: ElderlyTheme.primary,
                height: 74,
                icon: Icons.home_rounded,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
