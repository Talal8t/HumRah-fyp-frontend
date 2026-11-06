import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';
import '../../widgets/image_picker.dart';

import 'package:fyp/Screens/Driver/driverhome.dart';

class DriverVerificationScreen extends StatefulWidget {
  const DriverVerificationScreen({super.key});

  @override
  State<DriverVerificationScreen> createState() =>
      _DriverVerificationScreenState();
}

class _DriverVerificationScreenState extends State<DriverVerificationScreen> {
  int currentStep = 0;

  final formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  // Phase 1: Identity
  final cnicController = TextEditingController();

  // Phase 2: Driving licence
  final licenseController = TextEditingController();
  DateTime? expiryDate;

  // Phase 3: Vehicle
  String? vehicleType;
  final yearController = TextEditingController();
  final makeController = TextEditingController();
  final modelController = TextEditingController();
  final registrationController = TextEditingController();
  final colorController = TextEditingController();

  // All selected images
  final Map<String, XFile?> images = {};

  // Image selection: Camera or Gallery
  Future<void> pickPhoto(String key) async {
    ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    try {
      final photo = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );

      if (!mounted) return;

      if (photo != null) {
        setState(() {
          images[key] = photo;
        });
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('Unable to select image');
    }
  }

  // Simple reusable input field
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

  // Two widgets in one row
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

  // Date picker for driving licence
  Future<void> selectExpiryDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime(DateTime.now().year + 20),
    );

    if (!mounted) return;

    if (selected != null) {
      setState(() {
        expiryDate = selected;
      });
    }
  }

  void nextStep() {
    // Validate text fields of current phase
    if (!formKeys[currentStep].currentState!.validate()) {
      return;
    }

    List<String> requiredImages = [];

    if (currentStep == 0) {
      requiredImages = ['cnicFront', 'cnicBack', 'driverPhoto'];
    } else if (currentStep == 1) {
      if (expiryDate == null) {
        showMessage('Please select licence expiry date');
        return;
      }

      requiredImages = ['licenseFront', 'licenseBack'];
    } else {
      requiredImages = [
        'registrationFront',
        'registrationBack',
        'vehicleFront',
        'vehicleRear',
        'vehicleSide',
        'vehicleInterior',
      ];
    }

    // Check required images
    for (String key in requiredImages) {
      if (images[key] == null) {
        showMessage('Please select all required photos');
        return;
      }
    }

    if (currentStep < 2) {
      setState(() {
        currentStep++;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DriverHomeScreen()),
      );
    }
  }

  void previousStep() {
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
    cnicController.dispose();
    licenseController.dispose();
    yearController.dispose();
    makeController.dispose();
    modelController.dispose();
    registrationController.dispose();
    colorController.dispose();
    super.dispose();
  }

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
            String number = (value ?? '')
                .replaceAll('-', '')
                .replaceAll(' ', '');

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

        // Date selection container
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

        // Vehicle type and year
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
              final year = int.tryParse(value ?? '');

              if (year == null ||
                  year < 1980 ||
                  year > DateTime.now().year + 1) {
                return 'Invalid year';
              }
              return null;
            },
          ),
        ),

        const SizedBox(height: 16),

        // Make and Model
        twoColumns(
          buildField('Make', 'Honda', makeController),
          buildField('Model', 'Civic', modelController),
        ),

        const SizedBox(height: 16),

        // Registration and Color
        twoColumns(
          buildField('Registration Number', 'ABC-123', registrationController),
          buildField('Color', 'White', colorController),
        ),

        const SizedBox(height: 32),

        // Vehicle documents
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
          'Upload your registration smart card '
          'or relevant registration book pages.',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 16),

        twoColumns(
          AppImageUploadField(
            title: 'Registration Front',
            image: images['registrationFront'],
            onTap: () => pickPhoto('registrationFront'),
          ),
          AppImageUploadField(
            title: 'Registration Back',
            image: images['registrationBack'],
            onTap: () => pickPhoto('registrationBack'),
          ),
        ),

        const SizedBox(height: 16),

        AppImageUploadField(
          title: 'Token Tax Proof',
          image: images['tokenTax'],
          required: false,
          onTap: () => pickPhoto('tokenTax'),
        ),

        const SizedBox(height: 16),

        AppImageUploadField(
          title: 'Owner Authorization / NOC',
          image: images['ownerNoc'],
          required: false,
          onTap: () => pickPhoto('ownerNoc'),
        ),

        const SizedBox(height: 32),

        // Vehicle photos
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
          'Upload clear photos of your vehicle.',
          style: TextStyle(fontSize: 12, color: AppColors.grey),
        ),

        const SizedBox(height: 16),

        // Front and Rear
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

        // Side and Interior
        twoColumns(
          AppImageUploadField(
            title: 'Side View',
            image: images['vehicleSide'],
            onTap: () => pickPhoto('vehicleSide'),
          ),
          AppImageUploadField(
            title: 'Interior',
            image: images['vehicleInterior'],
            onTap: () => pickPhoto('vehicleInterior'),
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget buildStepCircle(int index, String title) {
    bool completed = currentStep > index;
    bool active = currentStep == index;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // ======================
            // FIXED HEADER
            // ======================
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

                      Column(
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
                            'Different people. One shared journey.',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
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
                    'We need a few details to verify you '
                    'and your vehicle before you can offer rides.',
                    style: TextStyle(fontSize: 14, color: AppColors.grey),
                  ),

                  const SizedBox(height: 18),

                  buildStepper(),

                  const SizedBox(height: 8),
                ],
              ),
            ),

            const Divider(height: 1),

            // ======================
            // SCROLLABLE CONTENT
            // ======================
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

            // ======================
            // STICKY BOTTOM BUTTON
            // ======================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),

              decoration: const BoxDecoration(
                color: AppColors.cream,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: currentStep == 2
                    ? 'Submit for Verification'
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
