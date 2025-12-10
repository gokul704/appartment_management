import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/visitor_service.dart';
import '../../services/notification_service.dart';

class RegisterVisitorScreen extends StatefulWidget {
  const RegisterVisitorScreen({super.key});

  @override
  State<RegisterVisitorScreen> createState() => _RegisterVisitorScreenState();
}

class _RegisterVisitorScreenState extends State<RegisterVisitorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _purposeController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _vehicleController = TextEditingController();
  final _notesController = TextEditingController();
  final _visitorService = VisitorService();
  final _notificationService = NotificationService();
  final _imagePicker = ImagePicker();
  final _supabase = Supabase.instance.client;
  String? _photoUrl;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _purposeController.dispose();
    _apartmentController.dispose();
    _vehicleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _imagePicker.pickImage(source: ImageSource.camera);
    if (image != null) {
      // TODO: Upload image to Firebase Storage and get URL
      setState(() {
        _photoUrl = image.path; // Temporary, should be URL
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      var buildingId = prefs.getString('building_id');
      final guardId = prefs.getString('user_id');

      // If building_id is not in SharedPreferences, fetch it from user record
      if (buildingId == null && guardId != null) {
        try {
          final userResponse = await _supabase
              .from('users')
              .select('building_id')
              .eq('id', guardId)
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

      if (buildingId == null) {
        throw Exception('Building ID not found. Please contact admin to assign you to a building.');
      }

      // Get resident ID from apartment number using Supabase function
      final apartmentNumber = _apartmentController.text.trim();
      final residentResponse = await _supabase.rpc(
        'get_resident_id_by_apartment',
        params: {
          'p_building_id': buildingId,
          'p_apartment_number': apartmentNumber,
        },
      );
      
      final residentId = residentResponse as String?;
      if (residentId == null) {
        throw Exception('No resident found for apartment $apartmentNumber');
      }

      final visitor = await _visitorService.createVisitor(
        buildingId: buildingId,
        apartmentNumber: _apartmentController.text.trim(),
        residentId: residentId,
        guardId: guardId,
        visitorName: _nameController.text.trim(),
        visitorPhone: _phoneController.text.trim(),
        visitorEmail: _emailController.text.trim(),
        purpose: _purposeController.text.trim(),
        photoUrl: _photoUrl,
        vehicleNumber: _vehicleController.text.trim(),
        notes: _notesController.text.trim(),
      );

      // Send notification to resident
      try {
        await _notificationService.notifyResidentAboutVisitor(
          residentId,
          visitor,
        );
        print('Notification sent to resident: $residentId');
      } catch (e) {
        print('Failed to send notification to resident: $e');
        // Don't fail visitor creation if notification fails
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Visitor registered successfully'),
          backgroundColor: Colors.green,
        ),
      );

      // Clear form
      _formKey.currentState!.reset();
      setState(() => _photoUrl = null);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to register visitor: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Visitor'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _photoUrl != null
                      ? Image.network(_photoUrl!, fit: BoxFit.cover)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.camera_alt, size: 50),
                            const SizedBox(height: 8),
                            const Text('Tap to add photo'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Visitor Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter visitor name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _apartmentController,
                decoration: const InputDecoration(
                  labelText: 'Apartment Number *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter apartment number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purposeController,
                decoration: const InputDecoration(
                  labelText: 'Purpose of Visit',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vehicleController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Register Visitor'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

