import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateNewsViewModel extends ChangeNotifier {
  final supabase = Supabase.instance.client;

  bool isLoading = false;

  Future<bool> createNews({
  required int authorId,
  required int targetFloor,
  required String title,
  required String content,
  String newsType = "general",
}) async {
  isLoading = true;
  notifyListeners();

  try {
    await supabase.from('news').insert({
      'author_id': authorId,
      'target_floor': targetFloor,
      'title': title,
      'content': content,
      'image_url': null,
      'news_type': newsType,
      'is_published': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    isLoading = false;
    notifyListeners();
    return true;
  } catch (e) {
    debugPrint("Ошибка создания новости: $e");
    isLoading = false;
    notifyListeners();
    return false;
  }
}

}
