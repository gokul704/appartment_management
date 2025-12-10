import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/visitor_model.dart';
import '../../services/visitor_service.dart';
import '../../services/notification_service.dart';

class VisitorApprovalScreen extends StatefulWidget {
  const VisitorApprovalScreen({super.key});

  @override
  State<VisitorApprovalScreen> createState() => _VisitorApprovalScreenState();
}

class _VisitorApprovalScreenState extends State<VisitorApprovalScreen> {
  final _visitorService = VisitorService();
  final _notificationService = NotificationService();
  List<VisitorModel> _pendingVisitors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingVisitors();
  }

  Future<void> _loadPendingVisitors() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      if (userId != null) {
        print('Loading pending visitors for user: $userId');
        final visitors = await _visitorService.getPendingVisitors(userId);
        print('Found ${visitors.length} pending visitors');
        setState(() {
          _pendingVisitors = visitors;
          _isLoading = false;
        });
      } else {
        print('User ID is null');
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User not logged in. Please login again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading pending visitors: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading visitors: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _approveVisitor(VisitorModel visitor) async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 16),
              Text('Approving visitor...'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }

    try {
      await _visitorService.approveVisitor(visitor.id);
      
      // Notify guard if guard_id exists
      if (visitor.guardId != null && visitor.guardId!.isNotEmpty) {
        try {
          await _notificationService.notifyGuardAboutApproval(
            visitor.guardId!,
            visitor,
            true,
          );
        } catch (e) {
          print('Failed to notify guard: $e');
          // Don't fail the approval if notification fails
        }
      }

      await _loadPendingVisitors();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visitor approved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error approving visitor: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to approve: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rejectVisitor(VisitorModel visitor) async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Visitor'),
        content: Text('Are you sure you want to reject ${visitor.visitorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 16),
              Text('Rejecting visitor...'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }

    try {
      await _visitorService.rejectVisitor(visitor.id);
      
      // Notify guard if guard_id exists
      if (visitor.guardId != null && visitor.guardId!.isNotEmpty) {
        try {
          await _notificationService.notifyGuardAboutApproval(
            visitor.guardId!,
            visitor,
            false,
          );
        } catch (e) {
          print('Failed to notify guard: $e');
          // Don't fail the rejection if notification fails
        }
      }

      await _loadPendingVisitors();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Visitor rejected'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('Error rejecting visitor: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reject: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'Not specified';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pending Approvals (${_pendingVisitors.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPendingVisitors,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPendingVisitors,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _pendingVisitors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No pending visitors',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'All visitor requests have been processed',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pendingVisitors.length,
                    itemBuilder: (context, index) {
                      final visitor = _pendingVisitors[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  visitor.photoUrl != null
                                      ? CircleAvatar(
                                          radius: 30,
                                          backgroundImage:
                                              NetworkImage(visitor.photoUrl!),
                                        )
                                      : const CircleAvatar(
                                          radius: 30,
                                          child: Icon(Icons.person),
                                        ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          visitor.visitorName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (visitor.visitorPhone != null)
                                          Text(
                                            'Phone: ${visitor.visitorPhone}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (visitor.purpose != null) ...[
                                Row(
                                  children: [
                                    const Icon(Icons.info_outline,
                                        size: 16, color: Colors.blue),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Purpose: ${visitor.purpose}',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                              if (visitor.expectedArrivalTime != null) ...[
                                Row(
                                  children: [
                                    const Icon(Icons.access_time,
                                        size: 16, color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Expected: ${_formatDateTime(visitor.expectedArrivalTime)}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                              if (visitor.vehicleNumber != null) ...[
                                Row(
                                  children: [
                                    const Icon(Icons.directions_car,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Vehicle: ${visitor.vehicleNumber}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _rejectVisitor(visitor),
                                    icon: const Icon(Icons.close, size: 20),
                                    label: const Text('Reject'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _approveVisitor(visitor),
                                    icon: const Icon(Icons.check, size: 20),
                                    label: const Text('Approve'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

