import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../models/visitor_model.dart';
import '../../services/visitor_service.dart';

class ScanQRScreen extends StatefulWidget {
  const ScanQRScreen({super.key});

  @override
  State<ScanQRScreen> createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen> {
  final _visitorService = VisitorService();
  final _mobileScannerController = MobileScannerController();

  @override
  void dispose() {
    _mobileScannerController.dispose();
    super.dispose();
  }

  Future<void> _handleQRCode(String qrCode) async {
    try {
      final visitor = await _visitorService.verifyQRCode(qrCode);

      if (visitor == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid or expired QR code')),
          );
        }
        return;
      }

      if (!mounted) return;

      // Show visitor details and check-in option
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(visitor.visitorName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Apartment: ${visitor.apartmentNumber}'),
              Text('Status: ${visitor.status.name}'),
              if (visitor.purpose != null) Text('Purpose: ${visitor.purpose}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            if (visitor.status == VisitorStatus.approved)
              ElevatedButton(
                onPressed: () async {
                  await _visitorService.checkInVisitor(visitor.id);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Visitor checked in')),
                    );
                  }
                },
                child: const Text('Check In'),
              ),
            if (visitor.status == VisitorStatus.checkedIn)
              ElevatedButton(
                onPressed: () async {
                  await _visitorService.checkOutVisitor(visitor.id);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Visitor checked out')),
                    );
                  }
                },
                child: const Text('Check Out'),
              ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
      ),
      body: MobileScanner(
        controller: _mobileScannerController,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _handleQRCode(barcode.rawValue!);
              break;
            }
          }
        },
      ),
    );
  }
}

