import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/memory_model.dart';
import '../../services/tts_service.dart';
import '../../widgets/cognitive_card.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class MemoryLaneScreen extends StatefulWidget {
  const MemoryLaneScreen({Key? key}) : super(key: key);

  @override
  State<MemoryLaneScreen> createState() => _MemoryLaneScreenState();
}

class _MemoryLaneScreenState extends State<MemoryLaneScreen> {
  List<MemoryModel> _memories = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final list = await DatabaseHelper().getMemories();
    if (mounted) {
      setState(() {
        _memories = list;
        _isLoading = false;
      });
      _speakCurrentMemory();
    }
  }

  void _speakCurrentMemory() {
    if (_memories.isNotEmpty) {
      final current = _memories[_currentIndex];
      TTSService().speak("${current.title}. ${current.description}");
    }
  }

  void _nextMemory() {
    if (_currentIndex < _memories.length - 1) {
      setState(() => _currentIndex++);
      _speakCurrentMemory();
    } else {
      setState(() => _currentIndex = 0);
      _speakCurrentMemory();
    }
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
          "Hamari Yaadein (Memory Lane)",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: _isLoading || _memories.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const VoiceBar(promptText: "Purani tasveeron ko dekhein aur yaadein taaza karein."),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          CognitiveCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Photo Frame Container
                                Container(
                                  height: 260,
                                  decoration: BoxDecoration(
                                    color: ElderlyTheme.primaryLight.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: ElderlyTheme.borderLight, width: 2),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        // Elegant placeholder illustration if asset missing
                                        Container(
                                          color: ElderlyTheme.primaryLight,
                                          child: const Center(
                                            child: Icon(
                                              Icons.photo_size_select_actual_rounded,
                                              size: 96,
                                              color: ElderlyTheme.primary,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 12,
                                          left: 12,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.7),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              _memories[_currentIndex].relationshipTag,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  _memories[_currentIndex].title,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: ElderlyTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _memories[_currentIndex].description,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: ElderlyTheme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SeniorButton(
                                  label: "Parivar Ki Awaaz Sunein 🔊",
                                  spokenText: _memories[_currentIndex].description,
                                  isSecondary: true,
                                  onPressed: () {
                                    TTSService().speak("Beti Sunita ki taraf se: ${_memories[_currentIndex].description}");
                                  },
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SeniorButton(
                                    label: "Haan, Yaad Hai 😊",
                                    spokenText: "Haan, mujhe yaad hai.",
                                    backgroundColor: ElderlyTheme.success,
                                    onPressed: () {
                                      TTSService().speak("Bahut achha! Parivar ke sath ye pyara pal tha.");
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SeniorButton(
                                    label: "Agli Photo ➔",
                                    spokenText: "Agli photo dekhte hain.",
                                    backgroundColor: ElderlyTheme.primary,
                                    onPressed: _nextMemory,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
