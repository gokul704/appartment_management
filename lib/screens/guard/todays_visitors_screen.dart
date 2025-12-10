import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/visitor_model.dart';
import '../../services/visitor_service.dart';

class TodaysVisitorsScreen extends StatefulWidget {
  const TodaysVisitorsScreen({super.key});

  @override
  State<TodaysVisitorsScreen> createState() => _TodaysVisitorsScreenState();
}

class _TodaysVisitorsScreenState extends State<TodaysVisitorsScreen> {
  final _visitorService = VisitorService();
  List<VisitorModel> _visitors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  Future<void> _loadVisitors() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final buildingId = prefs.getString('building_id');
      if (buildingId != null) {
        final visitors = await _visitorService.getTodaysVisitors(buildingId);
        setState(() {
          _visitors = visitors;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkIn(VisitorModel visitor) async {
    try {
      await _visitorService.checkInVisitor(visitor.id);
      _loadVisitors();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visitor checked in')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to check in: $e')),
        );
      }
    }
  }

  Future<void> _checkOut(VisitorModel visitor) async {
    try {
      await _visitorService.checkOutVisitor(visitor.id);
      _loadVisitors();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visitor checked out')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to check out: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today\'s Visitors'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitors,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _visitors.isEmpty
              ? const Center(
                  child: Text('No visitors today'),
                )
              : RefreshIndicator(
                  onRefresh: _loadVisitors,
                  child: ListView.builder(
                    itemCount: _visitors.length,
                    itemBuilder: (context, index) {
                      final visitor = _visitors[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: visitor.photoUrl != null
                              ? CircleAvatar(
                                  backgroundImage:
                                      NetworkImage(visitor.photoUrl!),
                                )
                              : const CircleAvatar(
                                  child: Icon(Icons.person),
                                ),
                          title: Text(visitor.visitorName),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Apartment: ${visitor.apartmentNumber}'),
                              Text('Status: ${visitor.status.name}'),
                              if (visitor.checkInTime != null)
                                Text('Check-in: ${visitor.checkInTime}'),
                            ],
                          ),
                          trailing: visitor.status == VisitorStatus.approved
                              ? IconButton(
                                  icon: const Icon(Icons.login, color: Colors.green),
                                  onPressed: () => _checkIn(visitor),
                                )
                              : visitor.status == VisitorStatus.checkedIn
                                  ? IconButton(
                                      icon: const Icon(Icons.logout, color: Colors.orange),
                                      onPressed: () => _checkOut(visitor),
                                    )
                                  : _getStatusIcon(visitor.status),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget? _getStatusIcon(VisitorStatus status) {
    switch (status) {
      case VisitorStatus.pending:
        return const Icon(Icons.pending, color: Colors.orange);
      case VisitorStatus.rejected:
        return const Icon(Icons.cancel, color: Colors.red);
      case VisitorStatus.checkedOut:
        return const Icon(Icons.check_circle, color: Colors.grey);
      default:
        return null;
    }
  }
}

