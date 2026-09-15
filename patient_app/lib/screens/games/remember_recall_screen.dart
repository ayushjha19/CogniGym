import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/game_result_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class RememberRecallScreen extends StatefulWidget {
  const RememberRecallScreen({Key? key}) : super(key: key);

  @override
  State<RememberRecallScreen> createState() => _RememberRecallScreenState();
}

enum RecallPhase { memorize, retention, recall }

class RecallItem {
  final String symbol;
  final String name;
  final bool isTarget;
  bool isSelected;

  RecallItem({
    required this.symbol,
    required this.name,
    required this.isTarget,
    this.isSelected = false,
  });
}

class RememberRecallScreenState extends State<RememberRecallScreen> {
  RecallPhase _phase = RecallPhase.memorize;
  int _memorizeSecondsLeft = 8;
  Timer? _countdownTimer;
  late DateTime _startTime;

  final List<RecallItem> _targetItems = [
    RecallItem(symbol: '🍎', name: 'Seb (Apple)', isTarget: true),
    RecallItem(symbol: '🔑', name: 'Chaabi (Key)', isTarget: true),
    RecallItem(symbol: '🥛', name: 'Doodh (Milk)', isTarget: true),
  ];

  late List<RecallItem> _allCandidateItems;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _prepareCandidates();
    _startMemorizePhase();
  }

  void _prepareCandidates() {
    final distractors = [
      RecallItem(symbol: '🪑', name: 'Kursi', isTarget: false),
      RecallItem(symbol: '🚌', name: 'Bus', isTarget: false),
      RecallItem(symbol: '🌸', name: 'Phool', isTarget: false),
    ];
    _allCandidateItems = [..._targetItems, ...distractors]..shuffle();
  }

  void _startMemorizePhase() {
    TTSService().speak("In teeno cheezon ko dhyan se dekhiye aur yaad rakhiye: Seb, Chaabi, Doodh.");

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_memorizeSecondsLeft > 1) {
        setState(() => _memorizeSecondsLeft--);
      } else {
        _countdownTimer?.cancel();
        _moveToRetentionPhase();
      }
    });
  }

  void _moveToRetentionPhase() {
    setState(() => _phase = RecallPhase.retention);
    TTSService().speak("Ek pal intezar karein.");

    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _phase = RecallPhase.recall);
      TTSService().speak("Aapne kaunsi cheezein dekhi thi? Unpar touch karke chuniye.");
    });
  }

  void _onCandidateTapped(RecallItem item) {
    setState(() {
      item.isSelected = !item.isSelected;
    });
    TTSService().speak(item.name);
  }

  Future<void> _submitRecall() async {
    final endTime = DateTime.now();
    final durationSeconds = endTime.difference(_startTime).inSeconds.toDouble();

    int correctPicks = _allCandidateItems.where((i) => i.isTarget && i.isSelected).length;
    int falsePicks = _allCandidateItems.where((i) => !i.isTarget && i.isSelected).length;

    double accuracy = (correctPicks / 3.0) - (falsePicks * 0.2);
    if (accuracy < 0.3) accuracy = 0.3;
    final score = (accuracy * 100).clamp(40.0, 100.0);

    final result = GameResultModel(
      id: "RES-RR-${DateTime.now().millisecondsSinceEpoch}",
      sessionId: "SESS-TODAY",
      gameType: "remember_recall",
      difficultyLevel: "easy",
      score: score,
      accuracy: accuracy,
      reactionTimeSeconds: durationSeconds,
      errorsCount: falsePicks + (3 - correctPicks),
      hintsUsed: 0,
      startedAt: _startTime,
      completedAt: endTime,
    );

    await DatabaseHelper().saveGameResult(result);
    TTSService().speak("Bahut khoob! Yaad-daasht ka abhyas poora hua.");

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Shaandar! 🎉", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        content: Text(
          "Aapne 3 mein se $correctPicks sahi cheezein pehchaani!\nAb aakhiri activity 'Rozana Niyam' shuru karte hain.",
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          SeniorButton(
            label: "AGLA KHEL (Routine) ➔",
            backgroundColor: ElderlyTheme.success,
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacementNamed(context, AppRoutes.routineRecall);
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Khel 2: Yaad Rakhein",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: _buildPhaseContent(),
      ),
    );
  }

  Widget _buildPhaseContent() {
    if (_phase == RecallPhase.memorize) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const VoiceBar(promptText: "In cheezon ko dhyan se dekhiye aur yaad rakhiye."),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _memorizeSecondsLeft / 8.0,
              backgroundColor: ElderlyTheme.borderLight,
              color: ElderlyTheme.primary,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Text("Samay: $_memorizeSecondsLeft second", style: const TextStyle(fontSize: 16, color: ElderlyTheme.textSecondary)),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: _targetItems.length,
                itemBuilder: (context, index) {
                  final item = _targetItems[index];
                  return CognitiveCard(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Row(
                      children: [
                        Text(item.symbol, style: const TextStyle(fontSize: 48)),
                        const SizedBox(width: 24),
                        Text(
                          item.name,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SeniorButton(
              label: "Maine Yaad Kar Liya ✓",
              spokenText: "Maine yaad kar liya.",
              backgroundColor: ElderlyTheme.primary,
              onPressed: () {
                _countdownTimer?.cancel();
                _moveToRetentionPhase();
              },
            ),
          ],
        ),
      );
    } else if (_phase == RecallPhase.retention) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty_rounded, size: 72, color: ElderlyTheme.primary),
            SizedBox(height: 16),
            Text(
              "Thoda Intezar Kijiye...",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.primary),
            ),
          ],
        ),
      );
    } else {
      // Recall phase
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const VoiceBar(promptText: "Aapne kaunsi cheezein dekhi thi? Touch karein."),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.15,
                ),
                itemCount: _allCandidateItems.length,
                itemBuilder: (context, index) {
                  final item = _allCandidateItems[index];
                  return GestureDetector(
                    onTap: () => _onCandidateTapped(item),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: item.isSelected ? ElderlyTheme.successLight : ElderlyTheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: item.isSelected ? ElderlyTheme.success : ElderlyTheme.borderLight,
                          width: item.isSelected ? 3.0 : 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(item.symbol, style: const TextStyle(fontSize: 44)),
                          const SizedBox(height: 6),
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: item.isSelected ? ElderlyTheme.success : ElderlyTheme.textPrimary,
                            ),
                          ),
                          if (item.isSelected) ...[
                            const SizedBox(height: 4),
                            const Icon(Icons.check_circle, color: ElderlyTheme.success, size: 24),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SeniorButton(
              label: "Mera Jawab Poora Hua ✓",
              spokenText: "Jawab darj ho gaya.",
              backgroundColor: ElderlyTheme.success,
              height: 72,
              onPressed: _submitRecall,
            ),
          ],
        ),
      );
    }
  }
}
