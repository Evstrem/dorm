import 'package:flutter/material.dart';
import 'package:dorm/presentation/viewmodel/auth_viewmodel.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';
import 'package:dorm/presentation/pages/navigation/main_navigation_page.dart';
import 'package:dorm/presentation/pages/navigation/commandant_navigation_page.dart';
import 'package:dorm/presentation/pages/navigation/admin_navigation_page.dart'; 
import 'package:provider/provider.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Авторизация'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Логин'),
              onChanged: (value) => authViewModel.username = value,
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(labelText: 'Пароль'),
              obscureText: true,
              onChanged: (value) => authViewModel.password = value,
            ),
            if (authViewModel.error != null) ...[
              const SizedBox(height: 10),
              Text(
                authViewModel.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: authViewModel.isLoading
                  ? null
                  : () async {
                      final result = await authViewModel.signIn();
                      if (result != null && context.mounted) {
                       
                        userViewModel.setUserData(
                          residentId: result['residentData']['resident_id'],
                          fullName: result['residentData']['full_name'] ?? '',
                          roomNumber: result['residentData']['room_number']?.toString() ?? '',
                          phone: result['residentData']['phone'] ?? '',
                          faculty: result['residentData']['faculty'] ?? '',
                          permissions: result['userData']['permissions'] ?? 'user',
                        );

                        
                        final permissions = result['userData']['permissions']
                            .toString()
                            .trim()
                            .toLowerCase();

                        if (permissions == 'commandant') {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CommandantNavigationPage(),
                            ),
                          );
                        } else if (permissions == 'admin') {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminNavigationPage(),
                            ),
                          );
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MainNavigationPage(),
                            ),
                          );
                        }
                      }
                    },
              child: authViewModel.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Войти'),
            ),
          ],
        ),
      ),
    );
  }
}