import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/fcm_token_service.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'change_password_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _fcmTokenService = FCMTokenService();

  @override
  void initState() {
    super.initState();
    _initializeAndCheckAuth();
  }

  Future<void> _initializeAndCheckAuth() async {
    // Initialize FCM token service (non-blocking)
    _fcmTokenService.initializeAndStoreToken().catchError((e) {
      print('FCM initialization error: $e');
    });
    
    // Set up token refresh listener
    _fcmTokenService.listenForTokenRefresh();

    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    final isPasswordChanged = prefs.getBool('is_password_changed') ?? false;

    if (userId != null) {
      // Ensure FCM token is stored for logged-in user
      _fcmTokenService.ensureTokenStoredForUser(userId).catchError((e) {
        print('FCM token storage error: $e');
      });
      if (!isPasswordChanged) {
        // Navigate to change password screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const ChangePasswordScreen(),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      }
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'Apartment Management',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

