import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FloorNewsViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool isLoading = false;
  String? errorMessage;
  List<Map<String, dynamic>> newsList = [];

  Future<void> loadFloorNews(int floor) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final response = await _supabase
          .from('news')
          .select()
          .eq('news_type', 'floor')
          .eq('target_floor', floor)
          .eq('is_published', true)
          .order('created_at', ascending: false);

      newsList = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      errorMessage = "Ошибка загрузки новостей: $e";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
