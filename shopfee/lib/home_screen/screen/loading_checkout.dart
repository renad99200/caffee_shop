import 'package:flutter/material.dart';
import 'transaction_success.dart';

class LoadingCheckout extends StatefulWidget {
  const LoadingCheckout({super.key});

  @override
  State<LoadingCheckout> createState() => _LoadingCheckoutState();
}

class _LoadingCheckoutState extends State<LoadingCheckout> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TransactionSuccess()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/loading.png",
          width: 110,
          height: 108,
        ),
      ),
    );
  }
}
