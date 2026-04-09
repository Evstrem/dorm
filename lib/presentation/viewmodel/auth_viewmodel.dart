import 'package:flutter/material.dart';
import '../../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  String _username = '';
  String _password = '';
  bool _isLoading = false;
  String? _error;

  // Геттеры
  String get username => _username;
  String get password => _password;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Сеттеры
  set username(String value) {
    _username = value;
    notifyListeners();
  }

  set password(String value) {
    _password = value;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> signIn() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Проверяем логин/пароль в таблице user
      final userResponse = await _authRepository.checkUserCredentials(
        _username,
        _password,
      );

      if (userResponse == null) {
        _error = 'Неверные учетные данные';
        return null;
      }

      // 2. Получаем данные из таблицы resident
      final residentId = userResponse['resident_id'];
      final residentResponse = await _authRepository.fetchResidentData(residentId);

      if (residentResponse == null) {
        _error = 'Данные жильца не найдены';
        return null;
      }

      return {
        'userData': userResponse,
        'residentData': residentResponse,
      };

    } catch (e) {
      _error = 'Ошибка авторизации: ${e.toString()}';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Метод для выхода из системы (Sign Out)
  Future<void> signOut() async {
    // Очищаем данные пользователя (пример)
    _username = '';
    _password = '';
    _error = null;

    notifyListeners();
  }
}