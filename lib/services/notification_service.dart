import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  static const String _bookingChannelId = 'booking_channel';
  static const String _bookingChannelName = 'Booking reminders';
  static const String _bookingChannelDescription =
      'Напоминания о бронированиях';

  static const String _newsChannelId = 'news_channel';
  static const String _newsChannelName = 'News notifications';
  static const String _newsChannelDescription = 'Уведомления о новых новостях';

  static const String _applicationChannelId = 'application_channel';
  static const String _applicationChannelName = 'Application notifications';
  static const String _applicationChannelDescription =
      'Уведомления об изменении статуса заявлений';

  static const String _testChannelId = 'test_channel';
  static const String _testChannelName = 'Test notifications';
  static const String _testChannelDescription = 'Тестовые уведомления';

  static Future<void> init() async {
    if (_isInitialized) return;

    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Helsinki'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const windowsSettings = WindowsInitializationSettings(
      appName: 'Dorm App',
      appUserModelId: 'com.example.dorm',
      guid: '123e4567-e89b-12d3-a456-426614174000',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      windows: windowsSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createAndroidChannels();

    _isInitialized = true;
  }

  static Future<void> requestPermissions() async {
    final androidImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final iosImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    final macOsImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>();

    await androidImplementation?.requestNotificationsPermission();

    await iosImplementation?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    await macOsImplementation?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> _createAndroidChannels() async {
    final androidImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation == null) return;

    const bookingChannel = AndroidNotificationChannel(
      _bookingChannelId,
      _bookingChannelName,
      description: _bookingChannelDescription,
      importance: Importance.high,
    );

    const newsChannel = AndroidNotificationChannel(
      _newsChannelId,
      _newsChannelName,
      description: _newsChannelDescription,
      importance: Importance.high,
    );

    const applicationChannel = AndroidNotificationChannel(
      _applicationChannelId,
      _applicationChannelName,
      description: _applicationChannelDescription,
      importance: Importance.high,
    );

    const testChannel = AndroidNotificationChannel(
      _testChannelId,
      _testChannelName,
      description: _testChannelDescription,
      importance: Importance.high,
    );

    await androidImplementation.createNotificationChannel(bookingChannel);
    await androidImplementation.createNotificationChannel(newsChannel);
    await androidImplementation.createNotificationChannel(applicationChannel);
    await androidImplementation.createNotificationChannel(testChannel);
  }

  static void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      // Здесь при необходимости можно добавить навигацию:
      // например открыть экран заявлений, новостей или бронирований
    }
  }

  static NotificationDetails _bookingNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _bookingChannelId,
        _bookingChannelName,
        channelDescription: _bookingChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
  }

  static NotificationDetails _newsNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _newsChannelId,
        _newsChannelName,
        channelDescription: _newsChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
  }

  static NotificationDetails _applicationNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _applicationChannelId,
        _applicationChannelName,
        channelDescription: _applicationChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
  }

  static NotificationDetails _testNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _testChannelId,
        _testChannelName,
        channelDescription: _testChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
  }

  static Future<void> scheduleBookingReminder({
    required int bookingId,
    required DateTime bookingTime,
    int minutesBefore = 60,
    String? title,
    String? body,
  }) async {
    if (minutesBefore <= 0) return;

    final reminderTime = bookingTime.subtract(
      Duration(minutes: minutesBefore),
    );

    final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (scheduledDate.isBefore(now)) return;

    final notificationTitle = title ?? 'Напоминание о бронировании';
    final notificationBody = body ??
        'Ваше бронирование начнётся через '
            '$minutesBefore ${_minutesWord(minutesBefore)}';

    await _plugin.zonedSchedule(
      bookingId,
      notificationTitle,
      notificationBody,
      scheduledDate,
      _bookingNotificationDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'booking_$bookingId',
      matchDateTimeComponents: null,
    );
  }

  static Future<void> scheduleBookingReminderFromSettings({
    required int bookingId,
    required DateTime bookingTime,
    required String serviceName,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final bookingNotificationsEnabled =
        prefs.getBool('booking_notifications_enabled') ?? true;

    final reminderMinutes =
        prefs.getInt('booking_reminder_minutes') ?? 30;

    if (!bookingNotificationsEnabled) return;
    if (reminderMinutes <= 0) return;

    await scheduleBookingReminder(
      bookingId: bookingId,
      bookingTime: bookingTime,
      minutesBefore: reminderMinutes,
      title: 'Напоминание о бронировании',
      body: 'Через $reminderMinutes ${_minutesWord(reminderMinutes)} '
          'у вас бронирование: $serviceName',
    );
  }

  static Future<void> showNewsNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _plugin.show(
      id,
      title,
      body,
      _newsNotificationDetails(),
      payload: payload,
    );
  }

  static Future<void> showNewsNotificationIfEnabled({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final newsNotificationsEnabled =
        prefs.getBool('news_notifications_enabled') ?? false;

    if (!newsNotificationsEnabled) return;

    await showNewsNotification(
      id: id,
      title: title,
      body: body,
      payload: payload,
    );
  }

  static Future<void> showApplicationStatusNotification({
    required int applicationId,
    required String status,
    String? applicationType,
    String? comment,
  }) async {
    final title = _buildApplicationTitle(status);

    final body = _buildApplicationBody(
      status: status,
      applicationType: applicationType,
      comment: comment,
    );

    await _plugin.show(
      200000 + applicationId,
      title,
      body,
      _applicationNotificationDetails(),
      payload: 'application_$applicationId',
    );
  }

  static Future<void> showApplicationStatusNotificationIfEnabled({
    required int applicationId,
    required String status,
    String? applicationType,
    String? comment,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final applicationNotificationsEnabled =
        prefs.getBool('application_notifications_enabled') ?? true;

    if (!applicationNotificationsEnabled) return;

    await showApplicationStatusNotification(
      applicationId: applicationId,
      status: status,
      applicationType: applicationType,
      comment: comment,
    );
  }

  static String _buildApplicationTitle(String status) {
    switch (status) {
      case 'На рассмотрении':
        return 'Заявление отправлено';
      case 'Проверяется':
        return 'Заявление проверяется';
      case 'Принято':
        return 'Заявление принято';
      case 'Требует доработки':
        return 'Заявление требует доработки';
      default:
        return 'Обновление по заявлению';
    }
  }

  static String _buildApplicationBody({
    required String status,
    String? applicationType,
    String? comment,
  }) {
    final typePart = (applicationType != null && applicationType.trim().isNotEmpty)
        ? ' ($applicationType)'
        : '';

    switch (status) {
      case 'На рассмотрении':
        return 'Ваше заявление$typePart успешно отправлено и ожидает рассмотрения.';
      case 'Проверяется':
        return 'Ваше заявление$typePart находится на проверке.';
      case 'Принято':
        return 'Ваше заявление$typePart было одобрено.';
      case 'Требует доработки':
        if (comment != null && comment.trim().isNotEmpty) {
          return 'Ваше заявление$typePart требует доработки. Комментарий: ${comment.trim()}';
        }
        return 'Ваше заявление$typePart требует доработки.';
      default:
        return 'Статус вашего заявления$typePart изменён: $status.';
    }
  }

  static Future<void> showTestNotification() async {
    await _plugin.show(
      999,
      'Тестовое уведомление',
      'Если вы видите это сообщение — уведомления работают.',
      _testNotificationDetails(),
      payload: 'test_notification',
    );
  }

  static Future<void> cancelBookingReminder(int bookingId) async {
    await _plugin.cancel(bookingId);
  }

  static Future<void> cancelApplicationNotification(int applicationId) async {
    await _plugin.cancel(200000 + applicationId);
  }

  static Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  static String _minutesWord(int minutes) {
    if (minutes % 10 == 1 && minutes % 100 != 11) {
      return 'минуту';
    }
    if ([2, 3, 4].contains(minutes % 10) &&
        ![12, 13, 14].contains(minutes % 100)) {
      return 'минуты';
    }
    return 'минут';
  }
}