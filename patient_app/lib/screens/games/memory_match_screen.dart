import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/game_result_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class CardItem {
  final int id;
  final String symbol;
  final String hindiName;
  bool isFlipped;
  bool isMatched;

  CardItem({
    required this.id,
    required this.symbol,
    required this.hindiName,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({Key? key}) : super(key: key);

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  List<CardItem> _cards = [];
  CardItem? _firstSelected;
  CardItem? _secondSelected;
  bool _isProcessing = false;

  // Performance Telemetry
  int _flipsCount = 0;
  int _errorsCount = 0;
  int _hintsUsed = 0;
  int _pairsFound = 0;
  late DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _initializeCards();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Jodi Milao Khel. Ek jaisi do tasveeron par touch karein.");
    });
  }

  void _initializeCards() {
    // Culturally familiar, easily distinguishable pairs
    final rawPairs = [
      {'symbol': '🥭', 'name': 'Aam'},
      {'symbol': '🪔', 'name': 'Diya'},
      {'symbol': '☕', 'name': 'Chai Cup'},
    ];

    List<CardItem> list = [];
    int idCounter = 0;
    for (var p in rawPairs) {
      list.add(CardItem(id: idCounter++, symbol: p['symbol']!, hindiName: p['name']!));
      list.add(CardItem(id: idCounter++, symbol: p['symbol']!, hindiName: p['name']!));
    }
    list.shuffle();

    setState(() {
      _cards = list;
    });
  }

  void _onCardTapped(CardItem card) {
    if (_isProcessing || card.isFlipped || card.isMatched) return;

    setState(() {
      card.isFlipped = true;
      _flipsCount++;
    });

    TTSService().speak(card.hindiName);

    if (_firstSelected == null) {
      _firstSelected = card;
    } else {
      _secondSelected = card;
      _checkMatch();
    }
  }

  void _checkMatch() {
    _isProcessing = true;

    if (_firstSelected!.symbol == _secondSelected!.symbol) {
      // Match found!
      Timer(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _firstSelected!.isMatched = true;
          _secondSelected!.isMatched = true;
          _pairsFound++;
          _firstSelected = null;
          _secondSelected = null;
          _isProcessing = false;
        });

        TTSService().speak("Bahut badhiya! Jodi mil gayi.");

        if (_pairsFound == 3) {
          _handleGameCompletion();
        }
      });
    } else {
      // Mismatch
      Timer(const Duration(milliseconds: 1400), () {
        if (!mounted) return;
        setState(() {
          _firstSelected!.isFlipped = false;
          _secondSelected!.isFlipped = false;
          _firstSelected = null;
          _secondSelected = null;
          _errorsCount++;
          _isProcessing = false;
        });
        TTSService().speak("Koi baat nahi. Dobara koshish karein.");
      });
    }
  }

  void _useHint() {
    if (_isProcessing || _hintsUsed >= 2) return;

    // Find first unmatched pair
    final unmatched = _cards.where((c) => !c.isMatched && !c.isFlipped).toList();
    if (unmatched.length >= 2) {
      final targetSymbol = unmatched.first.symbol;
      final pair = _cards.where((c) => c.symbol == targetSymbol).toList();

      setState(() {
        _hintsUsed++;
        for (var c in pair) c.isFlipped = true;
      });

      TTSService().speak("Dhyan se dekhiye, ye jodi mil rahi hai.");

      Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() {
          for (var c in pair) {
            if (!c.isMatched) c.isFlipped = false;
          }
        });
      });
    }
  }

  Future<void> _handleGameCompletion() async {
    final endTime = DateTime.now();
    final durationSeconds = endTime.difference(_startTime).inSeconds.toDouble();
    final accuracy = 3.0 / (_flipsCount / 2.0).clamp(3.0, 20.0);
    final score = (accuracy * 100).clamp(50.0, 100.0);

    final result = GameResultModel(
      id: "RES-MM-${DateTime.now().millisecondsSinceEpoch}",
      sessionId: "SESS-TODAY",
      gameType: "memory_match",
      difficultyLevel: "easy",
      score: score,
      accuracy: accuracy,
      reactionTimeSeconds: durationSeconds,
      errorsCount: _errorsCount,
      hintsUsed: _hintsUsed,
      startedAt: _startTime,
      completedAt: endTime,
    );

    await DatabaseHelper().saveGameResult(result);

    TTSService().speak("Shabash! Pehla khel safaltapoorvak poora hua.");

    if (!mounted) return;
    _showTransitionModal();
  }

  void _showTransitionModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Bahut Badhiya! 🎉", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        content: const Text(
          "Aapne sabhi jodiyaan dhoondh li hain!\nAb agli activity 'Yaad Rakhein' shuru karte hain.",
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          SeniorButton(
            label: "AGLA KHEL (Recall) ➔",
            backgroundColor: ElderlyTheme.success,
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacementNamed(context, AppRoutes.rememberRecall);
            },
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
        title: const Text(
          "Khel 1: Jodi Milao",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, size: 32, color: ElderlyTheme.primary),
            onPressed: () {
              TTSService().speak("Ek jaisi do tasveerein dhoondhein. Agar madad chahiye toh Hint button dabayein.");
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const VoiceBar(
              promptText: "Ek jaisi do tasveerein dhoondhiye.",
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Jodiyan: $_pairsFound / 3", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Galatiyan: $_errorsCount", style: const TextStyle(fontSize: 18, color: ElderlyTheme.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return GestureDetector(
                      onTap: () => _onCardTapped(card),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: card.isMatched 
                              ? ElderlyTheme.successLight 
                              : (card.isFlipped ? ElderlyTheme.surface : ElderlyTheme.primaryLight),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: card.isMatched 
                                ? ElderlyTheme.success 
                                : (card.isFlipped ? ElderlyTheme.primary : ElderlyTheme.borderLight),
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: card.isFlipped || card.isMatched
                              ? Text(
                                  card.symbol,
                                  style: const TextStyle(fontSize: 54),
                                )
                              : const Icon(
                                  Icons.question_mark_rounded,
                                  size: 46,
                                  color: ElderlyTheme.primary,
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: SeniorButton(
                label: "Madad (Hint) 💡",
                isSecondary: true,
                spokenText: "Madad dikhayi ja rahi hai.",
                height: 58,
                onPressed: _useHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
