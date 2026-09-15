import 'package:flutter_test/flutter_test.dart';
import '../lib/models/patient_model.dart';
import '../lib/models/game_result_model.dart';
import '../lib/models/reminder_model.dart';

void main() {
  group('CogniGym Data Models Unit Tests', () {
    test('PatientModel serialization and deserialization', () {
      final patient = PatientModel(
        id: 'P001',
        name: 'Ram Kumar Ji',
        age: 72,
        languagePreference: 'hi',
        caregiverName: 'Sunita Sharma',
        caregiverPhone: '+91 98765 43210',
        baselineScore: 75.0,
      );

      final json = patient.toJson();
      expect(json['id'], 'P001');
      expect(json['name'], 'Ram Kumar Ji');

      final reconstructed = PatientModel.fromJson(json);
      expect(reconstructed.id, patient.id);
      expect(reconstructed.age, 72);
    });

    test('GameResultModel accuracy & score boundaries', () {
      final result = GameResultModel(
        id: 'RES-01',
        sessionId: 'SESS-01',
        gameType: 'memory_match',
        difficultyLevel: 'easy',
        score: 85.0,
        accuracy: 0.85,
        reactionTimeSeconds: 4.2,
        errorsCount: 1,
        hintsUsed: 0,
        startedAt: DateTime.now(),
        completedAt: DateTime.now().add(const Duration(seconds: 40)),
      );

      expect(result.score, 85.0);
      expect(result.syncStatus, 'pending');
      expect(result.errorsCount, 1);
    });

    test('ReminderModel acknowledgement state', () {
      final reminder = ReminderModel(
        id: 'REM-01',
        title: 'BP Medicine',
        category: 'medicine',
        timeDue: '09:00 AM',
      );

      expect(reminder.acknowledgedAt, isNull);
      reminder.acknowledgedAt = DateTime.now();
      expect(reminder.acknowledgedAt, isNotNull);
    });
  });
}
