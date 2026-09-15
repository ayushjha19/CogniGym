class ReminderModel {
  final String id;
  final String title;
  final String category; // 'medicine', 'water', 'exercise', 'appointment'
  final String timeDue; // '09:00 AM'
  final String repeatSchedule; // 'daily', 'weekdays', 'once'
  final String voicePrompt;
  final bool isActive;
  DateTime? acknowledgedAt;
  String syncStatus;

  ReminderModel({
    required this.id,
    required this.title,
    required this.category,
    required this.timeDue,
    this.repeatSchedule = 'daily',
    this.voicePrompt = '',
    this.isActive = true,
    this.acknowledgedAt,
    this.syncStatus = 'synced',
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String? ?? 'medicine',
      timeDue: json['time_due'] as String? ?? '09:00 AM',
      repeatSchedule: json['repeat_schedule'] as String? ?? 'daily',
      voicePrompt: json['voice_prompt'] as String? ?? '',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      acknowledgedAt: json['acknowledged_at'] != null 
          ? DateTime.tryParse(json['acknowledged_at'] as String) 
          : null,
      syncStatus: json['sync_status'] as String? ?? 'synced',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'time_due': timeDue,
      'repeat_schedule': repeatSchedule,
      'voice_prompt': voicePrompt,
      'is_active': isActive ? 1 : 0,
      'acknowledged_at': acknowledgedAt?.toIso8601String(),
      'sync_status': syncStatus,
    };
  }
}
