import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../../domain/models/user_model.dart';
import '../../../data/repositories/firestore_user_repository.dart';
import '../../../data/services/storage_service.dart';
import 'congratulations_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String phone;

  const ProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _streetController;
  late TextEditingController _cityController;
  late TextEditingController _districtController;
  
  bool _isLoading = true;
  bool _isSaving = false;
  String _phoneNumber = '';
  String? _profileImageUrl;
  File? _imageFile;
  
  final _userRepo = FirestoreUserRepository();
  final _storageService = StorageService();
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _phoneNumber = widget.phone;
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _streetController = TextEditingController();
    _cityController = TextEditingController();
    _districtController = TextEditingController();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final user = await _userRepo.getUser(uid);
        if (user != null && mounted) {
          setState(() {
            _nameController.text = user.fullName;
            _emailController.text = user.email;
            _streetController.text = user.street ?? '';
            _cityController.text = user.city ?? '';
            _districtController.text = user.district ?? '';
            _profileImageUrl = user.profileImageUrl;
            if (user.phoneNumber.isNotEmpty) {
              _phoneNumber = user.phoneNumber;
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to load profile: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[400]),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 80,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Row(
            children: [
              const SizedBox(width: 16),
              const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black87),
              const SizedBox(width: 4),
              const Text(
                'Back',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.blue))
          : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Profile Picture ──────────────────────────────────────────
                GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _imageFile != null
                            ? FileImage(_imageFile!)
                            : (_profileImageUrl != null
                                ? NetworkImage(_profileImageUrl!)
                                : null) as ImageProvider?,
                        child: _imageFile == null && _profileImageUrl == null
                            ? const Icon(Icons.person, size: 56, color: Colors.grey)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // ── Full Name ──────────────────────────────────────────────
                _buildTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Please enter name';
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),
                
                // ── Mobile Number ──────────────────────────────────────────
                IntlPhoneField(
                  decoration: InputDecoration(
                    labelText: 'Mobile number',
                    labelStyle: TextStyle(color: Colors.grey[400]),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.blue),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    counterText: '',
                  ),
                  initialCountryCode: 'IN', // Based on the previous configuration
                  initialValue: _phoneNumber, // Remove country code manually if desired, but this attempts to fill
                  onChanged: (phone) {
                    _phoneNumber = phone.completeNumber;
                  },
                  dropdownIconPosition: IconPosition.trailing,
                  flagsButtonPadding: const EdgeInsets.only(left: 12),
                  showCountryFlag: true,
                  showDropdownIcon: true,
                ),
                
                const SizedBox(height: 20),
                
                // ── Email ──────────────────────────────────────────────────
                _buildTextField(
                  label: 'Email',
                  controller: _emailController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Please enter email';
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),
                
                // ── Street ──────────────────────────────────────────────────
                _buildTextField(
                  label: 'Street',
                  controller: _streetController,
                ),
                
                const SizedBox(height: 20),
                
                // ── City ────────────────────────────────────────────────────
                _buildTextField(
                  label: 'City',
                  controller: _cityController,
                ),
                
                const SizedBox(height: 20),
                
                // ── District ────────────────────────────────────────────────
                _buildTextField(
                  label: 'District',
                  controller: _districtController,
                ),
                
                const SizedBox(height: 40),
                
                // ── Action Buttons ─────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.blue, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            if (_formKey.currentState?.validate() ?? false) {
                              setState(() => _isSaving = true);
                              try {
                                final uid = FirebaseAuth.instance.currentUser?.uid;
                                if (uid == null) throw Exception('User not logged in');

                                String? finalImageUrl = _profileImageUrl;

                                // 1. Upload image if a new one was picked
                                if (_imageFile != null) {
                                  debugPrint('Uploading profile image...');
                                  finalImageUrl = await _storageService.uploadProfileImage(uid, _imageFile!);
                                  debugPrint('Image uploaded successfully: $finalImageUrl');
                                }

                                // 2. Create the model for update
                                final userModel = UserModel(
                                  uid: uid,
                                  email: _emailController.text,
                                  fullName: _nameController.text,
                                  phoneNumber: _phoneNumber,
                                  street: _streetController.text.trim(),
                                  city: _cityController.text.trim(),
                                  district: _districtController.text.trim(),
                                  profileImageUrl: finalImageUrl,
                                  // We don't pass createdAt here so it stays as it is in Firestore
                                );

                                // 3. Update Firestore
                                debugPrint('Updating Firestore profile...');
                                await _userRepo.updateUser(userModel);
                                debugPrint('Firestore update successful');

                                if (mounted) {
                                  setState(() => _isSaving = false);
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      opaque: false,
                                      pageBuilder: (context, _, __) => const CongratulationsScreen(),
                                    ),
                                  );
                                }
                              } catch (e) {
                                debugPrint('Profile save failed: $e');
                                if (mounted) {
                                  setState(() => _isSaving = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to save profile: ${e.toString()}'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          child: _isSaving
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
