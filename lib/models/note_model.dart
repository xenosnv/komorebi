class KomorebiNote {
  const KomorebiNote({
    required this.id,
    required this.content,
    required this.mood,
    required this.supportCount,
    required this.createdAt,
    this.reactions = const {},
    this.encouragements = const [],
  });

  final String id;
  final String content;
  final String mood;
  final int supportCount;
  final DateTime createdAt;
  final Map<String, int> reactions;
  final List<String> encouragements;

  factory KomorebiNote.fromJson(Map<String, dynamic> json) {
    final rawReactions = json['reactions'];
    final rawEncouragements = json['encouragements'];

    return KomorebiNote(
      id: json['id'] as String,
      content: json['content'] as String,
      mood: json['mood'] as String,
      supportCount: (json['support_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      reactions: rawReactions is Map
          ? rawReactions.map(
              (key, value) =>
                  MapEntry(key.toString(), value is num ? value.toInt() : 0),
            )
          : const {},
      encouragements: rawEncouragements is List
          ? rawEncouragements.whereType<String>().toList(growable: false)
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'mood': mood,
    'support_count': supportCount,
    'created_at': createdAt.toIso8601String(),
    if (reactions.isNotEmpty) 'reactions': reactions,
    if (encouragements.isNotEmpty) 'encouragements': encouragements,
  };
}
