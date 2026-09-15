import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../models/reminder_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/senior_button.dart';

class ReminderAlertDialog extends StatefulWidget {
  final ReminderModel reminder;
  final VoidCallback onAcknowledge;

  const ReminderAlertDialog({
    Key? key,
    required this.reminder,
    required this.onAcknowledge,
  }) : super(key: key);

  @override
  State<ReminderAlertDialog> createState() => _ReminderAlertDialogState();
}

class _ReminderAlertDialogState extends State<ReminderAlertDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final msg = widget.reminder.voicePrompt.isNotEmpty
          ? widget.reminder.voicePrompt
          : "Dhyan dein! ${widget.reminder.title} ka samay ho gaya hai.";
      TTSService().speak(msg);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ElderlyTheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: ElderlyTheme.warningLight,
                shape: BoxShape.circle,
                border: Border.all(color: ElderlyTheme.warning, width: 3),
              ),
              child: const Center(
                child: Icon(
                  Icons.medication_rounded,
                  size: 56,
                  color: ElderlyTheme.warning,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "🔔 Dhyan Dein",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ElderlyTheme.warning),
            ),
            const SizedBox(height: 8),
            Text(
              widget.reminder.title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Nirdharit Samay: ${widget.reminder.timeDue}",
              style: const TextStyle(fontSize: 18, color: ElderlyTheme.textSecondary),
            ),
            const SizedBox(height: 32),
            SeniorButton(
              label: "LE LIYA (Done) ✓",
              spokenText: "Dawai le li gayi.",
              backgroundColor: ElderlyTheme.success,
              height: 72,
              onPressed: () {
                widget.onAcknowledge();
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
            SeniorButton(
              label: "10 MIN BAAD (Snooze) ⏳",
              spokenText: "10 minute baad dobara batayenge.",
              isSecondary: true,
              height: 64,
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
