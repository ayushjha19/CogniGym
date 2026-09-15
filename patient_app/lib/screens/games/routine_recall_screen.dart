import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/game_result_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class RoutineStep {
  final int correctOrder;
  final String title;
  final String icon;

  RoutineStep({
    required this.correctOrder,
    required this.title,
    required this.icon,
  });
}

class RoutineRecallScreen extends StatefulWidget {
  const RoutineRecallScreen({Key? key}) : super(key: key);

  @override
  State<RoutineRecallScreen> createState() => _RoutineRecallScreenState();
}

class _RoutineRecallScreenState extends State<RoutineRecallScreen> {
  late List<RoutineStep> _currentSteps;
  late DateTime _startTime;
  int _attemptsCount = 0;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _currentSteps = [
      RoutineStep(correctOrder: 1, title: "Daant Saaf Karna (Brush Teeth)", icon: "🪥"),
      RoutineStep(correctOrder: 2, title: "Subah Ka Nashta (Breakfast)", icon: "🍽️"),
      RoutineStep(correctOrder: 3, title: "Subah Ki Dawai (Morning Medicine)", icon: "💊"),
      RoutineStep(correctOrder: 4, title: "Dhoop Mein Sair (Morning Walk)", icon: "🚶"),
    ]..shuffle(); // Start shuffled

    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Rozana Niyam Khel. Subah pehle kya hota hai, us kram mein lagayein.");
    });
  }

  void _moveUp(int index) {
    if (index > 0) {
      setState(() {
        final item = _currentSteps.removeAt(index);
        _currentSteps.insert(index - 1, item);
      });
      TTSService().speak(_currentSteps[index - 1].title);
    }
  }

  void _moveDown(int index) {
    if (index < _currentSteps.length - 1) {
      setState(() {
        final item = _currentSteps.removeAt(index);
        _currentSteps.insert(index + 1, item);
      });
      TTSService().speak(_currentSteps[index + 1].title);
    }
  }

  Future<void> _checkAndSubmit() async {
    _attemptsCount++;
    final endTime = DateTime.now();
    final durationSeconds = endTime.difference(_startTime).inSeconds.toDouble();

    bool isCorrect = true;
    for (int i = 0; i < _currentSteps.length; i++) {
      if (_currentSteps[i].correctOrder != i + 1) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect) {
      final score = (_attemptsCount == 1) ? 100.0 : (_attemptsCount == 2 ? 85.0 : 70.0);
      final result = GameResultModel(
        id: "RES-DR-${DateTime.now().millisecondsSinceEpoch}",
        sessionId: "SESS-TODAY",
        gameType: "routine_recall",
        difficultyLevel: "easy",
        score: score,
        accuracy: score / 100.0,
        reactionTimeSeconds: durationSeconds,
        errorsCount: _attemptsCount - 1,
        hintsUsed: 0,
        startedAt: _startTime,
        completedAt: endTime,
      );

      await DatabaseHelper().saveGameResult(result);
      TTSService().speak("Bahut badhiya! Sahi kram mein jamaya hai.");

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.sessionCompleted);
    } else {
      TTSService().speak("Dhyan se dekhiye. Pehle daant saaf karte hain, phir nashta aur dawai. Ek baar phir koshish karein.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Kripya kram dobara check karein.",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          backgroundColor: ElderlyTheme.warning,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Khel 3: Rozana Niyam",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const VoiceBar(promptText: "Subah ke kaamo ko sahi kram mein lagaiye."),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _currentSteps.length,
                  itemBuilder: (context, index) {
                    final step = _currentSteps[index];
                    return CognitiveCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: ElderlyTheme.primaryLight,
                            child: Text(
                              "${index + 1}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ElderlyTheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(step.icon, style: const TextStyle(fontSize: 34)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              step.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: ElderlyTheme.textPrimary,
                              ),
                            ),
                          ),
                          Column(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 36, color: ElderlyTheme.primary),
                                onPressed: index > 0 ? () => _moveUp(index) : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 36, color: ElderlyTheme.primary),
                                onPressed: index < _currentSteps.length - 1 ? () => _moveDown(index) : null,
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
              SeniorButton(
                label: "Sahi Ho Gaya (Check) ✓",
                spokenText: "Check kar rahe hain.",
                backgroundColor: ElderlyTheme.success,
                height: 72,
                onPressed: _checkAndSubmit,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
