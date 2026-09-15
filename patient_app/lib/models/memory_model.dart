class MemoryModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String? audioUrl;
  final String relationshipTag; // e.g. 'Poti (Granddaughter)', 'Ghar (Old Home)'
  final String dateContext;     // e.g. 'Diwali 2019'
  DateTime? lastShownAt;

  MemoryModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.imageUrl,
    this.audioUrl,
    required this.relationshipTag,
    this.dateContext = '',
    this.lastShownAt,
  });

  factory MemoryModel.fromJson(Map<String, dynamic> json) {
    return MemoryModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      audioUrl: json['audio_url'] as String?,
      relationshipTag: json['relationship_tag'] as String? ?? 'Family',
      dateContext: json['date_context'] as String? ?? '',
      lastShownAt: json['last_shown_at'] != null
          ? DateTime.tryParse(json['last_shown_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'audio_url': audioUrl,
      'relationship_tag': relationshipTag,
      'date_context': dateContext,
      'last_shown_at': lastShownAt?.toIso8601String(),
    };
  }
}
