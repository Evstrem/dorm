import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/models/application.dart';
import '../../data/models/resident.dart';
import '../../services/notification_service.dart';

class ApplicationsViewModel extends ChangeNotifier {
  final SupabaseClient _client = Supabase.instance.client;

  List<Application> _applications = [];
  List<Application> get applications => _applications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _searchQuery = '';
  // Загрузка заявлений
  Future<void> fetchApplications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _client
          .from('application')
          .select(
            'application_id, '
            'resident_id, '
            'application_type, '
            'application_date, '
            'details, '
            'status, '
            'status_comment, '
            'resident(full_name)',
          )
          .neq('status', 'Принято');

      _applications = (response as List)
          .map((data) => Application.fromJson(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching applications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Получение жителя
  Future<Resident?> getResidentById(int residentId) async {
    try {
      final response = await _client
          .from('resident')
          .select()
          .eq('resident_id', residentId)
          .single();

      return Resident.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching resident: $e');
      return null;
    }
  }

  // Обновление статуса
  Future<void> updateStatus(
    int applicationId,
    String newStatus, {
    String? statusComment,
  }) async {
    try {
      final String? cleanedComment =
          statusComment != null ? statusComment.trim() : null;

      final Map<String, dynamic> updateData = {
        'status': newStatus,
        'status_comment':
            newStatus == 'Требует доработки' ? cleanedComment : null,
      };

      //  Обновляем в базе
      await _client
          .from('application')
          .update(updateData)
          .eq('application_id', applicationId);

      // 🔹 Обновляем локально
      final index = _applications.indexWhere(
        (app) => app.applicationId == applicationId,
      );

      if (index != -1) {
        final currentApp = _applications[index];

        final updatedApp = currentApp.copyWith(
          status: newStatus,
          statusComment:
              newStatus == 'Требует доработки' ? cleanedComment : null,
          clearStatusComment: newStatus != 'Требует доработки',
        );

        _applications[index] = updatedApp;
        notifyListeners();

        //  УВЕДОМЛЕНИЕ
        await NotificationService.showApplicationStatusNotificationIfEnabled(
          applicationId: applicationId,
          status: newStatus,
          applicationType: updatedApp.applicationType,
          comment: cleanedComment,
        );
      }
    } catch (e) {
      debugPrint('Error updating status: $e');
    }
  }
  // Поиск
  void searchApplications(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  // Фильтр
  List<Application> get filteredApplications {
    if (_searchQuery.isEmpty) return _applications;

    return _applications.where((app) {
      final name = app.residentFullName.toLowerCase();
      return name.contains(_searchQuery);
    }).toList();
  }
}