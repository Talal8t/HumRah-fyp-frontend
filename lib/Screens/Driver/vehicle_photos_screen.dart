import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/image_picker.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:image_picker/image_picker.dart';

import 'driver_document_photo_screen.dart';

class VehiclePhotosScreen extends StatefulWidget {
  final Map<String, String> initialPhotos;

  const VehiclePhotosScreen({super.key, this.initialPhotos = const {}});

  @override
  State<VehiclePhotosScreen> createState() => _VehiclePhotosScreenState();
}

class _VehiclePhotosScreenState extends State<VehiclePhotosScreen> {
  // Vehicle ki exactly 3 photos required hain
  late Map<String, String> _photos;

  @override
  void initState() {
    super.initState();

    // Parent se aayi photos ki copy banao
    _photos = Map<String, String>.from(widget.initialPhotos);
  }

  // Check karo photo selected hai ya nahi
  bool _hasPhoto(String key) {
    return (_photos[key] ?? '').isNotEmpty;
  }

  // Reusable photo selection screen open karo
  Future<void> _selectPhoto(String key, String title) async {
    final path = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => DriverDocumentPhotoScreen(
          documentTitle: title,
          initialPath: _photos[key],
        ),
      ),
    );

    if (!mounted || path == null) return;

    setState(() {
      _photos[key] = path;
    });
  }

  // Teeno photos complete hone par result return karo
  void _savePhotos() {
    const requiredKeys = ['front', 'rear', 'side'];

    final complete = requiredKeys.every(_hasPhoto);

    if (!complete) {
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'vehicle_photos_screen.dart:64',
          content: Text('Please add Front, Rear and Side photos'),
        ),
      );
      return;
    }

    // Temporary data parent form ko return karo
    Navigator.pop(context, Map<String, String>.from(_photos));
  }

  // Front, Rear aur Side ke liye generic image field
  Widget _photoTile(String title, String key) {
    final String? path = _photos[key];

    return AppImageUploadField(
      title: title,

      // Existing String path ko XFile mein convert karo
      image: path == null ? null : XFile(path),

      // Parent ki existing photo selection screen kholo
      onTap: () => _selectPhoto(key, title),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,
              onMenuTap: () => Navigator.pop(context),
              onSafetyTap: () {},
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vehicle Photos',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 15),

                    const Text(
                      'Capture three required views of your vehicle.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    _photoTile('Front view', 'front'),
                    const SizedBox(height: 15),

                    _photoTile('Rear view', 'rear'),
                    const SizedBox(height: 15),

                    _photoTile('Side view', 'side'),
                    const SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Photo requirements',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Take clear photos of the actual '
                            'registered vehicle. Front, Rear and '
                            'Side are mandatory.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Save Photos fixed rahega
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _savePhotos,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save Photos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
