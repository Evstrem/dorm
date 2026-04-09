import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/notification_service.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool bookingNotificationsEnabled = true;
  bool newsNotificationsEnabled = false;
  bool applicationNotificationsEnabled = true;
  int reminderMinutes = 30;

  final List<int> reminderOptions = [5, 10, 15, 30, 60, 120];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      bookingNotificationsEnabled =
          prefs.getBool('booking_notifications_enabled') ?? true;
      newsNotificationsEnabled =
          prefs.getBool('news_notifications_enabled') ?? false;
      applicationNotificationsEnabled =
          prefs.getBool('application_notifications_enabled') ?? true;
      reminderMinutes = prefs.getInt('booking_reminder_minutes') ?? 30;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      'booking_notifications_enabled',
      bookingNotificationsEnabled,
    );
    await prefs.setBool(
      'news_notifications_enabled',
      newsNotificationsEnabled,
    );
    await prefs.setBool(
      'application_notifications_enabled',
      applicationNotificationsEnabled,
    );
    await prefs.setInt(
      'booking_reminder_minutes',
      reminderMinutes,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Настройки уведомлений сохранены'),
      ),
    );
  }

  String _formatMinutes(int value) {
    if (value == 60) return 'За 1 час';
    if (value == 120) return 'За 2 часа';
    return 'За $value минут';
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBookingCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Напоминания о бронировании'),
            SwitchListTile(
              title: const Text('Включить уведомления о бронировании'),
              subtitle: const Text(
                'Получать напоминание перед началом бронирования',
              ),
              value: bookingNotificationsEnabled,
              onChanged: (value) {
                setState(() {
                  bookingNotificationsEnabled = value;
                });
              },
            ),
            const Divider(height: 1),
            ListTile(
              enabled: bookingNotificationsEnabled,
              title: const Text('Когда отправлять напоминание'),
              subtitle: Text(_formatMinutes(reminderMinutes)),
              trailing: DropdownButton<int>(
                value: reminderMinutes,
                items: reminderOptions.map((value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text(_formatMinutes(value)),
                  );
                }).toList(),
                onChanged: bookingNotificationsEnabled
                    ? (value) {
                        if (value == null) return;
                        setState(() {
                          reminderMinutes = value;
                        });
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Новости'),
            SwitchListTile(
              title: const Text('Уведомления о новых новостях'),
              subtitle: const Text(
                'Показывать уведомление при появлении новой новости',
              ),
              value: newsNotificationsEnabled,
              onChanged: (value) {
                setState(() {
                  newsNotificationsEnabled = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationsCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Заявления'),
            SwitchListTile(
              title: const Text('Уведомления об изменении статуса заявления'),
              subtitle: const Text(
                'Получать уведомление, когда заявление проверяется, принято или требует доработки',
              ),
              value: applicationNotificationsEnabled,
              onChanged: (value) {
                setState(() {
                  applicationNotificationsEnabled = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTestApplicationNotification() async {
    await NotificationService.showApplicationStatusNotification(
      applicationId: 12345,
      status: 'Требует доработки',
      applicationType: 'Ремонт',
      comment: 'Пожалуйста, уточните описание проблемы.',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Тестовое уведомление по заявлению отправлено'),
      ),
    );
  }

  Future<void> _showTestGeneralNotification() async {
    await NotificationService.showTestNotification();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Тестовое уведомление отправлено'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки уведомлений'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildBookingCard(),
            const SizedBox(height: 16),
            _buildNewsCard(),
            const SizedBox(height: 16),
            _buildApplicationsCard(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Сохранить',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _showTestGeneralNotification,
              child: const Text('Проверить обычное уведомление'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _showTestApplicationNotification,
              child: const Text('Проверить уведомление по заявлению'),
            ),
          ],
        ),
      ),
    );
  }
}