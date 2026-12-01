import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/drawer.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

class Profileheadercard extends StatefulWidget {
  final String userName;
  final String userEmail;
  final HumRahMode mode;
  final DateTime? createdAt;

  const Profileheadercard({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.mode,
    this.createdAt,
  });

  @override
  State<Profileheadercard> createState() => _ProfileheadercardState();
}

class _ProfileheadercardState extends State<Profileheadercard> {
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Camera aur gallery ke liye image picker
  final ImagePicker _picker = ImagePicker();

  // Actual backend image bytes
  Uint8List? _photoBytes;

  // Loading states
  bool _isLoading = true;
  bool _isUploading = false;
  bool _photoLoadFailed = false;

  bool get isDriver => widget.mode == HumRahMode.driver;

  @override
  void initState() {
    super.initState();

    // Existing saved photo retrieve karo
    loadProfilePhoto();
  }

  // =====================================
  // GET USER INITIALS
  // =====================================

  String getInitials() {
    final name = widget.userName.trim();

    if (name.isEmpty || name == 'Name not added') {
      return '?';
    }

    final names = name.split(RegExp(r'\s+'));

    if (names.length == 1) {
      return names[0][0].toUpperCase();
    }

    return (names.first[0] + names.last[0]).toUpperCase();
  }

  // =====================================
  // LOAD PROFILE PHOTO
  // =====================================

  Future<bool> loadProfilePhoto() async {
    if (!mounted) return false;

    setState(() {
      _isLoading = true;
      _photoLoadFailed = false;
    });

    try {
      // Backend se actual photo retrieve karo
      final bytes = await profileService.getProfilePhoto();

      if (!mounted) return false;

      setState(() {
        _photoBytes = bytes;
      });

      return true;
    } catch (e) {
      if (!mounted) return false;

      setState(() {
        _photoBytes = null;
        _photoLoadFailed = true;
      });

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =====================================
  // SHOW MESSAGE
  // =====================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================
  // SELECT PHOTO SOURCE
  // =====================================

  Future<void> _showPhotoOptions() async {
    if (_isUploading || _isLoading) return;

    // Camera ya gallery selection dialog
    final source = await showModalBottomSheet<ImageSource>(
      context: context,

      backgroundColor: Colors.white,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Change profile photo',

                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.orange,
                  ),

                  title: const Text('Take a photo'),

                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.camera);
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.orange,
                  ),

                  title: const Text('Choose from gallery'),

                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    // User ne cancel kiya
    if (!mounted || source == null) return;

    await _pickAndUploadPhoto(source);
  }

  // =====================================
  // PICK AND UPLOAD IMAGE
  // =====================================

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    if (_isUploading || _isLoading) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final sessionId = await session.getSessionId();

      if (sessionId == null) {
        _showMessage('Please log in again.');
        return;
      }

      // Camera ya gallery se image select karo
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      // Image selection cancel ho gayi
      if (!mounted || image == null) return;

      // Backend maximum 2 MB accept karta hai
      final size = await image.length();

      if (size > 2 * 1024 * 1024) {
        _showMessage('Maximum photo size is 2 MB.');

        return;
      }

      // Image bytes retrieve karo
      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 2 * 1024 * 1024) {
        _showMessage('Maximum photo size is 2 MB.');

        return;
      }

      if (bytes.length < 8) {
        _showMessage('Invalid image.');
        return;
      }

      // JPG ke starting bytes check karo
      final isJpg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;

      // PNG ke starting bytes check karo
      final isPng =
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47;

      // Backend sirf JPG aur PNG accept karta hai
      if (!isJpg && !isPng) {
        _showMessage('Only JPG and PNG images are allowed.');

        return;
      }

      final fileName = isPng ? 'profile.png' : 'profile.jpg';

      // Image select karte waqt session change na hui ho
      if (await session.getSessionId() != sessionId) {
        _showMessage('Session changed. Please try again.');

        return;
      }

      if (!mounted) return;

      String? error;

      try {
        // Actual backend upload
        error = await profileService.uploadProfilePhoto(
          imageBytes: bytes,
          fileName: fileName,
        );
      } catch (e) {
        error =
            'Unable to confirm photo upload. '
            'Please check your profile.';
      }

      if (!mounted) return;

      // Backend se latest saved photo retrieve karo
      final loaded = await loadProfilePhoto();

      if (!mounted) return;

      if (error != null) {
        _showMessage(error);
      } else if (loaded && _photoBytes != null) {
        _showMessage('Profile photo updated successfully.');
      } else {
        _showMessage('Photo saved. Retry loading the photo.');
      }
    } catch (e) {
      _showMessage('Unable to select the profile photo.');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  // =====================================
  // INITIALS WIDGET
  // =====================================

  Widget _buildInitials() {
    return Text(
      getInitials(),

      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.orange,
      ),
    );
  }

  // =====================================
  // PROFILE AVATAR
  // =====================================

  Widget _buildProfileAvatar() {
    return Stack(
      clipBehavior: Clip.none,

      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFFFFE6D6),

          child: _isLoading || _isUploading
              // Image load/upload ho rahi hai
              ? const SizedBox(
                  height: 22,
                  width: 22,

                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.orange,
                  ),
                )
              // Photo nahi hai to initials show karo
              : _photoBytes == null
              ? _buildInitials()
              // Actual backend image show karo
              : ClipOval(
                  child: Image.memory(
                    _photoBytes!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,

                    // Image decode error aaye to initials
                    errorBuilder: (context, error, stackTrace) {
                      return _buildInitials();
                    },
                  ),
                ),
        ),

        // CAMERA BUTTON
        Positioned(
          right: -4,
          bottom: -4,

          child: Material(
            color: AppColors.orange,
            shape: const CircleBorder(),

            child: InkWell(
              customBorder: const CircleBorder(),

              onTap: _isUploading || _isLoading ? null : _showPhotoOptions,

              child: const Padding(
                padding: EdgeInsets.all(6),

                child: Icon(Icons.camera_alt, size: 14, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =====================================
  // DISPOSE
  // =====================================

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  // =====================================
  // PROFILE CARD UI
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              // PROFILE PHOTO
              _buildProfileAvatar(),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      widget.userName,

                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      widget.userEmail,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                    if (widget.createdAt != null) ...[
                      const SizedBox(height: 4),

                      Text(
                        'Member since '
                        '${widget.createdAt!.year}',

                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Photo load nahi hui to Retry option
          if (_photoLoadFailed)
            TextButton(
              onPressed: _isUploading || _isLoading
                  ? null
                  : () {
                      loadProfilePhoto();
                    },

              child: const Text(
                'Unable to load photo. Retry',
                style: TextStyle(fontSize: 12, color: AppColors.orange),
              ),
            ),

          const SizedBox(height: 16),

          Text(
            isDriver ? '● Driver Mode' : '● Rider Mode',

            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
