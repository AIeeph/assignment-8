class SavedMovie {
  const SavedMovie({
    required this.userId,
    required this.movieId,
    required this.addedAt,
    required this.partySize,
  });

  final String userId;
  final String movieId;
  final DateTime addedAt;
  final int partySize;

  factory SavedMovie.fromJson(Map<String, dynamic> json) {
    return SavedMovie(
      userId: json['userId'] as String,
      movieId: json['movieId'] as String,
      addedAt: DateTime.parse(json['addedAt'] as String),
      partySize: json['partySize'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'movieId': movieId,
      'addedAt': addedAt.toIso8601String(),
      'partySize': partySize,
    };
  }
}
