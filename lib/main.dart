import 'package:flutter/material.dart';
import 'package:dorm/presentation/viewmodel/auth_viewmodel.dart';
import 'package:dorm/presentation/pages/navigation/main_navigation_page.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'presentation/pages/auth/auth_page.dart';
import 'utils/supabase_config.dart';
import 'package:dorm/presentation/viewmodel/applications_view_model.dart';
import 'presentation/pages/navigation/commandant_navigation_page.dart';
import 'package:dorm/presentation/pages/navigation/admin_navigation_page.dart';
import 'package:dorm/presentation/viewmodel/residents_viewmodel.dart';
import 'package:dorm/presentation/viewmodel/services_viewmodel.dart';
import 'package:dorm/presentation/pages/navigation/floor_head_navigation_page.dart';
import 'package:dorm/presentation/viewmodel/news_viewmodel.dart';
import 'package:dorm/presentation/viewmodel/create_news_viewmodel.dart';
import 'services/notification_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:dorm/presentation/viewmodel/comments_view_model.dart';
import 'package:dorm/presentation/pages/onboarding/onboarding_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  await initSupabase();

  await NotificationService.init();
  await NotificationService.requestPermissions();
  await initializeDateFormatting('ru_RU', null);

  final supabase = Supabase.instance.client;
  final initialSession = supabase.auth.currentSession;

  runApp(MyApp(initialSession: initialSession));
}

class MyApp extends StatelessWidget {
  final Session? initialSession;

  const MyApp({super.key, this.initialSession});

  Future<bool> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_seen') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(create: (_) => ApplicationsViewModel()),
        ChangeNotifierProvider(create: (_) => ResidentsViewModel()),
        ChangeNotifierProvider(create: (_) => ServicesViewModel()),
        ChangeNotifierProvider(create: (_) => NewsViewModel()),
        ChangeNotifierProvider(create: (_) => CreateNewsViewModel()),
        ChangeNotifierProvider(create: (_) => CommentsViewModel()),
      ],
      child: MaterialApp(
        title: 'Dorm Residents',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: FutureBuilder<bool>(
          future: _checkOnboarding(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final seen = snapshot.data!;

            if (!seen) {
              return const OnboardingPage();
            }

            return initialSession != null
                ? const AuthWrapper()
                : const AuthPage();
          },
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);

    if (session == null) {
      return const AuthPage();
    }

    return FutureBuilder(
      future: _loadUserData(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Ошибка загрузки данных: ${snapshot.error}'),
            ),
          );
        }

        return _determineHomePage(userViewModel);
      },
    );
  }

  Future<void> _loadUserData(BuildContext context) async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);

    try {
      final result = await authViewModel.signIn();

      if (result != null) {
        userViewModel.setUserData(
          residentId: int.parse(result['residentId'].toString()),
          fullName: result['userData']['full_name'] ?? '',
          roomNumber: result['userData']['room_number'] ?? '',
          phone: result['userData']['phone'] ?? '',
          faculty: result['userData']['faculty'] ?? '',
          permissions: result['userData']['permissions'] ?? 'user',
        );
      }
    } catch (e) {
      debugPrint('Ошибка загрузки данных пользователя: $e');
      throw Exception('Не удалось загрузить данные пользователя');
    }
  }

  Widget _determineHomePage(UserViewModel userViewModel) {
    final permissions = userViewModel.permissions?.toLowerCase() ?? 'resident';

    if (permissions == 'commandant') {
      return const CommandantNavigationPage();
    } else if (permissions == 'admin') {
      return const AdminNavigationPage();
    } else if (permissions == 'floor_head') {
      return const FloorHeadNavigationPage();
    } else {
      return const MainNavigationPage();
    }
  }
}