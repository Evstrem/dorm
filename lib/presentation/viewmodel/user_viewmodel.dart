import 'package:flutter/material.dart'; 
import 'package:dorm/data/models/user.dart' as my_models;
import 'package:supabase_flutter/supabase_flutter.dart';

class UserViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  int? _residentId;
  String? _fullName;
  String? _roomNumber;
  String? _phone;
  String? _faculty;
  String? _permissions;
  
  my_models.User? _currentUser;

  /// Alias для userId 
  int? get userId => _residentId;

  int? get residentId => _residentId;
  String? get fullName => _fullName;
  String? get roomNumber => _roomNumber;
  String? get phone => _phone;
  String? get faculty => _faculty;
  String? get permissions => _permissions;
  my_models.User? get currentUser => _currentUser;

  bool get isAdmin => _permissions == 'admin';
  bool get isFloorHead => _permissions == 'floor_head';
  bool get isCommandant => _permissions == 'commandant';

  /// Вычисляем этаж по roomNumber
  int? get floor {
    if (_roomNumber == null) return null;
    final room = int.tryParse(_roomNumber!);
    if (room == null) return null;
    return room ~/ 100;
  }

  Future<String> getAuthorLabel(int authorId) async {
  try {
    // Если автор — текущий пользователь
    if (authorId == _residentId) {
      if (isFloorHead) return 'Староста ${floor ?? "?"} этажа';
      if (isCommandant) return 'Комендант';
      if (isAdmin) return 'Администратор';
      return _fullName ?? "Я";
    }

    // Получаем роль и имя из таблицы user
    final userResponse = await _supabase
        .from('user')
        .select('username, permissions')
        .eq('resident_id', authorId)
        .single();

    final role = userResponse['permissions'] as String?;
    final name = userResponse['username'] as String? ?? 'Жилец #$authorId';

    // Если роль floor_head, получаем этаж из таблицы resident
    int? authorFloor;
    if (role == 'floor_head') {
      final residentResponse = await _supabase
          .from('resident')
          .select('room_number')
          .eq('resident_id', authorId)
          .single();

      final roomValue = residentResponse['room_number'];
      int? roomNum;

      if (roomValue != null) {
        if (roomValue is int) {
          roomNum = roomValue;
        } else if (roomValue is String) {
          roomNum = int.tryParse(roomValue);
        }
      }
      authorFloor = roomNum != null ? roomNum ~/ 100 : null;
    }

    if (role == 'floor_head') return 'Староста ${authorFloor ?? "?"} этажа';
    if (role == 'commandant') return 'Комендант';
    if (role == 'admin') return 'Администратор';

    // Если роль обычный жилец
    return name;
  } catch (e) {
    debugPrint('Error getting author label: $e');
    return 'Жилец #$authorId';
  }
}

  /// Получение пользователя по ID проживающего
  Future<my_models.User?> getUserByResidentId(int residentId) async {
    try {
      final response = await _supabase
          .from('user')
          .select()
          .eq('resident_id', residentId)
          .single();
      
      _currentUser = my_models.User.fromJson(response);
      notifyListeners();
      return _currentUser;
    } catch (e) {
      debugPrint('Error getting user by residentId: $e');
      return null;
    }
  }

  Future<bool> createUser({
    required int residentId,
    required String username,
    required String password,
    required String permissions,
  }) async {
    try {
      final response = await _supabase
          .from('user')
          .insert({
            'resident_id': residentId,
            'username': username,
            'password': password,
            'permissions': permissions,
          })
          .select()
          .single();

      _currentUser = my_models.User.fromJson(response);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error creating user: $e');
      return false;
    }
  }

  Future<bool> updateUser({
    required int residentId,
    String? newPassword,
    required String newPermissions,
  }) async {
    try {
      final updateData = {
        'permissions': newPermissions,
        if (newPassword != null) 'password': newPassword,
      };

      final response = await _supabase
          .from('user')
          .update(updateData)
          .eq('resident_id', residentId)
          .select()
          .single();

      _currentUser = my_models.User.fromJson(response);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating user: $e');
      return false;
    }
  }

  void setUserData({
    required int residentId,
    required String fullName,
    required String roomNumber,
    required String phone,
    required String faculty,
    required String permissions,
  }) {
    _residentId = residentId;
    _fullName = fullName;
    _roomNumber = roomNumber;
    _phone = phone;
    _faculty = faculty;
    _permissions = permissions;
    notifyListeners();
  }

  void clear() {
    _residentId = null;
    _fullName = null;
    _roomNumber = null;
    _phone = null;
    _faculty = null;
    _permissions = null;
    _currentUser = null;
    notifyListeners();
  }
}
