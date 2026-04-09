import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../viewmodel/auth_viewmodel.dart';
import '../../viewmodel/user_viewmodel.dart';
import '../auth/auth_page.dart';
import '../bookings/mybookings_page.dart';
import '../requests/myrequests_page.dart';
import 'faq_page.dart';
import 'notification_settings_page.dart';

class ProfilePage extends StatelessWidget {
  final UserViewModel userData;

  const ProfilePage({super.key, required this.userData});

  Future<void> _logout(BuildContext context) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final supabase = Supabase.instance.client;

    await authViewModel.signOut();
    await supabase.auth.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue,
                child: Text(
                  userData.fullName != null && userData.fullName!.isNotEmpty
                      ? userData.fullName![0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.person, 'ФИО', userData.fullName),
                      const Divider(),
                      _buildInfoRow(Icons.home, 'Комната', userData.roomNumber),
                      const Divider(),
                      _buildInfoRow(Icons.phone, 'Телефон', userData.phone),
                      const Divider(),
                      _buildInfoRow(Icons.school, 'Факультет', userData.faculty),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              _buildButton(
                context,
                icon: Icons.calendar_today,
                label: 'Мои бронирования',
                onPressed: () {
                  if (userData.residentId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Не удалось открыть бронирования'),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MyBookingsPage(residentId: userData.residentId!),
                    ),
                  );
                },
              ),

              _buildButton(
                context,
                icon: Icons.assignment,
                label: 'Мои заявления',
                onPressed: () {
                  if (userData.residentId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Не удалось открыть заявления'),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MyRequestsPage(residentId: userData.residentId!),
                    ),
                  );
                },
              ),

              _buildButton(
                context,
                icon: Icons.help_outline,
                label: 'FAQ',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FaqPage()),
                  );
                },
              ),

              _buildButton(
                context,
                icon: Icons.notifications,
                label: 'Настройки уведомлений',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationSettingsPage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              _buildLogoutButton(
                context,
                onPressed: () => _logout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? 'Не указано',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: Icon(icon, size: 20),
          label: Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor: const Color.fromARGB(255, 180, 201, 222),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }

  Widget _buildLogoutButton(
    BuildContext context, {
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.logout, size: 20),
          label: const Text(
            'Выйти из аккаунта',
            style: TextStyle(fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}