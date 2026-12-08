import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_document_service.dart';

import 'driver_document_photo_screen.dart';

class DriverDocumentsScreen extends StatefulWidget {
  const DriverDocumentsScreen({super.key});

  @override
  State<DriverDocumentsScreen> createState() => _DriverDocumentsScreenState();
}

class _DriverDocumentsScreenState extends State<DriverDocumentsScreen> {
  // =====================================
  // BACKEND SERVICES
  // =====================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final documentService = DriverDocumentService(
    protectedApi: protectedApi,
  );

  // Backend se received actual documents
  List<Map<String, dynamic>> _documents = [];

  bool _isLoading = true;
  String? _errorMessage;

  // Backend document types ke readable names
  static const Map<String, String> _documentTitles = {
    'CNIC_FRONT': 'CNIC Front',
    'CNIC_BACK': 'CNIC Back',
    'IDENTITY_PHOTO': 'Driver Photograph',
    'LICENSE': 'Driving License',
    'VEHICLE_REGISTRATION': 'Registration Document',
    'VEHICLE_FRONT': 'Front View',
    'VEHICLE_REAR': 'Rear View',
    'VEHICLE_SIDE': 'Side View',
  };

  @override
  void initState() {
    super.initState();

    // Screen open hone par actual documents retrieve karo
    loadDocuments();
  }

  // =====================================
  // LOAD DOCUMENTS
  // =====================================

  Future<void> loadDocuments() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final documents = await documentService.getMyDocuments();

      // Har document ki actual ID available honi chahiye
      if (documents.any((document) => document['documentId'] is! int)) {
        throw FormatException('Invalid document ID.');
      }

      if (!mounted) return;

      setState(() {
        _documents = documents;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _documents = [];

        _errorMessage = 'Unable to load your documents.';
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
  // GET DOCUMENT TITLE
  // =====================================

  String _getDocumentTitle(String type) {
    return _documentTitles[type] ?? type;
  }

  // =====================================
  // FORMAT DATE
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
  // DOCUMENT STATUS
  // =====================================

  String _getStatus(Map<String, dynamic> document) {
    final status = document['verificationStatus'];

    if (status == 'Approved') {
      return 'Approved (Offline Demo)';
    }

    return status?.toString() ?? 'Status unavailable';
  }

  Color _getStatusColor(Map<String, dynamic> document) {
    final status = document['verificationStatus'];

    if (status == 'Approved') {
      return const Color(0xFF20816B);
    }

    if (status == 'Rejected') {
      return Colors.red;
    }

    return AppColors.orange;
  }

  // =====================================
  // OPEN ACTUAL SAVED DOCUMENT
  // =====================================

  Future<void> _openDocument(Map<String, dynamic> document) async {
    final documentId = document['documentId'];

    if (documentId is! int || documentId <= 0) {
      return;
    }

    final type = document['documentType']?.toString() ?? 'Document';

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SavedDriverDocumentScreen(
          documentId: documentId,
          documentTitle: _getDocumentTitle(type),
        ),
      ),
    );

    if (!mounted) return;

    // Wapas aane par actual documents refresh karo
    await loadDocuments();
  }

  // =====================================
  // REUSABLE SECTION CARD
  // =====================================

  Widget _sectionCard({
    required String heading,
    required List<Widget> children,
  }) {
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
          Text(
            heading,
            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          ...children,
        ],
      ),
    );
  }

  // =====================================
  // DOCUMENT ROW
  // =====================================

  Widget _documentRow(Map<String, dynamic> document) {
    final type = document['documentType']?.toString() ?? 'Document';

    return InkWell(
      onTap: () => _openDocument(document),

      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),

        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    _getDocumentTitle(type),

                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    _getStatus(document),

                    style: TextStyle(
                      color: _getStatusColor(document),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Licence expiry backend se show karo
                  if (document['expiryDate'] != null)
                    Text(
                      'Expiry: '
                      '${_formatDate(document['expiryDate'])}',

                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),

                  if (document['uploadedAt'] != null)
                    Text(
                      'Uploaded: '
                      '${_formatDate(document['uploadedAt'])}',

                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.grey,
                      ),
                    ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right, color: AppColors.orange),
          ],
        ),
      ),
    );
  }

  // =====================================
  // PERSONAL DOCUMENTS BY TYPE
  // =====================================

  List<Widget> _personalDocumentRows(String type) {
    final documents = _documents
        .where(
          (document) =>
              document['documentType'] == type && document['vehicleId'] == null,
        )
        .toList();

    // Document available nahi hai
    if (documents.isEmpty) {
      return [
        ListTile(
          contentPadding: EdgeInsets.zero,

          title: Text(_getDocumentTitle(type)),

          subtitle: const Text('Not submitted'),
        ),
      ];
    }

    // Tamam returned records show karo
    return documents.map(_documentRow).toList();
  }

  // =====================================
  // GET VEHICLE IDs
  // =====================================

  List<int> get _vehicleIds {
    final ids = <int>[];

    for (final document in _documents) {
      final id = document['vehicleId'];

      if (id is int && !ids.contains(id)) {
        ids.add(id);
      }
    }

    return ids;
  }

  // =====================================
  // VEHICLE DOCUMENTS CARD
  // =====================================

  Widget _buildVehicleDocuments(int vehicleId) {
    final documents = _documents
        .where((document) => document['vehicleId'] == vehicleId)
        .toList();

    return _sectionCard(
      heading: 'VEHICLE DOCUMENTS · #$vehicleId',

      children: [for (final document in documents) _documentRow(document)],
    );
  }

  // =====================================
  // OTHER / LEGACY DOCUMENTS
  // =====================================

  List<Map<String, dynamic>> get _otherDocuments {
    const personalTypes = [
      'CNIC_FRONT',
      'CNIC_BACK',
      'IDENTITY_PHOTO',
      'LICENSE',
    ];

    return _documents
        .where(
          (document) =>
              document['vehicleId'] == null &&
              !personalTypes.contains(document['documentType']),
        )
        .toList();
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
                      'Documents & Licenses',

                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Check your submitted documents, '
                      'verification status and expiry dates.',

                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // LOADING STATE
                    if (_isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.orange,
                        ),
                      )
                    // ERROR STATE
                    else if (_errorMessage != null) ...[
                      Center(child: Text(_errorMessage!)),

                      Center(
                        child: TextButton(
                          onPressed: loadDocuments,
                          child: const Text('Retry'),
                        ),
                      ),
                    ]
                    // ACTUAL DATABASE DOCUMENTS
                    else ...[
                      // IDENTITY DOCUMENTS
                      _sectionCard(
                        heading: 'IDENTITY DOCUMENTS',

                        children: [
                          ..._personalDocumentRows('CNIC_FRONT'),

                          const Divider(color: AppColors.border),

                          ..._personalDocumentRows('CNIC_BACK'),

                          const Divider(color: AppColors.border),

                          ..._personalDocumentRows('IDENTITY_PHOTO'),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // DRIVING LICENSE
                      _sectionCard(
                        heading: 'DRIVING LICENSE',

                        children: [..._personalDocumentRows('LICENSE')],
                      ),

                      const SizedBox(height: 15),

                      // Har vehicle ke documents
                      for (final vehicleId in _vehicleIds) ...[
                        _buildVehicleDocuments(vehicleId),

                        const SizedBox(height: 15),
                      ],

                      // Vehicle ID ke baghair purane documents
                      if (_otherDocuments.isNotEmpty) ...[
                        _sectionCard(
                          heading: 'OTHER DOCUMENTS',

                          children: [
                            for (final document in _otherDocuments)
                              _documentRow(document),
                          ],
                        ),

                        const SizedBox(height: 15),
                      ],

                      // DOCUMENT COUNT
                      _sectionCard(
                        heading: 'DOCUMENT SUMMARY',

                        children: [
                          Text('${_documents.length} submitted documents'),

                          const SizedBox(height: 8),

                          const Text(
                            'Manage vehicle document uploads '
                            'from My Vehicles.',

                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // DOCUMENT SAFETY
                      _sectionCard(
                        heading: 'DOCUMENT SAFETY',

                        children: const [
                          Text(
                            'Documents are privately stored. '
                            'Offline demo approval does not '
                            'confirm government document '
                            'authenticity or ownership.',

                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                              height: 1.5,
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
