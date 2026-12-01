import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';
import '../../widgets/image_picker.dart';

import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/driver_verification_service.dart';

class DriverVerificationScreen extends StatefulWidget {
  const DriverVerificationScreen({super.key});

  @override
  State<DriverVerificationScreen> createState() =>
      _DriverVerificationScreenState();
}

class _DriverVerificationScreenState extends State<DriverVerificationScreen> {
  int currentStep = 0;
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final verificationService = DriverVerificationService(
    protectedApi: protectedApi,
  );

  // Submission ki loading state
  bool _isSubmitting = false;

  // Uncertain submission ko dobara blindly send na karo
  bool _submissionUncertain = false;
  // Har step ki alag form validation
  final formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];
  // Driver ke ilawa available passenger seats
  final capacityController = TextEditingController();

  // Registration kis authority se hui hai
  final authorityController = TextEditingController();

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
  Future<void> _submitVerification() async {
    if (_isSubmitting || _submissionUncertain) return;

    if (expiryDate == null || vehicleType == null) {
      showMessage('Complete all required details.');
      return;
    }

    // Backend UTC date use karta hai
    final now = DateTime.now().toUtc();

    final today = DateTime(now.year, now.month, now.day);

    // Sirf expired licence reject karo
    if (DateUtils.dateOnly(expiryDate!).isBefore(today)) {
      showMessage('Driving license has expired.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // Check karo actual upload start hui hai ya nahi
    bool uploadStarted = false;

    try {
      final sessionId = await session.getSessionId();

      if (sessionId == null) {
        throw StateError('Please log in again.');
      }

      // Backend se submission permission check karo
      final status = await verificationService.getStatus();

      if (!mounted) return;

      if (status['canSubmit'] != true) {
        showMessage(
          'Verification cannot be submitted. '
          'Go back and refresh your profile.',
        );

        return;
      }

      // CNIC number normalize karo
      final cnic = cnicController.text
          .replaceAll('-', '')
          .replaceAll(' ', '')
          .trim();

      // Text fields backend DTO ke according
      final fields = <String, String>{
        'cnicNumber': cnic,

        'licenseNumber': licenseController.text.trim(),

        'licenseExpiryDate': expiryDate!.toIso8601String().split('T').first,

        'vehicleType': vehicleType!,

        'make': makeController.text.trim(),

        'model': modelController.text.trim(),

        'modelYear': yearController.text.trim(),

        'color': colorController.text.trim(),

        'registrationNumber': registrationController.text.trim(),

        'passengerCapacity': capacityController.text.trim(),

        'registrationAuthority': authorityController.text.trim(),
      };

      // Flutter image keys aur backend fields
      final imageFields = <String, String>{
        'cnicFront': 'cnicFront',
        'cnicBack': 'cnicBack',
        'identityPhoto': 'driverPhoto',
        'drivingLicenseImage': 'licenseFront',
        'vehicleRegistrationDocument': 'registrationDocument',
        'vehicleFrontPhoto': 'vehicleFront',
        'vehicleRearPhoto': 'vehicleRear',
        'vehicleSidePhoto': 'vehicleSide',
      };

      final files = <String, String>{};

      // Selected images request mein attach karo
      for (final entry in imageFields.entries) {
        final photo = images[entry.value];

        if (photo == null) {
          throw StateError('Please select all required photos.');
        }

        // JPG aur PNG formats allow karo
        final path = photo.path.toLowerCase();

        if (!path.endsWith('.jpg') &&
            !path.endsWith('.jpeg') &&
            !path.endsWith('.png')) {
          throw StateError('Only JPG and PNG images are allowed.');
        }

        files[entry.key] = photo.path;
      }

      // Upload se pehle session dobara check karo
      if (await session.getSessionId() != sessionId) {
        throw StateError('Session changed. Please log in again.');
      }

      if (!mounted) return;

      uploadStarted = true;

      // Actual multipart API request
      final result = await verificationService.submitVerification(
        fields: fields,
        files: files,
      );

      if (!mounted) return;

      final verified = result['driverVerified'] == true;

      showMessage(
        verified
            ? 'Driver verification completed.'
            : 'Verification submitted successfully.',
      );

      // True ka matlab submission successful hai.
      // Parent screen actual backend status reload karegi.
      Navigator.pop(context, true);
    } on StateError catch (e) {
      if (!mounted) return;

      showMessage(e.message);
    } catch (e) {
      if (!mounted) return;

      if (uploadStarted) {
        setState(() {
          _submissionUncertain = true;
        });

        showMessage(
          'Unable to confirm submission. '
          'Go back and check verification status '
          'before trying again.',
        );
      } else {
        showMessage('Unable to check verification status.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
  // ============================================
  // IMAGE PICKER
  // ============================================

  Future<void> pickPhoto(String key) async {
    // User camera ya gallery select karega
    if (_isSubmitting) return;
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
      // Image format check karo
      final path = photo.path.toLowerCase();

      if (!path.endsWith('.jpg') &&
          !path.endsWith('.jpeg') &&
          !path.endsWith('.png')) {
        showMessage('Only JPG and PNG images are allowed.');
        return;
      }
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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================
  // DRIVING LICENSE EXPIRY DATE
  // ============================================

  Future<void> selectExpiryDate() async {
    if (_isSubmitting) return;

    final now = DateTime.now().toUtc();

    final today = DateTime(now.year, now.month, now.day);

    final selected = await showDatePicker(
      context: context,

      initialDate: expiryDate != null && !expiryDate!.isBefore(today)
          ? expiryDate!
          : today.add(const Duration(days: 365)),

      firstDate: today,

      lastDate: DateTime(today.year + 20),
    );

    if (!mounted || selected == null) return;

    setState(() {
      expiryDate = selected;
    });
  }

  // ============================================
  // STEP VALIDATION + NAVIGATION
  // ============================================
  Future<void> nextStep() async {
    if (_isSubmitting || _submissionUncertain) return;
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

      requiredImages = ['licenseFront'];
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
      // Final step par actual backend request
      await _submitVerification();
    }
  }

  void previousStep() {
    if (_isSubmitting) return;

    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    capacityController.dispose();
    authorityController.dispose();

    api.close();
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

        AppImageUploadField(
          title: 'Driving License',
          image: images['licenseFront'],
          onTap: () => pickPhoto('licenseFront'),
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
                items: ['Car', 'Motorcycle'].map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    vehicleType = value;

                    // Motorcycle par aik passenger allowed hai
                    if (value == 'Motorcycle') {
                      capacityController.text = '1';
                    }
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
              // Backend next-year model bhi accept karta hai
              if (year == null ||
                  year < 1980 ||
                  year > DateTime.now().toUtc().year + 1) {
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
        const SizedBox(height: 16),

        buildField(
          'Passenger Capacity',
          '4',
          capacityController,
          keyboardType: TextInputType.number,

          validator: (value) {
            final capacity = int.tryParse((value ?? '').trim());

            if (capacity == null || capacity < 1) {
              return 'Enter valid passenger capacity';
            }

            if (vehicleType == 'Motorcycle' && capacity != 1) {
              return 'Motorcycle allows one passenger';
            }

            if (vehicleType == 'Car' && capacity > 20) {
              return 'Maximum capacity is 20';
            }

            return null;
          },
        ),

        const SizedBox(height: 16),

        buildField('Registration Authority', 'Punjab', authorityController),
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

        // Vehicle ki front aur rear photos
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

        // Vehicle ki side photo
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
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              // FIXED HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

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

                  child: AbsorbPointer(
                    absorbing: _isSubmitting,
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
              ),

              // STICKY BOTTOM CTA
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.cream,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),

                child: _isSubmitting
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.orange,
                        ),
                      )
                    : _submissionUncertain
                    ? const Text(
                        'Check verification status before submitting again.',
                        textAlign: TextAlign.center,
                      )
                    : AppButton(
                        title: currentStep == 2
                            ? 'Submit for Verification'
                            : 'Continue',
                        height: 48,
                        onPressed: () {
                          nextStep();
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
