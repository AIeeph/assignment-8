class SearchHistoryEntry {
  const SearchHistoryEntry({
    required this.userId,
    required this.query,
    required this.createdAt,
  });

  final String userId;
  final String query;
  final DateTime createdAt;

  factory SearchHistoryEntry.fromJson(Map<String, dynamic> json) {
    return SearchHistoryEntry(
      userId: json['userId'] as String,
      query: json['query'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'query': query,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
