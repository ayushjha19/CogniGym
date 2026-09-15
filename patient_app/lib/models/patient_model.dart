class PatientModel {
  final String id;
  final String name;
  final int age;
  final String languagePreference;
  final String caregiverName;
  final String caregiverPhone;
  final double baselineScore;
  final DateTime createdAt;

  PatientModel({
    required this.id,
    required this.name,
    required this.age,
    this.languagePreference = 'hi',
    required this.caregiverName,
    required this.caregiverPhone,
    this.baselineScore = 70.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] as String,
      name: json['name'] as String,
      age: json['age'] as int? ?? 70,
      languagePreference: json['language_preference'] as String? ?? 'hi',
      caregiverName: json['caregiver_name'] as String? ?? '',
      caregiverPhone: json['caregiver_phone'] as String? ?? '',
      baselineScore: (json['baseline_score'] as num?)?.toDouble() ?? 70.0,
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'language_preference': languagePreference,
      'caregiver_name': caregiverName,
      'caregiver_phone': caregiverPhone,
      'baseline_score': baselineScore,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
