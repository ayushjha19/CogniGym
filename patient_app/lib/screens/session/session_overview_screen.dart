import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/senior_button.dart';

class SessionOverviewScreen extends StatefulWidget {
  const SessionOverviewScreen({Key? key}) : super(key: key);

  @override
  State<SessionOverviewScreen> createState() => _SessionOverviewScreenState();
}

class _SessionOverviewScreenState extends State<SessionOverviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Aaj ke session mein teen saral activities hain. Pehli activity shuru karne ke liye neeche button dabayein.");
    });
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
          "Aaj Ka Session",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "3 Saral Dimagi Khel",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: ElderlyTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Kripya aaram se baithein. Koi jaldbazi nahi hai.",
                style: TextStyle(fontSize: 18, color: ElderlyTheme.textSecondary),
              ),
              const SizedBox(height: 24),

              // Game 1 Step Card
              CognitiveCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: ElderlyTheme.primaryLight,
                      radius: 26,
                      child: const Text("1", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ElderlyTheme.primary)),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Jodi Milao (Memory Match)", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                          Text("Ek jaisi tasveerein dhoondhein", style: TextStyle(fontSize: 15, color: ElderlyTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Game 2 Step Card
              CognitiveCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: ElderlyTheme.successLight,
                      radius: 26,
                      child: const Text("2", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ElderlyTheme.success)),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Yaad Rakhein (Recall)", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                          Text("Dekh kar pehchanein", style: TextStyle(fontSize: 15, color: ElderlyTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Game 3 Step Card
              CognitiveCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: ElderlyTheme.warningLight,
                      radius: 26,
                      child: const Text("3", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ElderlyTheme.warning)),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Rozana Niyam (Daily Routine)", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                          Text("Subah ke kram ko jamayein", style: TextStyle(fontSize: 15, color: ElderlyTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SeniorButton(
                label: "PEHLA KHEL SHURU KAREIN ➔",
                spokenText: "Chaliye Jodi Milao khel shuru karte hain.",
                backgroundColor: ElderlyTheme.success,
                height: 74,
                icon: Icons.play_arrow_rounded,
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.memoryMatch);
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
