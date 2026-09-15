import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/voice_bar.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Aapki pragati ki report. Aapka dimaag har din behtar perform kar raha hai!");
    });
  }

  Widget _buildProgressBar(String label, String icon, double value, String rating, Color color) {
    return CognitiveCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  rating,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: ElderlyTheme.borderLight,
              color: color,
              minHeight: 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 32, color: ElderlyTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Aapki Pragati (Progress)",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VoiceBar(promptText: "Aap har din lagan se abhyas kar rahe hain."),
              const SizedBox(height: 8),

              // 7-Day Streak Card
              CognitiveCard(
                backgroundColor: ElderlyTheme.primaryLight.withOpacity(0.4),
                borderColor: ElderlyTheme.primary.withOpacity(0.3),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("🔥", style: TextStyle(fontSize: 28)),
                        SizedBox(width: 10),
                        Text(
                          "Is Hafte Ka Abhyas (Weekly Streak)",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ElderlyTheme.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDayPill("Som", true),
                        _buildDayPill("Mangal", true),
                        _buildDayPill("Budh", true),
                        _buildDayPill("Guru", true),
                        _buildDayPill("Shukra", false),
                        _buildDayPill("Shani", false),
                        _buildDayPill("Ravi", false),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),
              _buildProgressBar("Yaad-daasht (Memory)", "🧠", 0.82, "Bahut Achha", ElderlyTheme.primary),
              _buildProgressBar("Dhyan (Attention)", "🎯", 0.74, "Achha", ElderlyTheme.success),
              _buildProgressBar("Rozana Niyam (Routine)", "📅", 0.88, "Shandar", ElderlyTheme.warning),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ElderlyTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ElderlyTheme.borderLight),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 36),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          "Aapke parivar ko aapki pragati par garv hai!",
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: ElderlyTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayPill(String day, bool isDone) {
    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: isDone ? ElderlyTheme.success : ElderlyTheme.borderLight,
          child: Icon(
            isDone ? Icons.check : Icons.circle_outlined,
            size: 20,
            color: isDone ? Colors.white : ElderlyTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDone ? ElderlyTheme.success : ElderlyTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
