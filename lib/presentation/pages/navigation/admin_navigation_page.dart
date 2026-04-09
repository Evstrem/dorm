import 'package:flutter/material.dart';
import '../admin/admin_profile_page.dart';
import '../admin/service_admin.dart';
import '../admin/residents_manager.dart';
import '../admin/faq_manager.dart';
import '../admin/service_restrictions_page.dart';

class AdminNavigationPage extends StatefulWidget {
  const AdminNavigationPage({super.key});

  @override
  State<AdminNavigationPage> createState() => _AdminNavigationPageState();
}

class _AdminNavigationPageState extends State<AdminNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const UsersManagementPage(),
    const ResidentsManagerPage(),
    const ServicesManagementPage(),
    const ServiceRestrictionsPage(),
    const FaqManagerPage(),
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
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Профиль',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bed),
            label: 'Проживающие',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Услуги',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.block),
            label: 'Ограничения',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.help_outline),
            label: 'FAQ',
          ),
        ],
      ),
    );
  }
}