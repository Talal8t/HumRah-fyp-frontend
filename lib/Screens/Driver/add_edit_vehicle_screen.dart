import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_vehicle_service.dart';

class AddEditVehicleScreen extends StatefulWidget {
  // Null ka matlab Add, value ho to Edit
  final Map<String, dynamic>? initialVehicle;

  // Duplicate registration rokne ke liye
  final List<String> existingRegistrations;

  const AddEditVehicleScreen({
    super.key,
    this.initialVehicle,
    this.existingRegistrations = const [],
  });

  @override
  State<AddEditVehicleScreen> createState() => _AddEditVehicleScreenState();
}

class _AddEditVehicleScreenState extends State<AddEditVehicleScreen> {
  // ==========================================
  // BACKEND SERVICES
  // ==========================================

  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final vehicleService = DriverVehicleService(protectedApi: protectedApi);

  // ==========================================
  // FORM CONTROLLERS
  // ==========================================

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _registration;
  late final TextEditingController _color;
  late final TextEditingController _capacity;
  late final TextEditingController _authority;

  String? _vehicleType;

  bool _isSaving = false;
  bool _saveUncertain = false;

  // Check karo vehicle add ho rahi hai ya edit
  bool get _isEditing => widget.initialVehicle != null;

  // ==========================================
  // INITIALIZE FORM
  // ==========================================

  @override
  void initState() {
    super.initState();

    final vehicle = widget.initialVehicle ?? {};

    // Backend se received values prefill karo
    _make = TextEditingController(text: vehicle['make']?.toString() ?? '');

    _model = TextEditingController(text: vehicle['model']?.toString() ?? '');

    _year = TextEditingController(text: vehicle['modelYear']?.toString() ?? '');

    _registration = TextEditingController(
      text: vehicle['registrationNumber']?.toString() ?? '',
    );

    _color = TextEditingController(text: vehicle['color']?.toString() ?? '');

    _capacity = TextEditingController(
      text: vehicle['passengerCapacity']?.toString() ?? '',
    );

    _authority = TextEditingController(
      text: vehicle['registrationAuthority']?.toString() ?? '',
    );

    final type = vehicle['vehicleType'];

    // Backend ke supported vehicle types
    if (type == 'Car' || type == 'Motorcycle') {
      _vehicleType = type as String;
    }
  }

  // ==========================================
  // TEXT VALIDATION
  // ==========================================

  String? _validateText(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  // ==========================================
  // MODEL YEAR VALIDATION
  // ==========================================

  String? _validateYear(String? value) {
    final year = int.tryParse((value ?? '').trim());

    // Backend next year model bhi accept karta hai
    final maximumYear = DateTime.now().toUtc().year + 1;

    if (year == null || year < 1980 || year > maximumYear) {
      return 'Enter a year from 1980 to $maximumYear';
    }

    return null;
  }

  // ==========================================
  // PASSENGER CAPACITY VALIDATION
  // ==========================================

  String? _validateCapacity(String? value) {
    final capacity = int.tryParse((value ?? '').trim());

    if (capacity == null || capacity < 1 || capacity > 20) {
      return 'Enter capacity between 1 and 20';
    }

    // Motorcycle par sirf aik passenger allowed hai
    if (_vehicleType == 'Motorcycle' && capacity != 1) {
      return 'Motorcycle allows one passenger';
    }

    return null;
  }

  // ==========================================
  // REGISTRATION NORMALIZATION
  // ==========================================

  String _normalizeRegistration(String value) {
    return value.trim().replaceAll('-', '').replaceAll(' ', '').toUpperCase();
  }

  // ==========================================
  // REGISTRATION VALIDATION
  // ==========================================

  String? _validateRegistration(String? value) {
    // Edit ke waqt registration change nahi hogi
    if (_isEditing) return null;

    final registration = (value ?? '').trim();

    final normalized = _normalizeRegistration(registration);

    if (normalized.isEmpty || registration.length > 30) {
      return 'Enter a valid registration number';
    }

    // Existing registrations ke saath compare karo
    final duplicate = widget.existingRegistrations.any(
      (number) => _normalizeRegistration(number) == normalized,
    );

    if (duplicate) {
      return 'Vehicle registration already exists';
    }

    return null;
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // SAVE VEHICLE
  // ==========================================

  Future<void> _saveVehicle() async {
    // Multiple requests prevent karo
    if (_isSaving || _saveUncertain) return;

    // Form validate karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Keyboard close karo
    FocusScope.of(context).unfocus();

    // Add aur Edit dono ke common fields
    final data = <String, dynamic>{
      'vehicleType': _vehicleType,

      'make': _make.text.trim(),

      'model': _model.text.trim(),

      'modelYear': int.parse(_year.text.trim()),

      'color': _color.text.trim(),

      'passengerCapacity': int.parse(_capacity.text.trim()),
    };

    int? vehicleId;

    // ========================================
    // EDIT EXISTING VEHICLE
    // ========================================

    if (_isEditing) {
      final vehicle = widget.initialVehicle!;

      final id = vehicle['vehicleId'];

      final rowVersion = vehicle['rowVersion'];

      // Actual database ID required hai
      if (id is! int || id <= 0) {
        _showMessage('Invalid vehicle ID.');
        return;
      }

      // Latest RowVersion required hai
      if (rowVersion is! String || rowVersion.isEmpty) {
        _showMessage('Vehicle version unavailable. Refresh first.');
        return;
      }

      // SQL Server RowVersion 8 bytes hoti hai
      try {
        if (base64Decode(rowVersion).length != 8) {
          throw FormatException('Invalid vehicle version.');
        }
      } catch (_) {
        _showMessage('Invalid vehicle version.');
        return;
      }

      vehicleId = id;

      // Backend ko original version send karo
      data['rowVersion'] = rowVersion;
    } else {
      // ========================================
      // REGISTER NEW VEHICLE
      // ========================================

      data['registrationNumber'] = _registration.text.trim().toUpperCase();

      final authority = _authority.text.trim();

      data['registrationAuthority'] = authority.isEmpty ? null : authority;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (_isEditing) {
        // Existing vehicle update karo
        await vehicleService.updateVehicle(vehicleId!, data);
      } else {
        // New vehicle database mein register karo
        await vehicleService.registerVehicle(data);
      }

      if (!mounted) return;

      _showMessage(
        _isEditing
            ? 'Vehicle updated successfully.'
            : 'Vehicle registered. Please upload documents.',
      );

      // Parent screen actual backend data reload karegi
      Navigator.pop(context, true);
    } on StateError catch (e) {
      if (!mounted) return;

      // Backend validation ya conflict message
      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;

      // Confirm nahi hua ke database save hui ya nahi
      setState(() {
        _saveUncertain = true;
      });

      _showMessage(
        'Unable to confirm vehicle save. '
        'Go back and refresh your vehicles.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // VEHICLE TYPE DROPDOWN
  // ==========================================

  Widget _buildVehicleType() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Vehicle Type *',

          style: TextStyle(
            color: AppColors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        DropdownButtonFormField<String>(
          initialValue: _vehicleType,

          isExpanded: true,

          decoration: InputDecoration(
            hintText: 'Select vehicle type',
            filled: true,
            fillColor: Colors.white,

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),

              borderSide: const BorderSide(color: AppColors.border),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),

              borderSide: const BorderSide(color: AppColors.orange),
            ),
          ),

          items: const [
            DropdownMenuItem(value: 'Car', child: Text('Car')),

            DropdownMenuItem(value: 'Motorcycle', child: Text('Motorcycle')),
          ],

          onChanged: _isSaving || _saveUncertain
              ? null
              : (value) {
                  setState(() {
                    _vehicleType = value;

                    // Motorcycle ki capacity fix hai
                    if (value == 'Motorcycle') {
                      _capacity.text = '1';
                    }
                  });
                },

          validator: (value) {
            if (value == null) {
              return 'Select vehicle type';
            }

            return null;
          },
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  // ==========================================
  // REUSABLE TEXT FIELD
  // ==========================================

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool numeric = false,
    int maxLength = 40,
    bool readOnly = false,
    bool requiredField = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          requiredField ? '$label *' : label,

          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        TextFormField(
          controller: controller,

          readOnly: readOnly,

          enabled: !_isSaving && !_saveUncertain,

          keyboardType: numeric ? TextInputType.number : TextInputType.text,

          inputFormatters: [
            if (numeric) FilteringTextInputFormatter.digitsOnly,

            LengthLimitingTextInputFormatter(maxLength),
          ],

          decoration: InputDecoration(
            hintText: hint,

            hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),

            filled: true,

            fillColor: readOnly ? AppColors.cream : Colors.white,

            isDense: true,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),

              borderSide: const BorderSide(color: AppColors.border),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),

              borderSide: const BorderSide(color: AppColors.orange),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),

              borderSide: const BorderSide(color: Colors.red),
            ),
          ),

          validator: validator,
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  // ==========================================
  // VEHICLE FORM CARD
  // ==========================================

  Widget _buildVehicleForm() {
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
          // VEHICLE TYPE
          _buildVehicleType(),

          // MAKE
          _field(
            label: 'Make',
            hint: 'Enter make',
            controller: _make,
            maxLength: 50,
            validator: _validateText,
          ),

          // MODEL
          _field(
            label: 'Model',
            hint: 'Enter model',
            controller: _model,
            maxLength: 50,
            validator: _validateText,
          ),

          // MODEL YEAR
          _field(
            label: 'Year',
            hint: 'Enter year',
            controller: _year,
            numeric: true,
            maxLength: 4,
            validator: _validateYear,
          ),

          // REGISTRATION NUMBER
          _field(
            label: 'Registration Number',
            hint: 'Enter registration number',
            controller: _registration,
            maxLength: 30,
            validator: _validateRegistration,

            // Edit ke waqt change nahi kar sakte
            readOnly: _isEditing,
          ),

          // REGISTRATION AUTHORITY
          _field(
            label: 'Registration Authority',
            hint: 'Punjab',
            controller: _authority,
            maxLength: 100,
            requiredField: false,
            readOnly: _isEditing,
            validator: (value) => null,
          ),

          // COLOR
          _field(
            label: 'Color',
            hint: 'Enter color',
            controller: _color,
            maxLength: 30,
            validator: _validateText,
          ),

          // PASSENGER CAPACITY
          _field(
            label: 'Passenger Capacity',
            hint: 'Enter passenger capacity',
            controller: _capacity,
            numeric: true,
            maxLength: 2,
            validator: _validateCapacity,

            // Motorcycle capacity 1 hi rahegi
            readOnly: _vehicleType == 'Motorcycle',
          ),

          Text(
            _vehicleType == 'Motorcycle'
                ? 'Motorcycle allows one passenger.'
                : 'Passenger seats excluding the driver.',

            style: const TextStyle(color: AppColors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INFORMATION CARD
  // ==========================================

  Widget _buildInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),

        borderRadius: BorderRadius.circular(17),

        border: Border.all(color: AppColors.border),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline, color: AppColors.orange, size: 22),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              _isEditing
                  ? 'Changing vehicle identity or '
                        'capacity may require verification again.'
                  : 'After saving your vehicle, upload '
                        'its registration document and '
                        'Front, Rear and Side photos.',

              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    // Controllers ki memory release karo
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _registration.dispose();
    _color.dispose();
    _capacity.dispose();
    _authority.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              // TOP BAR
              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: false,

                onMenuTap: () {
                  if (!_isSaving) {
                    Navigator.pop(context);
                  }
                },

                onSafetyTap: () {
                  if (_isSaving) {
                    return;
                  }
                  HumRahTopBar.openSafetyCentre(context);
                },
              ),

              // SCROLLABLE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          _isEditing ? 'Edit Vehicle' : 'Add Vehicle',

                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          _isEditing
                              ? 'Update your registered '
                                    'vehicle information.'
                              : 'Save vehicle information '
                                    'before submitting documents '
                                    'for verification.',

                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),

                        const SizedBox(height: 15),

                        // VEHICLE FORM
                        _buildVehicleForm(),

                        const SizedBox(height: 15),

                        // DOCUMENTS INFORMATION
                        _buildInformationCard(),

                        // UNCERTAIN SAVE WARNING
                        if (_saveUncertain) ...[
                          const SizedBox(height: 15),

                          const Text(
                            'Unable to confirm the save. '
                            'Return to My Vehicles and '
                            'check the latest information.',

                            style: TextStyle(fontSize: 12, color: Colors.red),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ======================================
        // STICKY SAVE BUTTON
        // ======================================
        bottomNavigationBar: SafeArea(
          top: false,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

            child: SizedBox(
              height: 54,
              width: double.infinity,

              child: ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : _saveUncertain
                    ? () => Navigator.pop(context)
                    : _saveVehicle,

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: _isSaving
                    // API request progress
                    ? const SizedBox(
                        width: 22,
                        height: 22,

                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _saveUncertain
                            ? 'Go Back and Refresh'
                            : _isEditing
                            ? 'Save Vehicle Changes'
                            : 'Save Vehicle',

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
