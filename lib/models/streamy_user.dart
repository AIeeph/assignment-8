class StreamyUser {
  const StreamyUser({
    required this.id,
    required this.username,
    required this.themeMode,
    required this.isLoggedIn,
  });

  final String id;
  final String username;
  final String themeMode;
  final bool isLoggedIn;

  factory StreamyUser.fromJson(Map<String, dynamic> json) {
    return StreamyUser(
      id: json['id'] as String,
      username: json['username'] as String,
      themeMode: json['themeMode'] as String,
      isLoggedIn: json['isLoggedIn'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'themeMode': themeMode,
      'isLoggedIn': isLoggedIn,
    };
  }
}
