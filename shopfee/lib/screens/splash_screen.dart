// splash_screen.dart
import 'package:flutter/material.dart';
import 'package:shopfee/widget/drip_clipper.dart';
import 'package:shopfee/widget/splash_content.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _dripAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _dripAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    Future.delayed(const Duration(seconds: 2), () {
      _controller.forward().whenComplete(() {
      Navigator.pushReplacementNamed(context, '/onboarding');
      });
    });
    }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const SplashContent(),
          AnimatedBuilder(
            animation: _dripAnimation,
            builder: (context, child) {
              return ClipPath(
                clipper: DripClipper(_dripAnimation.value),
                child: Container(color: const Color(0xFF5D4037)),
              );
            },
          ),
        ],
      ),
    );
  }
}