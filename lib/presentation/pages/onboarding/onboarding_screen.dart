import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/auth_page.dart';
import 'onboarding_model.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {

  final PageController controller = PageController();
  int currentPage = 0;

  final List<OnboardingModel> pages = [
    OnboardingModel(
      title: "Добро пожаловать",
      description: "Приложение для управления общежитием",
      image: "assets/onboarding1.png",
    ),
    OnboardingModel(
      title: "Новости",
      description: "Читайте новости общежития и оставляйте комментарии",
      image: "assets/onboarding2.png",
    ),
    OnboardingModel(
      title: "Заявки",
      description: "Отправляйте заявки на ремонт и услуги",
      image: "assets/onboarding3.png",
    ),
  ];

  Future<void> finishOnboarding() async {

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding_complete", true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Column(
        children: [

          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: pages.length,
              onPageChanged: (index) {
                setState(() {
                  currentPage = index;
                });
              },
              itemBuilder: (context, index) {

                final page = pages[index];

                return Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Image.asset(page.image, height: 250),

                      const SizedBox(height: 30),

                      Text(
                        page.title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        page.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              pages.length,
              (index) => Container(
                margin: const EdgeInsets.all(4),
                width: currentPage == index ? 12 : 8,
                height: currentPage == index ? 12 : 8,
                decoration: BoxDecoration(
                  color: currentPage == index ? Colors.blue : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: currentPage == pages.length - 1
                  ? finishOnboarding
                  : () {
                      controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
              child: Text(
                currentPage == pages.length - 1
                    ? "Начать"
                    : "Далее",
              ),
            ),
          )
        ],
      ),
    );
  }
}