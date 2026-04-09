import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/news.dart';

class NewsViewModel extends ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;

  List<News> newsList = [];
  bool isLoading = false;

  /// Загружает новости для конкретного этажа
  Future<void> loadNews(int floor) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await supabase
          .from('news')
          .select()
          .or('target_floor.eq.0,target_floor.eq.$floor')
          .order('created_at', ascending: false);

      newsList = response
          .map((e) => News.fromJson(Map<String, dynamic>.from(e)))
          .toList();
        } catch (e, st) {
      debugPrint("Ошибка загрузки новостей: $e\n$st");
      newsList = [];
    }

    isLoading = false;
    notifyListeners();
  }

  /// Загружает изображение в Supabase Storage 
  Future<String?> uploadImage(File file) async {
    try {
      final filename = file.path.split(Platform.pathSeparator).last;
      final path = 'news/${DateTime.now().millisecondsSinceEpoch}_$filename';

      // Загрузка файла в bucket "dorm"
      await supabase.storage.from('dorm').upload(path, file);

      
      final url = supabase.storage.from('dorm').getPublicUrl(path);
      return url;
    } catch (e, st) {
      debugPrint("Ошибка загрузки изображения: $e\n$st");
      return null;
    }
  }


  Future<bool> createNews({
    required int authorId,
    required int targetFloor,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      await supabase.from('news').insert({
        'author_id': authorId,
        'target_floor': targetFloor,
        'title': title,
        'content': content,
        'image_url': imageUrl,
        'news_type': 'general',
        'is_published': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e, st) {
      debugPrint("Ошибка создания новости: $e\n$st");
      return false;
    }
  }


  Future<bool> updateNews({
    required String newsId,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      await supabase.from('news').update({
        'title': title,
        'content': content,
        'image_url': imageUrl,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('news_id', newsId);

      return true;
    } catch (e, st) {
      debugPrint("Ошибка обновления новости: $e\n$st");
      return false;
    }
  }
}
