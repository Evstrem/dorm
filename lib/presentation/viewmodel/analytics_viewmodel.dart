import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AnalyticsViewModel extends ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;

  DateTime? startDate;
  DateTime? endDate;

  String sortType = 'count';

  /// KPI
  int totalApplications = 0;
  int pendingApplications = 0;
  int totalBookings = 0;
  String topService = '-';

  int totalNews = 0;
  int totalComments = 0;
  double averageCommentsPerNews = 0;
  String mostActiveFloorLabel = '-';

  /// Аналитика
  Map<String, int> applicationsByStatus = {};
  Map<String, int> applicationsByType = {};
  Map<String, int> bookingsByService = {};
  Map<int, int> newsByFloor = {};

  Map<String, int> activityByDay = {
    'Пн': 0,
    'Вт': 0,
    'Ср': 0,
    'Чт': 0,
    'Пт': 0,
    'Сб': 0,
    'Вс': 0,
  };

  List<Map<String, dynamic>> bookingsList = [];

  void setStartDate(DateTime date) {
    startDate = date;
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    endDate = date;
    notifyListeners();
  }

  void setSort(String type) {
    sortType = type;
    _sortServices();
    notifyListeners();
  }

  void _sortServices() {
    final entries = bookingsByService.entries.toList();

    if (sortType == 'count') {
      entries.sort((a, b) => b.value.compareTo(a.value));
    } else {
      entries.sort((a, b) => a.key.compareTo(b.key));
    }

    bookingsByService = Map.fromEntries(entries);
  }

  void _resetAnalytics() {
    totalApplications = 0;
    pendingApplications = 0;
    totalBookings = 0;
    topService = '-';

    totalNews = 0;
    totalComments = 0;
    averageCommentsPerNews = 0;
    mostActiveFloorLabel = '-';

    applicationsByStatus.clear();
    applicationsByType.clear();
    bookingsByService.clear();
    bookingsList.clear();
    newsByFloor.clear();

    activityByDay = {
      'Пн': 0,
      'Вт': 0,
      'Ср': 0,
      'Чт': 0,
      'Пт': 0,
      'Сб': 0,
      'Вс': 0,
    };
  }

  String _weekdayLabel(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return 'Пн';
      case DateTime.tuesday:
        return 'Вт';
      case DateTime.wednesday:
        return 'Ср';
      case DateTime.thursday:
        return 'Чт';
      case DateTime.friday:
        return 'Пт';
      case DateTime.saturday:
        return 'Сб';
      case DateTime.sunday:
        return 'Вс';
      default:
        return '';
    }
  }

  DateTime _normalizeStart(DateTime date) {
    return DateTime(date.year, date.month, date.day, 0, 0, 0);
  }

  DateTime _normalizeEnd(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  void _increaseActivity(DateTime? date) {
    if (date == null) return;
    final label = _weekdayLabel(date);
    if (label.isEmpty) return;

    activityByDay[label] = (activityByDay[label] ?? 0) + 1;
  }

  String _floorLabel(int floor) {
    if (floor == 0) return 'Все этажи';
    return 'Этаж $floor';
  }

  Future<void> fetchAnalytics() async {
    loading = true;
    notifyListeners();

    _resetAnalytics();

    try {
      final start = _normalizeStart(startDate ?? DateTime(2023, 1, 1));
      final end = _normalizeEnd(endDate ?? DateTime.now());

      /// ======================
      /// ЗАЯВКИ
      /// ======================
      final applications = await supabase
          .from('application')
          .select('status, application_type, application_date')
          .gte('application_date', start.toIso8601String())
          .lte('application_date', end.toIso8601String());

      totalApplications = applications.length;

      for (final row in applications) {
        final status = (row['status'] ?? 'Неизвестно').toString();
        final type = (row['application_type'] ?? 'Неизвестно').toString();

        applicationsByStatus[status] =
            (applicationsByStatus[status] ?? 0) + 1;

        applicationsByType[type] =
            (applicationsByType[type] ?? 0) + 1;

        if (status == 'На рассмотрении') {
          pendingApplications++;
        }

        _increaseActivity(
            DateTime.tryParse(row['application_date']?.toString() ?? ''));
      }

      /// ======================
      /// БРОНИРОВАНИЯ
      /// ======================
      final bookings = await supabase
          .from('booking')
          .select('booking_id, service_name, start_time')
          .gte('start_time', start.toIso8601String())
          .lte('start_time', end.toIso8601String());

      totalBookings = bookings.length;

      for (final row in bookings) {
        final service = (row['service_name'] ?? 'Неизвестно').toString();

        bookingsByService[service] =
            (bookingsByService[service] ?? 0) + 1;

        bookingsList.add(Map<String, dynamic>.from(row));

        _increaseActivity(
            DateTime.tryParse(row['start_time']?.toString() ?? ''));
      }

      if (bookingsByService.isNotEmpty) {
        final sorted = bookingsByService.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        topService = sorted.first.key;
      }

      /// ======================
      /// НОВОСТИ
      /// ======================
      final news = await supabase
          .from('news')
          .select('target_floor, created_at')
          .gte('created_at', start.toIso8601String())
          .lte('created_at', end.toIso8601String());

      totalNews = news.length;

      for (final row in news) {
        final floor = row['target_floor'] is int
            ? row['target_floor']
            : int.tryParse(row['target_floor']?.toString() ?? '') ?? 0;

        newsByFloor[floor] = (newsByFloor[floor] ?? 0) + 1;

        _increaseActivity(
            DateTime.tryParse(row['created_at']?.toString() ?? ''));
      }

      if (newsByFloor.isNotEmpty) {
        final sorted = newsByFloor.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        mostActiveFloorLabel = _floorLabel(sorted.first.key);
      }

 
      /// КОММЕНТАРИИ (
      final comments = await supabase
          .from('comment')
          .select('comment_id, created_at')
          .gte('created_at', start.toIso8601String())
          .lte('created_at', end.toIso8601String());

      totalComments = comments.length;

      for (final row in comments) {
        _increaseActivity(
            DateTime.tryParse(row['created_at']?.toString() ?? ''));
      }

      averageCommentsPerNews =
          totalNews > 0 ? totalComments / totalNews : 0;

      _sortServices();
    } catch (e) {
      debugPrint('Ошибка загрузки аналитики: $e');
      _resetAnalytics();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}