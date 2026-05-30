class Bookmark {
  final String id;
  final String audiobookId;
  final Duration timestamp;
  final String? note;
  final DateTime createdAt;

  Bookmark({
    required this.id,
    required this.audiobookId,
    required this.timestamp,
    this.note,
    required this.createdAt,
  });

  Bookmark copyWith({
    String? id,
    String? audiobookId,
    Duration? timestamp,
    String? note,
    DateTime? createdAt,
  }) {
    return Bookmark(
      id: id ?? this.id,
      audiobookId: audiobookId ?? this.audiobookId,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // --- Manual JSON Map Serializations ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audiobookId': audiobookId,
      'timestampMs': timestamp.inMilliseconds,
      'note': note,
      'createdAtIso': createdAt.toIso8601String(),
    };
  }

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] as String,
      audiobookId: json['audiobookId'] as String,
      timestamp: Duration(milliseconds: json['timestampMs'] as int? ?? 0),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAtIso'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
