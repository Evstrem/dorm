import 'package:flutter/material.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart'; 
import 'package:dorm/presentation/viewmodel/auth_viewmodel.dart';
import 'package:dorm/presentation/pages/auth/auth_page.dart';

class UsersManagementPage extends StatelessWidget {
  const UsersManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserViewModel>(context);
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    initializeDateFormatting('ru_RU', null).then((_) {
   
    });

    final formattedDate = DateFormat('EEEE, d MMMM', 'ru_RU').format(now);
    return Scaffold(
      body: Stack(
        children: [
          
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              ),
            ),
          ),
          
  
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                
                // Приветствие
                Text(
                  '$greeting, ${user.fullName ?? 'Пользователь'}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                // Дата
                Text(
                  formattedDate,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Карточка профиля
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Аватар
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue[100],
                        child: const Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.blue,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                
                    
                      _buildUserInfoRow(Icons.phone, 'Телефон', user.phone ?? 'Не указан'),
                   
                      
                      const SizedBox(height: 20),
                      
                      // Кнопка выхода
                      ElevatedButton(
  onPressed: () async {

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    await authViewModel.signOut(); 
    

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthPage()),
      (Route<dynamic> route) => false, 
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
  ),
  child: const Text(
    'Выйти',
    style: TextStyle(
      fontSize: 16,
      color: Colors.white,
    ),
  ),
),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                
                
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 24),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getGreeting(int hour) {
    if (hour >= 5 && hour < 12) return 'Доброе утро';
    if (hour >= 12 && hour < 18) return 'Добрый день';
    if (hour >= 18 && hour < 23) return 'Добрый вечер';
    return 'Доброй ночи';
  }
}