import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  Stripe.publishableKey = 'pk_test_51TYO6CDLXXSQmOcf7v3x12tFyddfTPM7h6TsZbxGvgjD5RKKpKYuu7CtnxdYYtrQu8W8ZD6sY8xK1eDzO5XINIR400FRMYuEqq';
  await Stripe.instance.applySettings();

  runApp(const FluffUpApp());
}

class FluffUpApp extends StatelessWidget {
  const FluffUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FluffUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFF5A623)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}