import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/visitor_model.dart';
import '../../services/visitor_service.dart';

class VisitorHistoryScreen extends StatefulWidget {
  final bool showAppBar;
  
  const VisitorHistoryScreen({
    super.key,
    this.showAppBar = true,
  });

  @override
  State<VisitorHistoryScreen> createState() => _VisitorHistoryScreenState();
}

class _VisitorHistoryScreenState extends State<VisitorHistoryScreen> {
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
      final userId = prefs.getString('user_id');
      if (userId != null) {
        final visitors = await _visitorService.getVisitorsForResident(userId);
        setState(() {
          _visitors = visitors;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  /// Public method to refresh visitors list
  Future<void> refresh() async {
    await _loadVisitors();
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildBody() {
    return _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _visitors.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No visitor history',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadVisitors,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _visitors.length,
                    itemBuilder: (context, index) {
                      final visitor = _visitors[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: visitor.photoUrl != null
                              ? CircleAvatar(
                                  radius: 30,
                                  backgroundImage:
                                      NetworkImage(visitor.photoUrl!),
                                )
                              : const CircleAvatar(
                                  radius: 30,
                                  child: Icon(Icons.person),
                                ),
                          title: Text(
                            visitor.visitorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (visitor.visitorPhone != null)
                                  Text('Phone: ${visitor.visitorPhone}'),
                                if (visitor.purpose != null)
                                  Text('Purpose: ${visitor.purpose}'),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    _getStatusIcon(visitor.status),
                                    const SizedBox(width: 4),
                                    Text(
                                      visitor.status.name.toUpperCase(),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: _getStatusColor(visitor.status),
                                      ),
                                    ),
                                  ],
                                ),
                                if (visitor.checkInTime != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check-in: ${_formatDateTime(visitor.checkInTime)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                                if (visitor.checkOutTime != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check-out: ${_formatDateTime(visitor.checkOutTime)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                                if (visitor.visitDate != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Visit Date: ${_formatDateTime(visitor.visitDate)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
  }

  @override
  Widget build(BuildContext context) {
    final body = _buildBody();
    
    if (!widget.showAppBar) {
      return body;
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Visitor History (${_visitors.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVisitors,
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _getStatusIcon(VisitorStatus status) {
    switch (status) {
      case VisitorStatus.approved:
        return const Icon(Icons.check_circle, color: Colors.green, size: 16);
      case VisitorStatus.rejected:
        return const Icon(Icons.cancel, color: Colors.red, size: 16);
      case VisitorStatus.checkedIn:
        return const Icon(Icons.login, color: Colors.blue, size: 16);
      case VisitorStatus.checkedOut:
        return const Icon(Icons.logout, color: Colors.grey, size: 16);
      default:
        return const Icon(Icons.pending, color: Colors.orange, size: 16);
    }
  }

  Color _getStatusColor(VisitorStatus status) {
    switch (status) {
      case VisitorStatus.approved:
        return Colors.green;
      case VisitorStatus.rejected:
        return Colors.red;
      case VisitorStatus.checkedIn:
        return Colors.blue;
      case VisitorStatus.checkedOut:
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }
}

