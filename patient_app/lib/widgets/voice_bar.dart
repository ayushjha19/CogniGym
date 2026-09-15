import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../services/tts_service.dart';

class VoiceBar extends StatelessWidget {
  final String promptText;
  final VoidCallback? onHelpPressed;

  const VoiceBar({
    Key? key,
    required this.promptText,
    this.onHelpPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ElderlyTheme.primaryLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ElderlyTheme.primary.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.volume_up_rounded, color: ElderlyTheme.primary, size: 32),
            onPressed: () {
              TTSService().speak(promptText);
            },
            tooltip: "Suniye (Listen)",
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              promptText,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ElderlyTheme.primary,
              ),
            ),
          ),
          if (onHelpPressed != null) ...[
            TextButton.icon(
              onPressed: onHelpPressed,
              icon: const Icon(Icons.mic, color: ElderlyTheme.primary, size: 24),
              label: const Text(
                "Madad",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: ElderlyTheme.primary,
                ),
              ),
            )
          ]
        ],
      ),
    );
  }
}
