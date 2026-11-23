import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';
import '../../widgets/image_picker.dart';

class DriverVerificationScreen extends StatefulWidget {
  const DriverVerificationScreen({super.key});

  @override
  State<DriverVerificationScreen> createState() =>
      _DriverVerificationScreenState();
}

class _DriverVerificationScreenState extends State<DriverVerificationScreen> {
  int currentStep = 0;

  // Har step ki alag form validation
  final formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  // STEP 1: IDENTITY
  final cnicController = TextEditingController();

  // STEP 2: DRIVING LICENSE
  final licenseController = TextEditingController();
  DateTime? expiryDate;

  // STEP 3: VEHICLE
  String? vehicleType;

  final yearController = TextEditingController();
  final makeController = TextEditingController();
  final modelController = TextEditingController();
  final registrationController = TextEditingController();
  final colorController = TextEditingController();

  // Tamam selected photos yahan store hongi
  final Map<String, XFile?> images = {};

  // ============================================
  // IMAGE PICKER
  // ============================================

  Future<void> pickPhoto(String key) async {
    // User camera ya gallery select karega
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.orange,
                ),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(sheetContext, ImageSource.camera);
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.orange,
                ),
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

    if (!mounted || source == null) return;

    try {
      final XFile? photo = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );

      if (!mounted || photo == null) return;

      setState(() {
        // Selected image existing custom widget ko milegi
        images[key] = photo;
      });
    } catch (e) {
      if (!mounted) return;

      showMessage('Unable to select image');
    }
  }

  // ============================================
  // REUSABLE TEXT FIELD
  // ============================================

  Widget buildField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return AppTextField(
      label: label,
      hint: hint,
      controller: controller,
      keyboardType: keyboardType,
      validator:
          validator ??
          (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter $label';
            }
            return null;
          },
    );
  }

  // Do fields ek row mein show karo
  Widget twoColumns(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      HumrahSnackBar(
        source: 'driververification.dart:151',
        content: Text(message),
      ),
    );
  }

  // ============================================
  // DRIVING LICENSE EXPIRY DATE
  // ============================================

  Future<void> selectExpiryDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime(DateTime.now().year + 20),
    );

    if (!mounted || selected == null) return;

    setState(() {
      expiryDate = selected;
    });
  }

  // ============================================
  // STEP VALIDATION + NAVIGATION
  // ============================================

  bool submitting = false;

  void nextStep() {
    if (submitting) return;
    // Current form ke fields validate karo
    if (!formKeys[currentStep].currentState!.validate()) {
      return;
    }

    List<String> requiredImages = [];

    if (currentStep == 0) {
      // Identity ki teen images required hain
      requiredImages = ['cnicFront', 'cnicBack', 'driverPhoto'];
    } else if (currentStep == 1) {
      // Driving license expiry mandatory hai
      if (expiryDate == null) {
        showMessage('Please select licence expiry date');
        return;
      }

      requiredImages = ['licenseFront', 'licenseBack'];
    } else {
      // Sirf ek registration document
      // Aur exactly 3 vehicle images
      requiredImages = [
        'registrationDocument',
        'vehicleFront',
        'vehicleRear',
        'vehicleSide',
      ];
    }

    // Required images ko validate karo
    for (final String key in requiredImages) {
      if (images[key] == null) {
        showMessage('Please select all required photos');
        return;
      }
    }

    if (currentStep < 2) {
      // Agla verification step kholo
      setState(() {
        currentStep++;
      });
    } else {
      _submitVerification();
    }
  }

  Future<void> _submitVerification() async {
    setState(() => submitting = true);
    try {
      // Backend ke do zaroori fields purane form mein nahi hain.
      final details = await showDialog<Map<String, String>>(
        context: context,
        builder: (_) => const _VerificationDetailsDialog(),
      );
      if (details == null || !mounted) return;
      const imageFields = {
        'CnicFront': 'cnicFront',
        'CnicBack': 'cnicBack',
        'IdentityPhoto': 'driverPhoto',
        'DrivingLicenseImage': 'licenseFront',
        'VehicleRegistrationDocument': 'registrationDocument',
        'VehicleFrontPhoto': 'vehicleFront',
        'VehicleRearPhoto': 'vehicleRear',
        'VehicleSidePhoto': 'vehicleSide',
      };
      final files = <http.MultipartFile>[];
      for (final field in imageFields.entries) {
        final image = images[field.value];
        if (image == null) {
          showMessage('Please select all required photos');
          return;
        }
        files.add(
          http.MultipartFile.fromBytes(
            field.key,
            await image.readAsBytes(),
            filename: image.name,
          ),
        );
      }
      final response = await HumrahApi.instance.upload(
        '/api/driver-verification/submit',
        {
          ...details,
          'CnicNumber': cnicController.text.trim(),
          'LicenseNumber': licenseController.text.trim(),
          'LicenseExpiryDate': expiryDate!.toIso8601String().split('T').first,
          'Make': makeController.text.trim(),
          'Model': modelController.text.trim(),
          'ModelYear': yearController.text.trim(),
          'Color': colorController.text.trim(),
          'RegistrationNumber': registrationController.text.trim(),
        },
        files,
      );
      if (!mounted) return;
      if (response is Map && response['driverVerified'] == true) {
        Navigator.pop(context, true);
      } else {
        showMessage('Verification is not confirmed yet.');
      }
    } catch (error) {
      if (mounted) {
        showMessage(
          error is ApiException
              ? error.message
              : 'Unable to submit verification.',
        );
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    } else {
      // User verification incomplete chhor raha hai
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    cnicController.dispose();
    licenseController.dispose();
    yearController.dispose();
    makeController.dispose();
    modelController.dispose();
    registrationController.dispose();
    colorController.dispose();
    super.dispose();
  }

  // ============================================
  // STEP 1 — IDENTITY
  // ============================================

  Widget buildIdentityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Identity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.orange,
          ),
        ),

        const SizedBox(height: 16),

        buildField(
          'CNIC Number',
          '12345-1234567-1',
          cnicController,
          keyboardType: TextInputType.number,
          validator: (value) {
            // CNIC se dashes aur spaces hatao
            final number = (value ?? '')
                .replaceAll('-', '')
                .replaceAll(' ', '');

            // Pakistan CNIC mein 13 digits hoti hain
            if (!RegExp(r'^\d{13}$').hasMatch(number)) {
              return 'Enter a valid 13-digit CNIC';
            }

            return null;
          },
        ),

        const SizedBox(height: 16),

        twoColumns(
          AppImageUploadField(
            title: 'CNIC Front',
            image: images['cnicFront'],
            onTap: () => pickPhoto('cnicFront'),
          ),
          AppImageUploadField(
            title: 'CNIC Back',
            image: images['cnicBack'],
            onTap: () => pickPhoto('cnicBack'),
          ),
        ),

        const SizedBox(height: 16),

        AppImageUploadField(
          title: 'Driver Picture',
          image: images['driverPhoto'],
          onTap: () => pickPhoto('driverPhoto'),
        ),
      ],
    );
  }

  // ============================================
  // STEP 2 — DRIVING LICENSE
  // ============================================

  Widget buildLicenseStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Driving License',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.orange,
          ),
        ),

        const SizedBox(height: 16),

        buildField('License Number', 'Enter licence number', licenseController),

        const SizedBox(height: 16),

        const Text(
          'Expiry Date *',
          style: TextStyle(
            color: AppColors.grey,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        InkWell(
          onTap: selectExpiryDate,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  expiryDate == null
                      ? 'Select expiry date'
                      : '${expiryDate!.day}/'
                            '${expiryDate!.month}/'
                            '${expiryDate!.year}',
                  style: const TextStyle(fontSize: 14, color: AppColors.grey),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.orange,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        twoColumns(
          AppImageUploadField(
            title: 'License Front',
            image: images['licenseFront'],
            onTap: () => pickPhoto('licenseFront'),
          ),
          AppImageUploadField(
            title: 'License Back',
            image: images['licenseBack'],
            onTap: () => pickPhoto('licenseBack'),
          ),
        ),
      ],
    );
  }

  // ============================================
  // STEP 3 — VEHICLE INFORMATION
  // ============================================

  Widget buildVehicleStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vehicle Information',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.orange,
          ),
        ),

        const SizedBox(height: 16),

        // VEHICLE TYPE + YEAR
        twoColumns(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Vehicle Type *',
                style: TextStyle(fontSize: 13, color: AppColors.grey),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: vehicleType,
                isExpanded: true,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
                hint: const Text('Select type'),
                items: ['Car', 'SUV', 'Van / MPV'].map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    vehicleType = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Select type';
                  }
                  return null;
                },
              ),
            ],
          ),

          buildField(
            'Year',
            '2021',
            yearController,
            keyboardType: TextInputType.number,
            validator: (value) {
              final year = int.tryParse((value ?? '').trim());

              if (year == null || year < 1980 || year > DateTime.now().year) {
                return 'Invalid year';
              }

              return null;
            },
          ),
        ),

        const SizedBox(height: 16),

        // MAKE + MODEL
        twoColumns(
          buildField('Make', 'Honda', makeController),
          buildField('Model', 'Civic', modelController),
        ),

        const SizedBox(height: 16),

        // REGISTRATION + COLOR
        twoColumns(
          buildField('Registration Number', 'ABC-123', registrationController),
          buildField('Color', 'White', colorController),
        ),

        const SizedBox(height: 30),

        // VEHICLE DOCUMENTS
        const Text(
          'Vehicle Documents',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.orange,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Upload one clear registration card '
          'or registration book photo.',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 16),

        // Sirf EK registration document
        AppImageUploadField(
          title: 'Registration Document',
          image: images['registrationDocument'],
          onTap: () => pickPhoto('registrationDocument'),
        ),

        const SizedBox(height: 30),

        // VEHICLE PHOTOS
        const Text(
          'Vehicle Photos',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.orange,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Upload clear Front, Rear and Side '
          'photos of your vehicle.',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 16),

        twoColumns(
          AppImageUploadField(
            title: 'Front View',
            image: images['vehicleFront'],
            onTap: () => pickPhoto('vehicleFront'),
          ),
          AppImageUploadField(
            title: 'Rear View',
            image: images['vehicleRear'],
            onTap: () => pickPhoto('vehicleRear'),
          ),
        ),

        const SizedBox(height: 16),

        AppImageUploadField(
          title: 'Side View',
          image: images['vehicleSide'],
          onTap: () => pickPhoto('vehicleSide'),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  // ============================================
  // STEPPER CIRCLE WIDGET
  // ============================================

  Widget buildStepCircle(int index, String title) {
    final bool completed = currentStep > index;
    final bool active = currentStep == index;

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active || completed ? AppColors.orange : AppColors.border,
          ),
          child: completed
              ? const Icon(Icons.check, color: Colors.white, size: 17)
              : Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: active ? Colors.white : AppColors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),

        const SizedBox(height: 5),

        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: active ? AppColors.orange : AppColors.grey,
          ),
        ),
      ],
    );
  }

  // ============================================
  // THREE STEP HEADER
  // ============================================

  Widget buildStepper() {
    return Row(
      children: [
        Expanded(child: buildStepCircle(0, 'Identity')),

        Container(
          width: 20,
          height: 2,
          color: currentStep > 0 ? AppColors.orange : AppColors.border,
        ),

        Expanded(child: buildStepCircle(1, 'Documents')),

        Container(
          width: 20,
          height: 2,
          color: currentStep > 1 ? AppColors.orange : AppColors.border,
        ),

        Expanded(child: buildStepCircle(2, 'Vehicle')),
      ],
    );
  }

  // ============================================
  // COMPLETE VERIFICATION SCREEN UI
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // FIXED HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: previousStep,
                    icon: const Icon(Icons.arrow_back),
                  ),

                  Row(
                    children: [
                      const Icon(
                        Icons.handshake_outlined,
                        color: AppColors.orange,
                        size: 64,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Hum',
                                    style: TextStyle(color: AppColors.black),
                                  ),
                                  TextSpan(
                                    text: 'Rah',
                                    style: TextStyle(color: AppColors.orange),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const Text(
                              'Different people. '
                              'One shared journey.',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Driver Verification',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Complete your driver and vehicle '
                    'details before you can offer rides.',
                    style: TextStyle(fontSize: 14, color: AppColors.grey),
                  ),

                  const SizedBox(height: 18),

                  buildStepper(),

                  const SizedBox(height: 8),
                ],
              ),
            ),

            const Divider(height: 1),

            // SCROLLABLE FORM
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(currentStep),
                padding: const EdgeInsets.all(24),

                child: Form(
                  key: formKeys[currentStep],

                  child: currentStep == 0
                      ? buildIdentityStep()
                      : currentStep == 1
                      ? buildLicenseStep()
                      : buildVehicleStep(),
                ),
              ),
            ),

            // STICKY BOTTOM CTA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: AppColors.cream,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: currentStep == 2
                    ? 'Complete Offline Verification'
                    : 'Continue',
                height: 48,
                onPressed: nextStep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationDetailsDialog extends StatefulWidget {
  const _VerificationDetailsDialog();

  @override
  State<_VerificationDetailsDialog> createState() =>
      _VerificationDetailsDialogState();
}

class _VerificationDetailsDialogState
    extends State<_VerificationDetailsDialog> {
  final authority = TextEditingController();
  final capacity = TextEditingController();
  final form = GlobalKey<FormState>();

  @override
  void dispose() {
    authority.dispose();
    capacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Vehicle details'),
      content: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: authority,
              decoration: const InputDecoration(
                labelText: 'Registration authority',
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: capacity,
              decoration: const InputDecoration(
                labelText: 'Passenger capacity',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                final seats = int.tryParse((value ?? '').trim());
                return seats == null || seats < 1 || seats > 20
                    ? 'Enter 1 to 20'
                    : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            Navigator.pop(context, {
              'RegistrationAuthority': authority.text.trim(),
              'PassengerCapacity': capacity.text.trim(),
            });
          },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
