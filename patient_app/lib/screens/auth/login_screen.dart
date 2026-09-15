import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../database/database_helper.dart';
import '../../models/patient_model.dart';
import '../../services/api_service.dart';
import '../../services/tts_service.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/voice_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _idController = TextEditingController(text: "RAM-72");
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Ambient spoken instruction on entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TTSService().speak("Namaste! Kripya apna ID number darj karein aur aage badhein.");
    });
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);
    final idText = _idController.text.trim();

    try {
      final res = await ApiService().loginPatient(idText.isEmpty ? "P001" : idText, "1234");
      final patientData = res['patient'] as Map<String, dynamic>;
      
      final patient = PatientModel(
        id: patientData['id'] ?? idText,
        name: patientData['name'] ?? 'Ram Kumar Ji',
        age: patientData['age'] ?? 72,
        caregiverName: patientData['caregiver_name'] ?? 'Sunita Sharma',
        caregiverPhone: patientData['caregiver_phone'] ?? '+91 98765 43210',
      );

      await DatabaseHelper().savePatient(patient);

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      debugPrint("Login error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElderlyTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Swagat Hai",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: ElderlyTheme.textPrimary),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VoiceBar(
                promptText: "Apna ID number daliye aur button dabayein.",
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ElderlyTheme.surface,
                  borderRadius: BorderRadius.circular(ElderlyTheme.cardBorderRadius),
                  border: Border.all(color: ElderlyTheme.borderLight, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Patient ID ya Phone",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ElderlyTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _idController,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: ElderlyTheme.primary,
                        letterSpacing: 1.5,
                      ),
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: ElderlyTheme.background,
                        hintText: "Jaise: RAM-72",
                        hintStyle: TextStyle(
                          fontSize: 22,
                          color: ElderlyTheme.textSecondary.withOpacity(0.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: ElderlyTheme.primary, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: ElderlyTheme.borderLight, width: 2),
                        ),
                        prefixIcon: const Icon(Icons.badge_rounded, size: 36, color: ElderlyTheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SeniorButton(
                      label: "AAGE BADHEIN (Continue) ➔",
                      spokenText: "Aage badh rahe hain.",
                      backgroundColor: ElderlyTheme.success,
                      height: 74,
                      icon: Icons.check_circle_rounded,
                      onPressed: _handleLogin,
                    ),
              const SizedBox(height: 24),
              SeniorButton(
                label: "Madad Chahiye? 🔊",
                isSecondary: true,
                onPressed: () {
                  TTSService().speak("Agar aapko madad chahiye, toh caregiver ko call karein ya is screen par Patient ID darj karein.");
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
