import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_document_service.dart';

import 'driver_document_photo_screen.dart';

class VehicleDocumentsScreen extends StatefulWidget {
  final int vehicleId;

  final String registrationNumber;

  // True = registration document
  // False = front, rear and side photos
  final bool registrationOnly;

  final bool canUpload;

  const VehicleDocumentsScreen({
    super.key,
    required this.vehicleId,
    required this.registrationNumber,
    this.registrationOnly = false,
    this.canUpload = true,
  });

  @override
  State<VehicleDocumentsScreen> createState() => _VehicleDocumentsScreenState();
}

class _VehicleDocumentsScreenState extends State<VehicleDocumentsScreen> {
  // ========================================
  // BACKEND SERVICES
  // ========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final documentService = DriverDocumentService(
    protectedApi: protectedApi,
  );

  List<Map<String, dynamic>> _documents = [];

  bool _isLoading = true;
  bool _isUploading = false;
  bool _uploadUncertain = false;

  String? _errorMessage;

  // Vehicle photos ke actual backend types
  static const Map<String, String> _photoTypes = {
    'VEHICLE_FRONT': 'Front View',
    'VEHICLE_REAR': 'Rear View',
    'VEHICLE_SIDE': 'Side View',
  };

  // Decide karo konsay documents show karne hain
  Map<String, String> get _documentTypes {
    if (widget.registrationOnly) {
      return {'VEHICLE_REGISTRATION': 'Registration Document'};
    }

    return _photoTypes;
  }

  @override
  void initState() {
    super.initState();

    loadDocuments();
  }

  // ========================================
  // LOAD ACTUAL VEHICLE DOCUMENTS
  // ========================================

  Future<void> loadDocuments() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final documents = await documentService.getVehicleDocuments(
        widget.vehicleId,
      );

      if (!mounted) return;

      setState(() {
        _documents = documents;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _documents = [];
        _errorMessage = 'Unable to load vehicle documents.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ========================================
  // SHOW MESSAGE
  // ========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ========================================
  // GET DOCUMENTS BY TYPE
  // ========================================

  List<Map<String, dynamic>> _getDocuments(String type) {
    return _documents
        .where(
          (document) =>
              document['documentType'] == type &&
              document['vehicleId'] == widget.vehicleId,
        )
        .toList();
  }

  // ========================================
  // VIEW SAVED DOCUMENT
  // ========================================

  Future<void> _viewDocument(int documentId, String title) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SavedDriverDocumentScreen(
          documentId: documentId,
          documentTitle: title,
        ),
      ),
    );
  }

  // ========================================
  // SELECT AND UPLOAD PHOTO
  // ========================================

  Future<void> _uploadDocument(String type, String title) async {
    if (!widget.canUpload || _isUploading || _isLoading || _uploadUncertain) {
      return;
    }

    // Registration number required hai
    if (type == 'VEHICLE_REGISTRATION' &&
        widget.registrationNumber.trim().isEmpty) {
      _showMessage('Registration number unavailable.');
      return;
    }

    try {
      final sessionId = await session.getSessionId();

      if (!mounted) return;

      if (sessionId == null) {
        _showMessage('Please log in again.');
        return;
      }

      // Existing camera/gallery screen reuse karo
      final path = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => DriverDocumentPhotoScreen(documentTitle: title),
        ),
      );

      // User ne image selection cancel kar di
      if (!mounted || path == null || path.isEmpty) {
        return;
      }

      if (await session.getSessionId() != sessionId) {
        if (mounted) {
          _showMessage('Session changed. Please reopen the screen.');
        }
        return;
      }

      if (!mounted) return;

      setState(() {
        _isUploading = true;
      });

      // Actual saved vehicle ID ke against upload karo
      await documentService.uploadVehicleDocument(
        vehicleId: widget.vehicleId,
        documentType: type,
        filePath: path,

        documentNumber: type == 'VEHICLE_REGISTRATION'
            ? widget.registrationNumber
            : null,
      );

      if (!mounted) return;

      _showMessage('$title uploaded successfully.');

      // Database se latest documents retrieve karo
      await loadDocuments();
    } on StateError catch (e) {
      if (!mounted) return;

      _showMessage(e.message);

      await loadDocuments();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _uploadUncertain = true;
      });

      _showMessage(
        'Upload could not be confirmed. '
        'Check saved documents before uploading again.',
      );

      await loadDocuments();
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  // ========================================
  // STATUS TEXT
  // ========================================

  String _getStatus(Map<String, dynamic> document) {
    final status = document['verificationStatus'];

    if (status == 'Approved') {
      return 'Approved (Offline Demo)';
    }

    return status?.toString() ?? 'Status unavailable';
  }

  // ========================================
  // DOCUMENT CARD
  // ========================================

  Widget _documentCard(String type, String title) {
    final documents = _getDocuments(type);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      margin: const EdgeInsets.only(bottom: 15),

      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),

        borderRadius: BorderRadius.circular(17),

        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                widget.registrationOnly
                    ? Icons.description_outlined
                    : Icons.directions_car_outlined,

                size: 30,
                color: AppColors.orange,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Backend par document available nahi hai
          if (documents.isEmpty)
            const Text(
              'Not submitted',

              style: TextStyle(color: AppColors.orange),
            ),

          // Tamam saved documents show karo
          for (final document in documents)
            ListTile(
              contentPadding: EdgeInsets.zero,

              leading: const Icon(
                Icons.image_outlined,
                color: AppColors.orange,
              ),

              title: Text(
                _getStatus(document),

                style: TextStyle(
                  fontSize: 13,
                  color: document['verificationStatus'] == 'Approved'
                      ? const Color(0xFF20816B)
                      : AppColors.grey,
                ),
              ),

              subtitle: Text('Document #${document['documentId']}'),

              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.orange,
              ),

              onTap: document['documentId'] is int
                  ? () => _viewDocument(document['documentId'] as int, title)
                  : null,
            ),

          const SizedBox(height: 10),

          // New document upload action
          if (widget.canUpload)
            SizedBox(
              width: double.infinity,

              child: OutlinedButton.icon(
                onPressed: _isUploading || _isLoading || _uploadUncertain
                    ? null
                    : () => _uploadDocument(type, title),

                icon: const Icon(Icons.cloud_upload_outlined),

                label: Text(
                  documents.isEmpty ? 'Upload Photo' : 'Upload New Photo',
                ),

                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.orange,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    api.close();

    super.dispose();
  }

  // ========================================
  // MAIN SCREEN
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isUploading,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: false,

                onMenuTap: () {
                  if (!_isUploading) {
                    Navigator.pop(context);
                  }
                },

                onSafetyTap: () {
                  if (_isUploading) {
                    return;
                  }
                  HumRahTopBar.openSafetyCentre(context);
                },
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        widget.registrationOnly
                            ? 'Registration Documents'
                            : 'Vehicle Images',

                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        'Registration: '
                        '${widget.registrationNumber}',

                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // LOADING / UPLOADING
                      if (_isLoading || _isUploading)
                        Center(
                          child: Column(
                            children: [
                              const CircularProgressIndicator(
                                color: AppColors.orange,
                              ),

                              const SizedBox(height: 12),

                              Text(
                                _isUploading
                                    ? 'Uploading document...'
                                    : 'Loading documents...',
                              ),
                            ],
                          ),
                        )
                      // ERROR
                      else if (_errorMessage != null) ...[
                        Text(_errorMessage!),

                        TextButton(
                          onPressed: loadDocuments,
                          child: const Text('Retry'),
                        ),
                      ]
                      // ACTUAL DOCUMENTS
                      else ...[
                        if (_uploadUncertain)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 15),

                            child: Text(
                              'Check the saved documents. '
                              'Reopen this screen before '
                              'attempting another upload.',

                              style: TextStyle(color: Colors.red),
                            ),
                          ),

                        for (final entry in _documentTypes.entries)
                          _documentCard(entry.key, entry.value),

                        const Text(
                          'Images are privately stored. '
                          'Offline demo approval does not '
                          'confirm document authenticity.',

                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
