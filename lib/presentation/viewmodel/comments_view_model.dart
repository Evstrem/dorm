import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/сomment.dart';

class CommentsViewModel extends ChangeNotifier {
  final supabase = Supabase.instance.client;

  List<Comment> comments = [];
  bool loading = false;

  Future<void> loadComments(String newsId) async {
    try {
      loading = true;
      notifyListeners();

      final data = await supabase
          .from('comment')
          .select('*, resident:resident_id(full_name)')
          .eq('news_id', newsId)
          .order('created_at', ascending: false);

      comments = (data as List)
          .map((e) => Comment.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Ошибка загрузки комментариев: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> addComment(String newsId, int residentId, String text) async {
    try {
      if (text.trim().isEmpty) return false;

      await supabase.from('comment').insert({
        'news_id': newsId,
        'resident_id': residentId,
        'comment_text': text.trim(),
      });

      await loadComments(newsId);
      return true;
    } catch (e) {
      print('Ошибка добавления комментария: $e');
      return false;
    }
  }

  Future<bool> deleteComment(String commentId, String newsId) async {
  try {
    await supabase
        .from('comment')
        .delete()
        .eq('comment_id', commentId);

    await loadComments(newsId);
    return true;
  } catch (e) {
    print('Ошибка удаления комментария: $e');
    return false;
  }
}
}