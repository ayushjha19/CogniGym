import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/patient_model.dart';
import '../../models/reminder_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PatientModel? _patient;
  ReminderModel? _nextReminder;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final patient = await DatabaseHelper().getPatient();
    final reminders = await DatabaseHelper().getReminders();
    
    ReminderModel? dueReminder;
    if (reminders.isNotEmpty) {
      dueReminder = reminders.firstWhere(
        (r) => r.acknowledgedAt == null,
        orElse: () => reminders.first,
      );
    }

    if (mounted) {
      setState(() {
        _patient = patient;
        _nextReminder = dueReminder;
        _isLoading = false;
      });

      // Greeting speech
      final name = patient?.name ?? "Ram Ji";
      TTSService().speak("Namaste $name! Aaj ka din shubh ho. Aaj ka dimagi session shuru karein.");
    }
  }

  Future<void> _acknowledgeReminder() async {
    if (_nextReminder != null) {
      await DatabaseHelper().acknowledgeReminder(_nextReminder!.id);
      TTSService().speak("Bahut achha! Dawai darj kar li gayi.");
      _loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final name = _patient?.name ?? "Ram Ji";

    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      appBar: AppBar(
        backgroundColor: ElderlyTheme.surface,
        elevation: 0,
        toolbarHeight: 80,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: ElderlyTheme.primaryLight,
              child: Icon(Icons.person, color: ElderlyTheme.primary, size: 36),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Namaste, $name",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: ElderlyTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text(
                    "Aapka dimaag swasth hai 🧠",
                    style: TextStyle(
                      fontSize: 15,
                      color: ElderlyTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over_rounded, color: ElderlyTheme.primary, size: 34),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.voiceCompanion);
            },
            tooltip: "Voice Assistant",
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VoiceBar(
                promptText: "Aaj ka Dimagi Session shuru karne ke liye neeche button dabayein.",
                onHelpPressed: () {
                  Navigator.pushNamed(context, AppRoutes.voiceCompanion);
                },
              ),

              // --- 1. HERO CARD: TODAY'S BRAIN WORKOUT ---
              CognitiveCard(
                backgroundColor: ElderlyTheme.primary,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.psychology_rounded, size: 40, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Aaj Ka Dimagi Session",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "3 Chhoti Activities • 8 Minute",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SeniorButton(
                      label: "SHURU KAREIN (Start) ▶",
                      spokenText: "Chaliye session shuru karte hain.",
                      backgroundColor: ElderlyTheme.success,
                      textColor: Colors.white,
                      height: 68,
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.sessionOverview);
                      },
                    ),
                  ],
                ),
              ),

              // --- 2. NEXT DUE REMINDER ---
              if (_nextReminder != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_rounded, color: ElderlyTheme.warning, size: 28),
                      const SizedBox(width: 8),
                      const Text(
                        "Dhyan Dein (Reminder)",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: ElderlyTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                CognitiveCard(
                  backgroundColor: ElderlyTheme.warningLight,
                  borderColor: ElderlyTheme.warning.withOpacity(0.5),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: ElderlyTheme.warning,
                            radius: 24,
                            child: Icon(Icons.medication_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nextReminder!.title,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: ElderlyTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  "Samay: ${_nextReminder!.timeDue}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: ElderlyTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SeniorButton(
                              label: "Suniye 🔊",
                              height: 54,
                              isSecondary: true,
                              onPressed: () {
                                TTSService().speak(_nextReminder!.voicePrompt.isNotEmpty 
                                    ? _nextReminder!.voicePrompt 
                                    : "Aapki dawai lene ka samay ho gaya hai.");
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SeniorButton(
                              label: "Theek Hai ✓",
                              height: 54,
                              backgroundColor: ElderlyTheme.success,
                              onPressed: _acknowledgeReminder,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              // --- 3. THREE LARGE CATEGORY CARDS ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: const Text(
                  "Aur Suvidhayein (Other Features)",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ElderlyTheme.textPrimary,
                  ),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: CognitiveCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.memoryLane),
                      child: Column(
                        children: const [
                          Icon(Icons.photo_library_rounded, size: 44, color: ElderlyTheme.primary),
                          SizedBox(height: 10),
                          Text(
                            "Yaadein",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Memory Lane",
                            style: TextStyle(fontSize: 14, color: ElderlyTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: CognitiveCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.progress),
                      child: Column(
                        children: const [
                          Icon(Icons.insights_rounded, size: 44, color: ElderlyTheme.success),
                          SizedBox(height: 10),
                          Text(
                            "Pragati",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Progress",
                            style: TextStyle(fontSize: 14, color: ElderlyTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              CognitiveCard(
                onTap: () => Navigator.pushNamed(context, AppRoutes.voiceCompanion),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: ElderlyTheme.primaryLight,
                      child: Icon(Icons.record_voice_over_rounded, color: ElderlyTheme.primary, size: 32),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Voice Sathi (Bol Kar Baat Karein)",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Koi bhi sawal ya baat karein",
                            style: TextStyle(fontSize: 14, color: ElderlyTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: ElderlyTheme.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
