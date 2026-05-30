// lib/screens/complaint/complaint_screen.dart
// File a complaint for harassment, cyber bullying, or any abuse

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/complaint_model.dart';
import '../../services/complaint_service.dart';
import '../../services/location_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import 'my_complaints_screen.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final ComplaintService _complaintService = ComplaintService();
  final LocationService _locationService = LocationService();

  // Currently selected complaint type
  String _selectedType = 'Physical Harassment';
  String _location = 'Fetching location...';
  File? _selectedImage;
  bool _isLoading = false;

  // All complaint types the user can choose from
  static const List<String> _complaintTypes = [
    'Physical Harassment',
    'Sexual Harassment',
    'Cyber Bullying',
    'Domestic Violence',
    'Stalking',
    'Online Harassment',
    'Workplace Harassment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  // Auto-fill the location field
  Future<void> _getLocation() async {
    final position = await _locationService.getCurrentPosition();
    if (position != null) {
      final address = await _locationService.getAddressFromCoords(
        position.latitude,
        position.longitude,
      );
      setState(() => _location = address);
    } else {
      setState(() => _location = 'Location unavailable');
    }
  }

  // Pick an image as proof
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // compress to save storage
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  // Submit the complaint
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final error = await _complaintService.submitComplaint(
      type: _selectedType,
      description: _descriptionController.text.trim(),
      location: _location,
      imageFile: _selectedImage,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (error == null) {
        // Success
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.complaintSuccess),
            backgroundColor: AppColors.success,
          ),
        );
        // Clear the form
        _descriptionController.clear();
        setState(() {
          _selectedType = 'Physical Harassment';
          _selectedImage = null;
        });
      } else {
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.complaintTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          // Button to view past complaints
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyComplaintsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.history, color: Colors.white, size: 18),
            label: const Text(
              'My Complaints',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your complaint is safe and confidential. We are here to help.',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ─── Complaint Type ────────────────────────────────────
              const Text(
                'Type of Complaint',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedType,
                    isExpanded: true,
                    items: _complaintTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedType = value);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ─── Description ───────────────────────────────────────
              const Text(
                'What happened?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                label: 'Describe the incident...',
                controller: _descriptionController,
                maxLines: 5,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please describe the incident';
                  if (v.length < 20) return 'Please provide more detail';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ─── Location ──────────────────────────────────────────
              const Text(
                'Location',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _location,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: AppColors.primary),
                      onPressed: _getLocation,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ─── Add proof image ───────────────────────────────────
              const Text(
                'Attach Proof (Optional)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _selectedImage!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate,
                                color: AppColors.primary, size: 32),
                            SizedBox(height: 6),
                            Text(
                              'Tap to add photo',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 28),

              // ─── Submit button ─────────────────────────────────────
              CustomButton(
                text: AppStrings.submitComplaint,
                onTap: _submit,
                isLoading: _isLoading,
                color: AppColors.danger,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
