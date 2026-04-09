class News {
  final String newsId;
  final int authorId;
  final int targetFloor; 
  final String title;
  final String content;
  final String? imageUrl;
  final String newsType;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  News({
    required this.newsId,
    required this.authorId,
    required this.targetFloor,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.newsType,
    required this.isPublished,
    required this.createdAt,
    required this.updatedAt,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      newsId: json['news_id'] as String,


      authorId: json['author_id'] is int
          ? json['author_id']
          : int.parse(json['author_id'].toString()),

    
      targetFloor: json['target_floor'] is int
          ? json['target_floor']
          : int.parse(json['target_floor'].toString()),

      title: json['title'] as String,
      content: json['content'] as String,
      imageUrl: json['image_url'] as String?,
      newsType: json['news_type'] as String,
      isPublished: json['is_published'] as bool,

      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
