import 'dart:io';
import 'package:expense_tracker_v2/models/user.dart' as my_user; // Added missing import
import 'package:expense_tracker_v2/providers/auth_provider.dart';
import 'package:expense_tracker_v2/providers/profile_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _controller = ProfileController();
  late TextEditingController _nameController;
  XFile? _pickedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize the controller with the user data from the provider
    _nameController = TextEditingController(
        text: context.read<AuthProvider>().currentUser?.displayName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAndSetImage() async {
    final image = await _controller.pickImage();
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      await _controller.updateProfile(
        newName: _nameController.text.trim(),
        authProvider: authProvider,
        newImage: _pickedImage, 
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error updating profile: $e")),
        );
      }
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch for changes to the user data from the provider
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile Settings')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // --- Profile Image Section ---
              GestureDetector(
                onTap: _isLoading ? null : _pickAndSetImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: _buildProfileImage(user),
                    ),
                    if (_isLoading)
                      const CircleAvatar(
                        radius: 70,
                        backgroundColor: Colors.black45,
                        child: CircularProgressIndicator(),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor,
                        child: const Icon(Icons.camera_alt, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // --- Name Input Field ---
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // --- Email (Read-only) ---
              TextField(
                readOnly: true,
                controller: TextEditingController(text: user?.email ?? ''),
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  fillColor: Colors.black12,
                  filled: true,
                ),
              ),
              const SizedBox(height: 40),

              // --- Update Button ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveProfile,
                  icon: const Icon(Icons.save_alt_rounded),
                  label: const Text("Save Changes"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider _buildProfileImage(my_user.User? user) {
    if (_pickedImage != null) {
      // Show the newly picked image
      if (kIsWeb) {
        return NetworkImage(_pickedImage!.path);
      } else {
        return FileImage(File(_pickedImage!.path));
      }
    } else if (user?.photoUrl != null && user!.photoUrl!.isNotEmpty) {
      // Show the existing network image
      return NetworkImage(user.photoUrl!);
    } else {
      // Fallback to a default asset image or an empty container
      return const AssetImage('assets/images/default_avatar.png'); 
    }
  }
}
