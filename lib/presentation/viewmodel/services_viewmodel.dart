import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dorm/data/models/service.dart';

class ServicesViewModel extends ChangeNotifier {
  final SupabaseClient _client = Supabase.instance.client;
  List<Service> _services = [];
  List<Service> get services => _services;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _error;

  Future<void> fetchServices() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _client
          .from('service')
          .select('''
            service_name, 
            working_hours, 
            booking_duration, 
            capacity, 
            location
          ''')
          .order('service_name', ascending: true);

      _services = (response as List)
          .map((data) => Service.fromJson(data))
          .toList();
    } on PostgrestException catch (e) {
      _error = 'Ошибка загрузки услуг: ${e.message}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addService(Service service) async {
    try {
      await _client.from('service').insert(service.toJson());
      await fetchServices();
    } catch (e) {
      debugPrint('Ошибка добавления услуги: $e');
      rethrow;
    }
  }

  Future<void> updateService(Service service) async {
    try {
      await _client
          .from('service')
          .update(service.toJson())
          .eq('service_name', service.serviceName);
      await fetchServices();
    } catch (e) {
      debugPrint('Ошибка обновления услуги: $e');
      rethrow;
    }
  }

    Future<void> deleteService(String serviceName) async {
    try {
      await _client
          .from('service')
          .delete()
           .eq('service_name', serviceName);
      await fetchServices();
    } catch (e) {
      debugPrint('Ошибка удаления услуги: $e');
      rethrow;
    }
  }
}