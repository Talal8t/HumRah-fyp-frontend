import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/image_picker.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/contact_action_tile.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fyp/screens/driver/vehicles/vehicle_photos_screen.dart';
import 'package:fyp/screens/driver/verification/driver_document_photo_screen.dart';

class AddEditVehicleScreen extends StatefulWidget {
  // Null ka matlab Add; value ho to Edit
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
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _registration;
  late final TextEditingController _color;
  late final TextEditingController _capacity;

  Map<String, String> _photos = {};
  String? _registrationPhoto;

  bool get _isEditing => widget.initialVehicle != null;

  @override
  void initState() {
    super.initState();

    // Existing values ko edit form mein prefill karo
    final vehicle = widget.initialVehicle ?? {};

    _make = TextEditingController(text: vehicle['make']?.toString() ?? '');
    _model = TextEditingController(text: vehicle['model']?.toString() ?? '');
    _year = TextEditingController(text: vehicle['year']?.toString() ?? '');
    _registration = TextEditingController(
      text: vehicle['registration']?.toString() ?? '',
    );
    _color = TextEditingController(text: vehicle['color']?.toString() ?? '');
    _capacity = TextEditingController(
      text: vehicle['capacity']?.toString() ?? '',
    );

    // Photos ki copy banao
    _photos = Map<String, String>.from(vehicle['photos'] ?? <String, String>{});

    _registrationPhoto = vehicle['registrationPhoto'] as String?;
  }

  @override
  void dispose() {
    // Controllers ki memory release karo
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _registration.dispose();
    _color.dispose();
    _capacity.dispose();
    super.dispose();
  }

  // Generic form field: label aur controller change honge
  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool numeric = false,
    int maxLength = 40,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label *',
          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        TextFormField(
          controller: controller,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          inputFormatters: [
            if (numeric) FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(maxLength),
          ],
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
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

  // Make, Model aur Color ki common validation
  String? _validateText(String? value) {
    if ((value ?? '').trim().length < 2) {
      return 'Enter at least 2 characters';
    }
    return null;
  }

  String? _validateYear(String? value) {
    final year = int.tryParse(value ?? '');
    final currentYear = DateTime.now().year;

    if (year == null || year < 1980 || year > currentYear) {
      return 'Enter a year from 1980 to $currentYear';
    }
    return null;
  }

  String? _validateCapacity(String? value) {
    final capacity = int.tryParse(value ?? '');

    if (capacity == null || capacity < 1 || capacity > 20) {
      return 'Enter a capacity between 1 and 20';
    }
    return null;
  }

  String? _validateRegistration(String? value) {
    final registration = (value ?? '').trim().toUpperCase();

    if (!RegExp(r'^[A-Z0-9 -]{4,20}$').hasMatch(registration)) {
      return 'Enter a valid registration number';
    }

    // Kisi doosri saved vehicle ka registration duplicate na ho
    final duplicate = widget.existingRegistrations.any(
      (number) => number.trim().toUpperCase() == registration,
    );

    if (duplicate) {
      return 'Vehicle registration already exists';
    }

    return null;
  }

  // Exactly 3 vehicle photos select karne ka flow
  Future<void> _openVehiclePhotos() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => VehiclePhotosScreen(initialPhotos: _photos),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _photos = result;
    });
  }

  // Vehicle ke liye ek registration photo
  Future<void> _selectRegistration() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => DriverDocumentPhotoScreen(
          documentTitle: 'Vehicle Registration',
          initialPath: _registrationPhoto,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _registrationPhoto = result;
    });
  }

  bool get _hasThreePhotos {
    return [
      'front',
      'rear',
      'side',
    ].every((key) => (_photos[key] ?? '').isNotEmpty);
  }

  void _saveVehicle() {
    // Sabse pehle input fields validate karo
    if (!_formKey.currentState!.validate()) return;

    // Exactly 3 vehicle photos required hain
    if (!_hasThreePhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add Front, Rear and Side vehicle photos'),
        ),
      );
      return;
    }

    // Ek registration photo bhi required hai
    if (_registrationPhoto == null || _registrationPhoto!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add the vehicle registration document'),
        ),
      );
      return;
    }

    // Bina model class ke result Map mein return karo
    final vehicle = <String, dynamic>{
      'make': _make.text.trim(),
      'model': _model.text.trim(),
      'year': int.parse(_year.text.trim()),
      'registration': _registration.text.trim().toUpperCase(),
      'color': _color.text.trim(),
      'capacity': int.parse(_capacity.text.trim()),
      'photos': Map<String, String>.from(_photos),
      'registrationPhoto': _registrationPhoto!,
    };

    Navigator.pop(context, vehicle);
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
                            ? 'Update your registered vehicle information.'
                            : 'Add vehicle information for the '
                                  'HumRah offline demo.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // FIGMA VEHICLE FORM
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
                            _field(
                              label: 'Make',
                              hint: 'Enter make',
                              controller: _make,
                              validator: _validateText,
                            ),
                            _field(
                              label: 'Model',
                              hint: 'Enter model',
                              controller: _model,
                              validator: _validateText,
                            ),
                            _field(
                              label: 'Year',
                              hint: 'Enter year',
                              controller: _year,
                              numeric: true,
                              maxLength: 4,
                              validator: _validateYear,
                            ),
                            _field(
                              label: 'Registration number',
                              hint: 'Enter registration number',
                              controller: _registration,
                              validator: _validateRegistration,
                              maxLength: 20,
                            ),
                            _field(
                              label: 'Color',
                              hint: 'Enter color',
                              controller: _color,
                              validator: _validateText,
                            ),
                            _field(
                              label: 'Passenger capacity',
                              hint: 'Enter passenger capacity',
                              controller: _capacity,
                              numeric: true,
                              maxLength: 2,
                              validator: _validateCapacity,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      ContactActionTile(
                        title: 'Capture Vehicle Photos',
                        subtitle: _hasThreePhotos
                            ? '3 of 3 photos added'
                            : 'Front · Rear · Side',
                        onTap: _openVehiclePhotos,
                      ),

                      const SizedBox(height: 15),

                      AppImageUploadField(
                        title: 'Vehicle Registration',

                        // Pehle se selected photo ho to preview dikhao
                        image: _registrationPhoto == null
                            ? null
                            : XFile(_registrationPhoto!),

                        // Existing camera/gallery navigation
                        onTap: _selectRegistration,
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'All required fields and images must be '
                        'present before saving. Offline validation '
                        'does not confirm ownership or authenticity.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Figma sticky Save button
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _saveVehicle,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _isEditing ? 'Save Vehicle Changes' : 'Save Vehicle',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
