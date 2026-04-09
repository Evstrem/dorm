// commandant_navigation_page.dart
import 'package:flutter/material.dart';
import 'package:dorm/presentation/pages/commandant/users_management_page.dart';
import 'package:dorm/presentation/pages/commandant/applications_management_page.dart';
import 'package:dorm/presentation/pages/news/news_page.dart';
import 'package:dorm/presentation/pages/commandant/analytics_page.dart'; 

class CommandantNavigationPage extends StatefulWidget {
  const CommandantNavigationPage({super.key});

  @override
  State<CommandantNavigationPage> createState() => _CommandantNavigationPageState();
}

class _CommandantNavigationPageState extends State<CommandantNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const UsersManagementPage(),
    const ApplicationsManagementPage(),
    const NewsPage(),
    const AnalyticsPage(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue, 
        unselectedItemColor: Colors.grey, 
        type: BottomNavigationBarType.fixed, 
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Профиль',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Заявления',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.newspaper),
            label: 'Новости',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Аналитика', 
          ),
        ],
      ),
    );
  }
}