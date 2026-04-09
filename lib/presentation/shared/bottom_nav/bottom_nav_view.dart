import 'package:flutter/material.dart';

class BottomNavView extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavView({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed, 

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Профиль',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.book),
          label: 'Броннирования',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.description),
          label: 'Заявления',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.newspaper),
          label: 'Новости',
        ),
      ],
    );
  }
}
