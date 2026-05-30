class Audiobook {
  final String id;
  final String title;
  final String author;
  final String narrator;
  final String coverUrl;
  final Duration duration;
  final Duration lastPosition;
  final bool isFavorite;
  final bool isDownloaded;
  final String category;
  final String description;
  final List<String> chapters;

  Audiobook({
    required this.id,
    required this.title,
    required this.author,
    required this.narrator,
    required this.coverUrl,
    required this.duration,
    this.lastPosition = Duration.zero,
    this.isFavorite = false,
    this.isDownloaded = false,
    required this.category,
    required this.description,
    required this.chapters,
  });

  double get progressPercentage {
    if (duration == Duration.zero) return 0.0;
    return lastPosition.inSeconds / duration.inSeconds;
  }

  String get remainingTimeString {
    final remaining = duration - lastPosition;
    if (remaining.inHours > 0) {
      return '${remaining.inHours}h ${remaining.inMinutes.remainder(60)}m left';
    }
    return '${remaining.inMinutes}m left';
  }

  Audiobook copyWith({
    String? id,
    String? title,
    String? author,
    String? narrator,
    String? coverUrl,
    Duration? duration,
    Duration? lastPosition,
    bool? isFavorite,
    bool? isDownloaded,
    String? category,
    String? description,
    List<String>? chapters,
  }) {
    return Audiobook(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      narrator: narrator ?? this.narrator,
      coverUrl: coverUrl ?? this.coverUrl,
      duration: duration ?? this.duration,
      lastPosition: lastPosition ?? this.lastPosition,
      isFavorite: isFavorite ?? this.isFavorite,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      category: category ?? this.category,
      description: description ?? this.description,
      chapters: chapters ?? this.chapters,
    );
  }

  // --- Manual JSON Map Serializations ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'narrator': narrator,
      'coverUrl': coverUrl,
      'durationMs': duration.inMilliseconds,
      'lastPositionMs': lastPosition.inMilliseconds,
      'isFavorite': isFavorite,
      'isDownloaded': isDownloaded,
      'category': category,
      'description': description,
      'chapters': chapters,
    };
  }

  factory Audiobook.fromJson(Map<String, dynamic> json) {
    return Audiobook(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String? ?? 'Unknown Author',
      narrator: json['narrator'] as String? ?? 'Unknown Narrator',
      coverUrl: json['coverUrl'] as String? ?? '',
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 0),
      lastPosition: Duration(milliseconds: json['lastPositionMs'] as int? ?? 0),
      isFavorite: json['isFavorite'] as bool? ?? false,
      isDownloaded: json['isDownloaded'] as bool? ?? false,
      category: json['category'] as String? ?? 'General',
      description: json['description'] as String? ?? '',
      chapters: List<String>.from(json['chapters'] ?? const []),
    );
  }
}
