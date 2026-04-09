import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/presentation/shared/bottom_nav/bottom_nav_viewmodel.dart';
import 'package:dorm/presentation/shared/bottom_nav/bottom_nav_view.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';
import '../profile/profile_page.dart';
import '../bookings/bookings_page.dart';
import '../requests/requests_page.dart';
import '../news/news_page.dart';

class FloorHeadNavigationPage extends StatelessWidget {
  const FloorHeadNavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BottomNavViewModel()),
      ],
      child: const _FloorHeadNavigationPageContent(),
    );
  }
}

class _FloorHeadNavigationPageContent extends StatelessWidget {
  const _FloorHeadNavigationPageContent();

  @override
  Widget build(BuildContext context) {
    final navViewModel = Provider.of<BottomNavViewModel>(context);
    final userViewModel = Provider.of<UserViewModel>(context);

    final pages = [
      ProfilePage(userData: userViewModel),
      BookingsPage(residentId: userViewModel.residentId!),
      RequestsPage(userData: userViewModel),
      const NewsPage(),   
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Староста этажа"),
      ),

      body: pages[navViewModel.currentIndex],

      bottomNavigationBar: BottomNavView(
        currentIndex: navViewModel.currentIndex,
        onTap: navViewModel.changeIndex,
      ),
    );
  }
}
