import 'package:flutter/material.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../auth/auth_page.dart';
import '../bookings/bookings_page.dart';
import '../profile/profile_page.dart';
import '../requests/requests_page.dart';
import '../../shared/bottom_nav/bottom_nav_view.dart';
import '../../shared/bottom_nav/bottom_nav_viewmodel.dart';
import 'package:dorm/presentation/pages/news/news_page.dart';

class MainNavigationPage extends StatelessWidget {
  const MainNavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BottomNavViewModel(),
      child: const _MainNavigationPageContent(),
    );
  }
}

class _MainNavigationPageContent extends StatelessWidget {
  const _MainNavigationPageContent();

  @override
  Widget build(BuildContext context) {
    final navViewModel = context.watch<BottomNavViewModel>();
    final authViewModel = context.read<AuthViewModel>();
    final userViewModel = context.watch<UserViewModel>();

    /// если данные пользователя ещё не загрузились
    if (userViewModel.residentId == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final pages = [
      ProfilePage(userData: userViewModel),
      BookingsPage(residentId: userViewModel.residentId!),
      RequestsPage(userData: userViewModel),
      const NewsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Общежитие 7'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authViewModel.signOut();

              userViewModel.clear();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const AuthPage(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: pages[navViewModel.currentIndex],

      bottomNavigationBar: BottomNavView(
        currentIndex: navViewModel.currentIndex,
        onTap: navViewModel.changeIndex,
      ),
    );
  }
}