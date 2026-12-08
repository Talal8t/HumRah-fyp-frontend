import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'dart:typed_data';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_document_service.dart';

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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
              onSafetyTap: () {
                HumRahTopBar.openSafetyCentre(context);
              },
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
                    Material(
                      color: const Color(0xFFFFFEFC),

                      borderRadius: BorderRadius.circular(15),

                      clipBehavior: Clip.antiAlias,

                      child: ListTile(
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

class SavedDriverDocumentScreen extends StatefulWidget {
  // Actual database document ID
  final int documentId;

  final String documentTitle;

  const SavedDriverDocumentScreen({
    super.key,
    required this.documentId,
    required this.documentTitle,
  });

  @override
  State<SavedDriverDocumentScreen> createState() =>
      _SavedDriverDocumentScreenState();
}

class _SavedDriverDocumentScreenState extends State<SavedDriverDocumentScreen> {
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final documentService = DriverDocumentService(
    protectedApi: protectedApi,
  );

  // Document ki actual database information
  Map<String, dynamic>? _document;

  // Actual backend image bytes
  Uint8List? _imageBytes;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    loadDocument();
  }

  // =====================================
  // LOAD DOCUMENT DETAILS AND IMAGE
  // =====================================

  Future<void> loadDocument() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _document = null;
      _imageBytes = null;
    });

    try {
      // Current session identify karo
      final sessionId = await session.getSessionId();

      if (sessionId == null) {
        throw StateError('Please log in again.');
      }

      // API 1: Document metadata retrieve karo
      final document = await documentService.getDocumentById(widget.documentId);

      if (!mounted) return;

      if (await session.getSessionId() != sessionId) {
        throw StateError('Session changed.');
      }

      // API 2: Actual private image retrieve karo
      final imageBytes = await documentService.getDocumentFile(
        widget.documentId,
      );

      // Check karo dono requests same session ki hain
      if (await session.getSessionId() != sessionId) {
        throw StateError('Session changed.');
      }

      if (!mounted) return;

      setState(() {
        _document = document;
        _imageBytes = imageBytes;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _document = null;
        _imageBytes = null;

        _errorMessage = 'Unable to load this document.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =====================================
  // DATE FORMATTING
  // =====================================

  String _formatDate(dynamic value) {
    if (value == null) return 'Not available';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return 'Not available';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // =====================================
  // READ ONLY DETAIL
  // =====================================

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,

            style: const TextStyle(fontSize: 11, color: AppColors.grey),
          ),

          const SizedBox(height: 5),

          Text(
            value,

            style: const TextStyle(
              fontSize: 15,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // DOCUMENT STATUS
  // =====================================

  String get _status {
    final value = _document?['verificationStatus'];

    if (value == 'Approved') {
      return 'Approved (Offline Demo)';
    }

    return value?.toString() ?? 'Status unavailable';
  }

  // =====================================
  // DOCUMENT CARD
  // =====================================

  Widget _buildDocumentCard() {
    final approved = _document?['verificationStatus'] == 'Approved';

    final statusColor = approved ? const Color(0xFF20816B) : AppColors.orange;

    return Container(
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
          _detail('DOCUMENT', widget.documentTitle),

          // Actual backend status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: approved
                  ? const Color(0xFFE5F3ED)
                  : const Color(0xFFFFF0E4),

              borderRadius: BorderRadius.circular(10),
            ),

            child: Text(
              _status,

              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
            ),
          ),

          const SizedBox(height: 15),

          // ACTUAL PRIVATE IMAGE
          if (_imageBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),

              child: Image.memory(
                _imageBytes!,

                width: double.infinity,
                height: 260,
                fit: BoxFit.contain,

                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 120,

                    child: Center(child: Text('Image preview unavailable')),
                  );
                },
              ),
            ),

          const SizedBox(height: 20),

          const Divider(color: AppColors.border),

          // Expiry date sirf applicable document par
          if (_document?['expiryDate'] != null)
            _detail('EXPIRY DATE', _formatDate(_document?['expiryDate'])),

          _detail('UPLOADED AT', _formatDate(_document?['uploadedAt'])),

          if (_document?['vehicleId'] != null)
            _detail('VEHICLE ID', _document!['vehicleId'].toString()),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Private image cache se remove karo
    if (_imageBytes != null) {
      MemoryImage(_imageBytes!).evict();
    }

    _imageBytes = null;

    api.close();

    super.dispose();
  }

  // =====================================
  // MAIN SCREEN
  // =====================================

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

              onSafetyTap: () {
                HumRahTopBar.openSafetyCentre(context);
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Document Details',

                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // LOADING
                    if (_isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.orange,
                        ),
                      )
                    // ERROR
                    else if (_errorMessage != null) ...[
                      Center(child: Text(_errorMessage!)),

                      Center(
                        child: TextButton(
                          onPressed: loadDocument,

                          child: const Text('Retry'),
                        ),
                      ),
                    ]
                    // SAVED DOCUMENT
                    else if (_document != null) ...[
                      _buildDocumentCard(),

                      const SizedBox(height: 15),

                      const Row(
                        children: [
                          Icon(
                            Icons.lock_outline,
                            color: AppColors.orange,
                            size: 20,
                          ),

                          SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              'Private document. '
                              'Available through '
                              'authenticated access.',

                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
