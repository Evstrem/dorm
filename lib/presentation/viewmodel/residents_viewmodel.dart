
// presentation/viewmodel/residents_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dorm/data/models/resident.dart';

class ResidentsViewModel extends ChangeNotifier {
  final SupabaseClient _client = Supabase.instance.client;
  List<Resident> _residents = [];
  List<Resident> get residents => _residents;
  List<Resident> _filteredResidents = [];
  List<Resident> get filteredResidents => _filteredResidents;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String _searchQuery = '';

  Future<void> fetchResidents() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _client
          .from('resident')
          .select()
          .order('full_name', ascending: true);

      _residents = (response as List)
          .map((data) => Resident.fromJson(data))
          .toList();
      _filteredResidents = List.from(_residents);
    } catch (e) {
      debugPrint('Ошибка загрузки проживающих: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchResidents(String query) {
    _searchQuery = query.trim().toLowerCase();
    _filteredResidents = _residents.where((resident) {
      final name = resident.fullName.toLowerCase();
      return name.contains(_searchQuery);
    }).toList();
    notifyListeners();
  }

  Future<void> addResident(Resident resident) async {
    try {
      await _client.from('resident').insert(resident.toJson());
      await fetchResidents();
    } catch (e) {
      debugPrint('Ошибка добавления проживающего: $e');
    }
  }

  Future<void> updateResident(Resident resident) async {
    try {
      await _client
          .from('resident')
          .update(resident.toJson())
          .eq('resident_id', resident.residentId);
      await fetchResidents();
    } catch (e) {
      debugPrint('Ошибка обновления проживающего: $e');
    }
  }

  Future<void> deleteResident(int residentId) async {
    try {
      await _client.from('resident').delete().eq('resident_id', residentId);
      await fetchResidents();
    } catch (e) {
      debugPrint('Ошибка удаления проживающего: $e');
    }
  }
}