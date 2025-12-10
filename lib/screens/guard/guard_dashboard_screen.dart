import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/visitor_model.dart';
import '../../services/visitor_service.dart';
import 'register_visitor_screen.dart';
import 'scan_qr_screen.dart';
import 'todays_visitors_screen.dart';

class GuardDashboardScreen extends StatefulWidget {
  const GuardDashboardScreen({super.key});

  @override
  State<GuardDashboardScreen> createState() => _GuardDashboardScreenState();
}

class _GuardDashboardScreenState extends State<GuardDashboardScreen> {
  final _visitorService = VisitorService();
  final _supabase = Supabase.instance.client;
  List<VisitorModel> _todaysVisitors = [];
  bool _isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTodaysVisitors();
  }

  Future<void> _loadTodaysVisitors() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      var buildingId = prefs.getString('building_id');
      final userId = prefs.getString('user_id');

      // If building_id is not in SharedPreferences, fetch it from user record
      if (buildingId == null && userId != null) {
        try {
          final userResponse = await _supabase
              .from('users')
              .select('building_id')
              .eq('id', userId)
              .single();
          
          buildingId = userResponse['building_id'] as String?;
          
          // Save it to SharedPreferences for future use
          if (buildingId != null) {
            await prefs.setString('building_id', buildingId!);
          }
        } catch (e) {
          print('Error fetching building_id from user: $e');
        }
      }

      if (buildingId != null) {
        final visitors = await _visitorService.getTodaysVisitors(buildingId);
        setState(() {
          _todaysVisitors = visitors;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _HomeTab(
        todaysVisitors: _todaysVisitors,
        isLoading: _isLoading,
        onRefresh: _loadTodaysVisitors,
      ),
      const TodaysVisitorsScreen(),
      const RegisterVisitorScreen(),
      const ScanQRScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guard Dashboard'),
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Visitors',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_add),
            label: 'Register',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan QR',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final List<VisitorModel> todaysVisitors;
  final bool isLoading;
  final VoidCallback onRefresh;

  const _HomeTab({
    required this.todaysVisitors,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Overview',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.people, size: 40, color: Colors.blue),
                          const SizedBox(height: 8),
                          Text(
                            '${todaysVisitors.length}',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const Text('Total Visitors'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 40, color: Colors.green),
                          const SizedBox(height: 8),
                          Text(
                            '${todaysVisitors.where((v) => v.status == VisitorStatus.checkedIn).length}',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const Text('Checked In'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to register visitor
                    },
                    icon: const Icon(Icons.person_add),
                    label: const Text('Register Visitor'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to scan QR
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan QR'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

