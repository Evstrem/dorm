class Comment {
  final String commentId;
  final String newsId;
  final int residentId;
  final String residentName; // Имя автора
  final String commentText;
  final DateTime createdAt;

  Comment({
    required this.commentId,
    required this.newsId,
    required this.residentId,
    required this.residentName,
    required this.commentText,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      commentId: json['comment_id'].toString(),
      newsId: json['news_id'].toString(),
      residentId: json['resident_id'] as int,
      residentName: json['resident']?['full_name'] ?? 'Неизвестно',
      commentText: json['comment_text'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}