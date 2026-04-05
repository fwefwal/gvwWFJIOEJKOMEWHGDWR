/// Model representing a single post from JSONPlaceholder API.
/// Maps directly to the JSON structure returned by /posts endpoint.
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Parses a JSON map into a [Post] instance.
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  @override
  String toString() => 'Post(id: $id, userId: $userId, title: $title)';
}
