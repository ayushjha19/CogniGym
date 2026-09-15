import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/api_service.dart';
import '../../services/tts_service.dart';
import '../../widgets/senior_button.dart';

class VoiceCompanionScreen extends StatefulWidget {
  const VoiceCompanionScreen({Key? key}) : super(key: key);

  @override
  State<VoiceCompanionScreen> createState() => _VoiceCompanionScreenState();
}

class _VoiceCompanionScreenState extends State<VoiceCompanionScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isListening = false;
  String _userSpeech = "Aap mujhse baat kar sakte hain...";
  String _assistantReply = "Namaste Ram Ji! Main aapka dimagi sathi hoon. Kahiye, aaj kaisa mehsoos kar rahe hain?";

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak(_assistantReply);
    });
  }

  void _toggleListening() async {
    if (_isListening) {
      setState(() => _isListening = false);
    } else {
      setState(() {
        _isListening = true;
        _userSpeech = "Sun raha hoon...";
      });
      TTSService().speak("Haanji, kahiye.");

      // Simulate senior voice capture
      Future.delayed(const Duration(seconds: 3), () async {
        if (!mounted) return;
        final prompt = "Mujhe kal subah kahan jaana hai?";
        setState(() {
          _isListening = false;
          _userSpeech = prompt;
        });

        final reply = await ApiService().sendVoiceChat(prompt, "P001");
        if (mounted) {
          setState(() {
            _assistantReply = reply;
          });
          TTSService().speak(reply);
        }
      });
    }
  }

  void _askPreset(String text) async {
    setState(() {
      _userSpeech = text;
    });
    final reply = await ApiService().sendVoiceChat(text, "P001");
    if (mounted) {
      setState(() {
        _assistantReply = reply;
      });
      TTSService().speak(reply);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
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
          "Voice Sathi (Companion)",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              // Conversational Pulsing Orb
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 140 + (_pulseController.value * 20),
                    height: 140 + (_pulseController.value * 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: _isListening
                            ? [Colors.redAccent, Colors.red.withOpacity(0.3)]
                            : [ElderlyTheme.primary, ElderlyTheme.primaryLight.withOpacity(0.4)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening ? Colors.redAccent : ElderlyTheme.primary).withOpacity(0.25),
                          blurRadius: 30,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        _isListening ? Icons.mic : Icons.graphic_eq_rounded,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              // Assistant Speech Bubble
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ElderlyTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ElderlyTheme.primary.withOpacity(0.3), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.support_agent_rounded, color: ElderlyTheme.primary, size: 28),
                        const SizedBox(width: 8),
                        const Text(
                          "Voice Sathi:",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ElderlyTheme.primary),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.volume_up, color: ElderlyTheme.primary),
                          onPressed: () => TTSService().speak(_assistantReply),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _assistantReply,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: ElderlyTheme.textPrimary, height: 1.4),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Quick preset cards for senior convenience
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ActionChip(
                    label: const Text("Aaj kaunsa din hai? 📅", style: TextStyle(fontSize: 16)),
                    onPressed: () => _askPreset("Aaj kaunsa din hai?"),
                  ),
                  ActionChip(
                    label: const Text("Meri dawai ka samay? 💊", style: TextStyle(fontSize: 16)),
                    onPressed: () => _askPreset("Meri dawai ka samay kya hai?"),
                  ),
                  ActionChip(
                    label: const Text("Beti ko call karein 📞", style: TextStyle(fontSize: 16)),
                    onPressed: () => _askPreset("Mujhe beti Sunita se baat karni hai."),
                  ),
                ],
              ),

              const Spacer(),

              SeniorButton(
                label: _isListening ? "SUN RAHA HOON... (Listening) 🎙️" : "BOLNE KE LIYE DABAYEIN 🎙️",
                backgroundColor: _isListening ? Colors.redAccent : ElderlyTheme.primary,
                height: 74,
                icon: Icons.mic_rounded,
                onPressed: _toggleListening,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
