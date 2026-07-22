import 'package:flutter/material.dart';
import 'package:shopfee/screen_unit.dart';
import 'package:shopfee/Auth/views/register.dart';
import 'package:shopfee/widget/onboardingwidg.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int currentIndex = 0;
  final PageController pageController = PageController();

  final List<Map<String, dynamic>> pages = [
    {
      'txt': 'Choose and customize your\nDrinks',
      'txt2':
          'Customize your own drink exactly how\nyou like it by adding any topping you\nlike!!!',
      'image': 'assets/onboarding1.png',
      'height': ScreenUnit.height/3 ,
      'width': ScreenUnit.width /4,
    },
    {
      'txt': 'Quickly and easly',
      'txt2':
          'You can place your order quickly and\neasly without wasting time. You can also\nschedule orders via your smarthphone.',
      'image': 'assets/onboarding2.png',
      'height': ScreenUnit.height/3,
      'width': ScreenUnit.width /4,
    },
    {
      'txt': 'Get and Redeem Voucher',
      'txt2':
          'Exciting prizes await you! Redeem yours\nby collecting all the points after purchase\nin the app!',
      'image': 'assets/onboarding3.png',
      'height': ScreenUnit.height /4,
      'width': ScreenUnit.width/4 ,
    },
  ];

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Register()),
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffFEFEFE),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25, vertical: 25),
        child: Stack(
          children: [
            // الـ PageView
            PageView(
              controller: pageController,
              onPageChanged: (index) => setState(() => currentIndex = index),
              children: pages
                  .map(
                    (p) => Onbordingwidg(
                      txt: p['txt'],
                      txt2: p['txt2'],
                      image: p['image'],
                      height: p['height'],
                      width: p['width'],
                    ),
                  )
                  .toList(),
            ),

            // زرار Skip
            Positioned(
              top: ScreenUnit.height / 40,
              right: 0,
              child: TextButton(
                onPressed: _goToLogin,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF3C3C3C),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: ScreenUnit.height * 0.08,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Dots Indicator
                  SmoothPageIndicator(
                    controller: pageController,
                    count: 3,
                    effect: ExpandingDotsEffect(
                      dotWidth: 12,
                      dotHeight: 12,
                      dotColor: Color(0xFFCACACA),
                      activeDotColor: Color(0xFF5D4037),
                    ),
                  ),

                  // زرار Next / Login
                  GestureDetector(
                    onTap: () {
                      if (currentIndex == 2) {
                        _goToLogin();
                      } else {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeIn,
                        );
                      }
                    },
                    child: Container(
                      height: 50,
                      width: 175,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5D4037),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentIndex == 2 ? 'Login/Register' : 'NEXT',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
