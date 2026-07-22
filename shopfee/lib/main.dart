import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopfee/Auth/cubit/auth_cubit.dart';
import 'package:shopfee/Auth/views/create_pin_screen.dart';
import 'package:shopfee/Auth/views/login.dart';
import 'package:shopfee/Auth/views/otp_screen.dart';
import 'package:shopfee/Auth/views/register.dart';
import 'package:shopfee/firebase_options.dart';
import 'package:shopfee/screen_unit.dart';
import 'package:shopfee/home_screen/screen/home.dart';
import 'package:shopfee/screens/onboarding.dart';
import 'package:shopfee/screens/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_screen/screen/rating_and_review.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // 🔥 Supabase (ضيفي ده)
  await Supabase.initialize(
    url: 'https://qrgasdnaenjkqciiyzdr.supabase.co',        // 👈 حطي هنا الـ URL
    anonKey: '363bce43-95ad-4ada-9a20-f02bf9b72f08', // 👈 حطي هنا الـ KEY
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
  /*  return  const MaterialApp(
      debugShowCheckedModeBanner: false,
     home: RatingAndReview(),
    );*/
    
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: Builder(
        builder: (context) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            initialRoute:
            
          _getInitialRoute(),

            routes: {
              '/': (context) => const SplashScreen(),
              '/onboarding': (context) => const Onboarding(),

              '/register': (context) => const Register(),
              '/login': (context) => const Login(),
              '/otp': (context) => const OtpScreen(phone: '',),
              '/create-pin': (context) => const CreatePinScreen(),
              '/home': (context) => const Home(),
            },

            builder: (context, child) {
              ScreenUnit.initial(context);
              return child!;
            },
          );
        },
      ),
    );
  }
  String _getInitialRoute() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return '/'; // SplashScreen
    } else {
      return '/home'; // User logged in
    }
  }
}