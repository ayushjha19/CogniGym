import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/reminder_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({Key? key}) : super(key: key);

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<ReminderModel> _reminders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Aapke aaj ke reminders ki soochi. Kripya samay par dawai aur paani lein.");
    });
  }

  Future<void> _loadReminders() async {
    final list = await DatabaseHelper().getReminders();
    if (mounted) {
      setState(() {
        _reminders = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _acknowledge(ReminderModel reminder) async {
    await DatabaseHelper().acknowledgeReminder(reminder.id);
    TTSService().speak("${reminder.title} poora darj kar liya gaya.");
    _loadReminders();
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
          "Aaj Ke Reminders",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const VoiceBar(promptText: "Dawai lene ke baad 'Le Liya' button dabayein."),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _reminders.length,
                      itemBuilder: (context, index) {
                        final item = _reminders[index];
                        final isDone = item.acknowledgedAt != null;

                        return CognitiveCard(
                          borderColor: isDone ? ElderlyTheme.success.withOpacity(0.4) : ElderlyTheme.borderLight,
                          backgroundColor: isDone ? ElderlyTheme.successLight.withOpacity(0.3) : ElderlyTheme.surface,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 26,
                                    backgroundColor: item.category == 'medicine' 
                                        ? ElderlyTheme.warningLight 
                                        : ElderlyTheme.primaryLight,
                                    child: Icon(
                                      item.category == 'medicine' ? Icons.medication_rounded : Icons.water_drop_rounded,
                                      size: 32,
                                      color: item.category == 'medicine' ? ElderlyTheme.warning : ElderlyTheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          "Samay: ${item.timeDue}",
                                          style: const TextStyle(fontSize: 16, color: ElderlyTheme.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isDone)
                                    const Icon(Icons.check_circle_rounded, color: ElderlyTheme.success, size: 36)
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: SeniorButton(
                                      label: "Suniye 🔊",
                                      height: 52,
                                      isSecondary: true,
                                      onPressed: () {
                                        TTSService().speak(item.voicePrompt.isNotEmpty ? item.voicePrompt : item.title);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  if (!isDone)
                                    Expanded(
                                      child: SeniorButton(
                                        label: "Le Liya ✓",
                                        height: 52,
                                        backgroundColor: ElderlyTheme.success,
                                        onPressed: () => _acknowledge(item),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
