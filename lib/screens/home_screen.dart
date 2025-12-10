import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'login_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import 'resident/resident_dashboard_screen.dart';
import 'guard/guard_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserRole? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    final roleString = prefs.getString('user_role');
    if (roleString != null) {
      setState(() {
        _userRole = UserRole.values.firstWhere(
          (role) => role.name == roleString,
        );
      });
    }
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_userRole == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Widget dashboard;
    switch (_userRole!) {
      case UserRole.admin:
        dashboard = const AdminDashboardScreen();
        break;
      case UserRole.resident:
        dashboard = const ResidentDashboardScreen();
        break;
      case UserRole.guard:
        dashboard = const GuardDashboardScreen();
        break;
    }

    return dashboard;
  }
}

