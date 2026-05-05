class WatchEvent {
  const WatchEvent({
    required this.userId,
    required this.movieId,
    required this.watchedAt,
  });

  final String userId;
  final String movieId;
  final DateTime watchedAt;

  factory WatchEvent.fromJson(Map<String, dynamic> json) {
    return WatchEvent(
      userId: json['userId'] as String,
      movieId: json['movieId'] as String,
      watchedAt: DateTime.parse(json['watchedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'movieId': movieId,
      'watchedAt': watchedAt.toIso8601String(),
    };
  }
}
