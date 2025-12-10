import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user_model.dart';
import '../../models/building_model.dart';
import '../../services/auth_service.dart';
import '../../services/building_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final AuthService _authService = AuthService();
  final BuildingService _buildingService = BuildingService();
  final SupabaseClient _supabase = Supabase.instance.client;
  List<UserModel> _users = [];
  List<BuildingModel> _buildings = [];
  bool _isLoading = true;
  final UserRole _filterRole = UserRole.resident;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadBuildings();
  }

  Future<void> _loadBuildings() async {
    try {
      final buildings = await _buildingService.getAllBuildings();
      setState(() {
        _buildings = buildings;
      });
    } catch (e) {
      print('Error loading buildings: $e');
    }
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      // Fetch all users (admin can see all)
      final usersResponse = await _supabase
          .from('users')
          .select()
          .order('created_at', ascending: false);
      
      setState(() {
        _users = (usersResponse as List)
            .map((json) => UserModel.fromJson(json))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _users = [];
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load users: $e')),
        );
      }
    }
  }

  Future<void> _createUser() async {
    // Check if buildings exist, if not show message
    if (_buildings.isEmpty) {
      if (mounted) {
        final createBuilding = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('No Buildings Found'),
            content: const Text(
              'You need to create a building first before creating users. '
              'Would you like to create a building now?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Create Building'),
              ),
            ],
          ),
        );

        if (createBuilding == true) {
          await _createBuilding();
          return;
        }
        return;
      }
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _CreateUserDialog(buildings: _buildings),
    );

    if (result != null && mounted) {
      setState(() => _isLoading = true);
      try {
        final buildingId = result['building_id'] as String?;

        if (buildingId == null && (result['role'] as UserRole) != UserRole.admin) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Building is required for residents and guards'),
              ),
            );
            setState(() => _isLoading = false);
          }
          return;
        }

        await _authService.createUser(
          phoneNumber: result['phone_number'] as String,
          role: result['role'] as UserRole,
          name: result['name'] as String?,
          apartmentNumber: result['apartment_number'] as String?,
          buildingId: buildingId,
        );

        // Reload users
        await _loadUsers();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User created successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create user: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _createBuilding() async {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final cityController = TextEditingController();
    final stateController = TextEditingController();
    final pincodeController = TextEditingController();
    final apartmentsController = TextEditingController();
    final prefs = await SharedPreferences.getInstance();
    final adminId = prefs.getString('user_id');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Building'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Building Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Address *',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: stateController,
                decoration: const InputDecoration(
                  labelText: 'State',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: pincodeController,
                decoration: const InputDecoration(
                  labelText: 'Pincode',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: apartmentsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Apartments *',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  addressController.text.isNotEmpty &&
                  apartmentsController.text.isNotEmpty) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        setState(() => _isLoading = true);
        await _buildingService.createBuilding(
          name: nameController.text.trim(),
          address: addressController.text.trim(),
          city: cityController.text.trim().isEmpty
              ? null
              : cityController.text.trim(),
          state: stateController.text.trim().isEmpty
              ? null
              : stateController.text.trim(),
          pincode: pincodeController.text.trim().isEmpty
              ? null
              : pincodeController.text.trim(),
          totalApartments: int.parse(apartmentsController.text.trim()),
          adminId: adminId,
        );

        await _loadBuildings();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Building created successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create building: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }

    nameController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    apartmentsController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.people_outline, size: 64),
                      const SizedBox(height: 16),
                      Text(
                        'No users found',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text('Tap + to create a new user'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(user.name?[0].toUpperCase() ?? 'U'),
                      ),
                      title: Text(user.name ?? user.phoneNumber),
                      subtitle: Text('${user.role.name} • ${user.phoneNumber}'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                          const PopupMenuItem(
                            value: 'reset',
                            child: Text('Reset Password'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _createUser,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CreateUserDialog extends StatefulWidget {
  final List<BuildingModel> buildings;
  
  const _CreateUserDialog({required this.buildings});

  @override
  State<_CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<_CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _apartmentController = TextEditingController();
  UserRole _selectedRole = UserRole.resident;
  String? _selectedBuildingId;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _apartmentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Validate building selection for non-admin roles
      if (_selectedRole != UserRole.admin && _selectedBuildingId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a building'),
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final result = {
        'phone_number': _phoneController.text.trim(),
        'name': _nameController.text.trim().isEmpty 
            ? null 
            : _nameController.text.trim(),
        'role': _selectedRole,
        'apartment_number': _apartmentController.text.trim().isEmpty
            ? null
            : _apartmentController.text.trim(),
        'building_id': _selectedBuildingId,
      };

      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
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
    return AlertDialog(
      title: const Text('Create New User'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  if (value.length < 10) {
                    return 'Please enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name (Optional)',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<UserRole>(
                value: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Role *',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                items: UserRole.values.map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
              ),
              if (_selectedRole != UserRole.admin) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedBuildingId,
                  decoration: const InputDecoration(
                    labelText: 'Building *',
                    prefixIcon: Icon(Icons.apartment),
                    border: OutlineInputBorder(),
                  ),
                  items: widget.buildings.map((building) {
                    return DropdownMenuItem(
                      value: building.id,
                      child: Text(building.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedBuildingId = value;
                    });
                  },
                  validator: (value) {
                    if (_selectedRole != UserRole.admin &&
                        (value == null || value.isEmpty)) {
                      return 'Please select a building';
                    }
                    return null;
                  },
                ),
              ],
              if (_selectedRole == UserRole.resident) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _apartmentController,
                  decoration: const InputDecoration(
                    labelText: 'Apartment Number',
                    prefixIcon: Icon(Icons.home),
                    border: OutlineInputBorder(),
                    helperText: 'Required for residents',
                  ),
                  validator: (value) {
                    if (_selectedRole == UserRole.resident &&
                        (value == null || value.isEmpty)) {
                      return 'Apartment number is required for residents';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Default password will be the last 6 digits of phone number',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }
}

