import 'package:fyp/widgets/humrah_snack_bar.dart';

import 'saved_driver_documents.dart';

import 'package:flutter/material.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';

import 'driver_document_photo_screen.dart';

class DriverDocumentsScreen extends StatefulWidget {
  // Parent se previously selected photos receive kar sakte hain
  final Map<String, String> initialPhotos;

  final String? initialLicenseNumber;
  final DateTime? initialLicenseExpiry;

  // Parent screen ko changes inform karne ke callbacks
  final ValueChanged<Map<String, String>>? onPhotosChanged;
  final void Function(String, DateTime)? onLicenseChanged;
  final ValueChanged<bool>? onChecklistChanged;

  const DriverDocumentsScreen({
    super.key,
    this.initialPhotos = const {},
    this.initialLicenseNumber,
    this.initialLicenseExpiry,
    this.onPhotosChanged,
    this.onLicenseChanged,
    this.onChecklistChanged,
  });

  @override
  State<DriverDocumentsScreen> createState() => _DriverDocumentsScreenState();
}

class _DriverDocumentsScreenState extends State<DriverDocumentsScreen> {
  // Separate model ki zaroorat nahi
  // Har document photo ka ek fixed key hai
  static const Map<String, String> _documentTitles = {
    'cnicFront': 'CNIC Front',
    'cnicBack': 'CNIC Back',
    'driverPhoto': 'Driver Photograph',
    'licenseFront': 'Driving License',
    'registrationCard': 'Registration Card',
  };

  late Map<String, String> _photos;

  late String _licenseNumber;
  DateTime? _licenseExpiry;
  final _saved = <String, Map<String, dynamic>>{};
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();

    // Existing photos ki separate copy
    _photos = Map<String, String>.from(widget.initialPhotos);

    _licenseNumber = widget.initialLicenseNumber ?? '';
    _licenseExpiry = widget.initialLicenseExpiry;
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final documents = await loadDriverDocuments();
      final keys = {
        'CNIC_FRONT': 'cnicFront',
        'CNIC_BACK': 'cnicBack',
        'IDENTITY_PHOTO': 'driverPhoto',
        'LICENSE': 'licenseFront',
        'VEHICLE_REGISTRATION': 'registrationCard',
      };
      if (!mounted) return;
      setState(() {
        _saved.clear();
        for (final document in documents) {
          final key = keys[document['documentType']];
          if (key != null) _saved.putIfAbsent(key, () => document);
        }
        final date = _saved['licenseFront']?['expiryDate'] as String?;
        _licenseExpiry = date == null ? null : DateTime.tryParse(date);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Selected document ka status check karo
  bool _hasPhoto(String key) {
    return _saved.containsKey(key) || (_photos[key] ?? '').isNotEmpty;
  }

  // Kitni required photos selected hain?
  int get _addedPhotos {
    return _documentTitles.keys.where((key) => _hasPhoto(key)).length;
  }

  // License metadata valid hai ya nahi
  bool get _licenseDetailsValid {
    final today = DateTime.now();

    final currentDate = DateTime(today.year, today.month, today.day);

    return (_saved.containsKey('licenseFront') ||
            _licenseNumber.trim().length >= 4) &&
        _licenseExpiry != null &&
        !_licenseExpiry!.isBefore(currentDate);
  }

  // Sirf document checklist complete hone ka status
  // Isse complete driver verification automatically true mat karo
  bool get _documentsComplete {
    return _addedPhotos == _documentTitles.length && _licenseDetailsValid;
  }

  // Changes parent tak bhejo
  void _notifyChanges() {
    widget.onPhotosChanged?.call(Map<String, String>.from(_photos));
    widget.onChecklistChanged?.call(_documentsComplete);
  }

  // Reusable date formatting
  String _formatDate(DateTime? date) {
    if (date == null) return 'Not added';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // License number mask karo
  String get _maskedLicenseNumber {
    final suffix = _saved['licenseFront']?['licenseNumberLastFour'];
    if (suffix is String) return '•••• $suffix';
    if (_saved.containsKey('licenseFront')) return 'On file';
    final number = _licenseNumber.trim();

    if (number.isEmpty) return 'Not added';

    final visible = number.length > 4
        ? number.substring(number.length - 4)
        : number;

    return '••••$visible';
  }

  // ==========================================
  // DOCUMENT PHOTO SCREEN OPEN KARO
  // ==========================================
  Future<void> _openDocument(String key) async {
    final document = _saved[key];
    if (document != null) {
      await openSavedDriverDocument(
        context,
        document['documentId'] as int,
        _documentTitles[key]!,
      );
      return;
    }
    if (widget.onPhotosChanged == null) {
      if (!_loading && !_failed) {
        ScaffoldMessenger.of(context).showSnackBar(
          HumrahSnackBar(
            source: 'driver_documents_screen.dart:177',
            content: Text('No saved file for this document.'),
          ),
        );
      }
      return;
    }
    final updatedPath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => DriverDocumentPhotoScreen(
          documentTitle: _documentTitles[key]!,
          initialPath: _photos[key],
        ),
      ),
    );

    // User ne cancel kiya
    if (!mounted || updatedPath == null) return;

    setState(() {
      _photos[key] = updatedPath;
    });

    _notifyChanges();
  }

  // ==========================================
  // EDIT LICENSE DETAILS
  // ==========================================
  Future<void> _editLicenseDetails() async {
    var draftText = _licenseNumber;

    DateTime? selectedExpiry = _licenseExpiry;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Driving License Details'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: draftText,
                      onChanged: (value) => draftText = value,
                      maxLength: 30,
                      decoration: const InputDecoration(
                        labelText: 'License Number',
                        hintText: 'Enter license number',
                      ),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final today = DateTime.now();

                        final initialDate =
                            selectedExpiry != null &&
                                selectedExpiry!.isAfter(today)
                            ? selectedExpiry!
                            : today.add(const Duration(days: 365));

                        final date = await showDatePicker(
                          context: dialogContext,
                          initialDate: initialDate,
                          firstDate: today,
                          lastDate: DateTime(today.year + 20, 12, 31),
                        );

                        if (date != null && context.mounted) {
                          updateDialog(() {
                            selectedExpiry = date;
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        selectedExpiry == null
                            ? 'Select Expiry Date'
                            : _formatDate(selectedExpiry),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    final number = draftText.trim();

                    if (number.length < 4 || selectedExpiry == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        HumrahSnackBar(
                          source: 'driver_documents_screen.dart:284',
                          content: Text('Enter license number and expiry'),
                        ),
                      );
                      return;
                    }

                    final today = DateTime.now();

                    final dateOnly = DateTime(
                      today.year,
                      today.month,
                      today.day,
                    );

                    if (selectedExpiry!.isBefore(dateOnly)) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        HumrahSnackBar(
                          source: 'driver_documents_screen.dart:302',
                          content: Text('License expiry cannot be in the past'),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'number': number,
                      'expiry': selectedExpiry,
                    });
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      _licenseNumber = result['number'] as String;
      _licenseExpiry = result['expiry'] as DateTime;
    });

    widget.onLicenseChanged?.call(_licenseNumber, _licenseExpiry!);

    _notifyChanges();
  }

  // ==========================================
  // REUSABLE SECTION CARD
  // ==========================================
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

  // ==========================================
  // REUSABLE DOCUMENT ROW
  // ==========================================
  Widget _documentRow(String key) {
    final bool added = _hasPhoto(key);

    return InkWell(
      onTap: () => _openDocument(key),

      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),

        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _documentTitles[key]!.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    _loading
                        ? 'Loading…'
                        : _failed
                        ? 'Unavailable'
                        : (_saved[key]?['verificationStatus'] as String? ??
                              (added ? 'On file' : 'Not added')),
                    style: TextStyle(
                      color: added ? const Color(0xFF20816B) : AppColors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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

  // License metadata ka reusable display row
  Widget _licenseDetail(String label, String value) {
    return InkWell(
      onTap: widget.onLicenseChanged == null
          ? () => _openDocument('licenseFront')
          : _editLicenseDetails,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: AppColors.grey, fontSize: 11),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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
                      'Documents & Licenses',
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Check document status, expiry, and '
                      'permitted replacements.',
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),

                    const SizedBox(height: 15),

                    if (_failed)
                      TextButton(
                        onPressed: _loadDocuments,
                        child: const Text('Unable to load documents. Retry'),
                      ),
                    // IDENTITY DOCUMENTS
                    _sectionCard(
                      heading: 'IDENTITY DOCUMENTS',
                      children: [
                        _documentRow('cnicFront'),
                        _documentRow('cnicBack'),
                        _documentRow('driverPhoto'),
                      ],
                    ),

                    const SizedBox(height: 15),

                    ContactActionTile(
                      title: 'View Identity Document',
                      subtitle: 'CNIC front · View saved file',
                      onTap: () => _openDocument('cnicFront'),
                    ),

                    const SizedBox(height: 15),

                    // DRIVING LICENSE
                    _sectionCard(
                      heading: 'DRIVING LICENSE',
                      children: [
                        _licenseDetail('LICENSE NUMBER', _maskedLicenseNumber),
                        _licenseDetail(
                          'EXPIRY DATE',
                          _formatDate(_licenseExpiry),
                        ),
                        _documentRow('licenseFront'),
                      ],
                    ),

                    const SizedBox(height: 15),

                    ContactActionTile(
                      title: 'View License Document',
                      subtitle: 'License front · View saved file',
                      onTap: () => _openDocument('licenseFront'),
                    ),

                    const SizedBox(height: 15),

                    // VEHICLE REGISTRATION
                    _sectionCard(
                      heading: 'VEHICLE DOCUMENTS',
                      children: [_documentRow('registrationCard')],
                    ),

                    const SizedBox(height: 15),

                    ContactActionTile(
                      title: 'View Vehicle Document',
                      subtitle: 'Registration document and status',
                      onTap: () => _openDocument('registrationCard'),
                    ),

                    const SizedBox(height: 15),

                    // OVERALL DOCUMENT CHECKLIST
                    _sectionCard(
                      heading: 'DOCUMENT CHECKLIST',
                      children: [
                        Text(
                          '$_addedPhotos of '
                          '${_documentTitles.length} '
                          'required photos added',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.black,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          _licenseDetailsValid
                              ? 'License details complete'
                              : 'License details incomplete',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.grey,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          _documentsComplete
                              ? 'Document checklist complete'
                              : 'Required documents are missing',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _documentsComplete
                                ? const Color(0xFF20816B)
                                : AppColors.orange,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // DOCUMENT SAFETY INFORMATION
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
                            'Document safety',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),

                          SizedBox(height: 8),

                          Text(
                            'Selected images are used for '
                            'offline demo validation. '
                            'They do not establish document '
                            'authenticity or identity ownership.',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 12,
                              height: 1.5,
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
    );
  }
}
