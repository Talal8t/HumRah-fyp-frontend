import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class DriverDocumentPhotoScreen extends StatefulWidget {
  final String documentTitle;
  final String? initialPath;

  const DriverDocumentPhotoScreen({
    super.key,
    required this.documentTitle,
    this.initialPath,
  });

  @override
  State<DriverDocumentPhotoScreen> createState() =>
      _DriverDocumentPhotoScreenState();
}

class _DriverDocumentPhotoScreenState extends State<DriverDocumentPhotoScreen> {
  final ImagePicker _picker = ImagePicker();

  String? _photoPath;

  @override
  void initState() {
    super.initState();

    // Agar pehle photo select ki thi to uska path show karo
    _photoPath = widget.initialPath;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driver_document_photo_screen.dart:42',
        content: Text(message),
      ),
    );
  }

  // Camera ya gallery select karne ke liye bottom sheet
  Future<void> _choosePhoto() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(sheetContext, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    try {
      // Device camera/gallery se actual image lo
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        requestFullMetadata: false,
      );

      // User ne picker cancel kiya
      if (!mounted || image == null) return;

      // Figma ke according JPG / PNG accept karo
      final path = image.path.toLowerCase();

      if (!path.endsWith('.jpg') &&
          !path.endsWith('.jpeg') &&
          !path.endsWith('.png')) {
        _showMessage('Please select a JPG or PNG image');
        return;
      }

      // Empty ya bohot bari file reject karo
      final fileSize = await image.length();

      if (!mounted) return;

      if (fileSize == 0 || fileSize > 5 * 1024 * 1024) {
        _showMessage('Image must be smaller than 5 MB');
        return;
      }

      setState(() {
        // Selected image ko temporary memory mein rakho
        _photoPath = image.path;
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage('Could not open camera/gallery. Check permissions.');
    }
  }

  void _savePhoto() {
    if (_photoPath == null || _photoPath!.isEmpty) {
      _showMessage('Please choose a document photo');
      return;
    }

    // Selected path previous screen ko return karo
    Navigator.pop(context, _photoPath);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPhoto = _photoPath != null && _photoPath!.isNotEmpty;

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
                      'Upload Document',
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Select a clear photo of ${widget.documentTitle}.',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // DOCUMENT INFORMATION CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DOCUMENT',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 11,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            widget.documentTitle,
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: hasPhoto
                                  ? const Color(0xFFE5F3ED)
                                  : const Color(0xFFFFF0E4),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              hasPhoto ? 'PHOTO SELECTED' : 'PHOTO REQUIRED',
                              style: TextStyle(
                                color: hasPhoto
                                    ? const Color(0xFF20816B)
                                    : const Color(0xFFAD531D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          if (hasPhoto) ...[
                            const SizedBox(height: 14),

                            // Actual selected image preview karo
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(_photoPath!),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(
                                    height: 100,
                                    child: Center(
                                      child: Text('Image preview unavailable'),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // CHOOSE PHOTO ACTION
                    ListTile(
                      tileColor: const Color(0xFFFFFEFC),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: AppColors.border),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      title: Text(
                        hasPhoto
                            ? 'Replace Document Photo'
                            : 'Choose Document Photo',
                      ),
                      subtitle: const Text('Camera or gallery · JPG / PNG'),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.orange,
                      ),
                      onTap: _choosePhoto,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Images are checked for basic file validity '
                      'in this offline demo. Document authenticity '
                      'is not independently verified.',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: hasPhoto ? _savePhoto : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save Document Photo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
