import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class EditPersonalInformationScreen extends StatefulWidget {
  final String fullName;
  final String? gender;

  const EditPersonalInformationScreen({
    super.key,
    required this.fullName,
    this.gender,
  });

  @override
  State<EditPersonalInformationScreen> createState() =>
      _EditPersonalInformationScreenState();
}

class _EditPersonalInformationScreenState
    extends State<EditPersonalInformationScreen> {
  // Form validation ke liye unique key
  final _formKey = GlobalKey<FormState>();

  // User ke name input ko control karne ke liye
  late final TextEditingController _nameController;

  // User ka selected gender
  String? _selectedGender;

  // Back navigation ko safely allow karne ke liye
  bool _allowPop = false;
  bool _showingDialog = false;

  final List<String> _genderOptions = const [
    'Male',
    'Female',
    'Prefer not to say',
  ];

  @override
  void initState() {
    super.initState();

    // Pehle se saved name input field mein show karo
    _nameController = TextEditingController(text: widget.fullName);

    // Sirf supported gender options select karo
    _selectedGender = _genderOptions.contains(widget.gender)
        ? widget.gender
        : null;
  }

  @override
  void dispose() {
    // Controller ki resources release karo
    _nameController.dispose();
    super.dispose();
  }

  // Check karo user ne koi information change ki hai ya nahi
  bool get _hasUnsavedChanges {
    final nameChanged = _nameController.text.trim() != widget.fullName.trim();

    final initialGender = _genderOptions.contains(widget.gender)
        ? widget.gender
        : null;

    final genderChanged = _selectedGender != initialGender;

    return nameChanged || genderChanged;
  }

  // Screen se safely wapas jane ka common function
  Future<void> _handleBack() async {
    if (_allowPop || _showingDialog) return;

    // Agar changes hain to confirmation lena zaroori hai
    if (_hasUnsavedChanges) {
      _showingDialog = true;

      final bool? discard = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text(
              'Your unsaved personal information will be lost.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Keep Editing'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text(
                  'Discard',
                  style: TextStyle(color: AppColors.orange),
                ),
              ),
            ],
          );
        },
      );

      _showingDialog = false;

      if (!mounted || discard != true) return;
    }

    // Next frame mein navigation allow karke wapas jao
    _closeScreen();
  }

  // PopScope ke sath safe programmatic navigation
  void _closeScreen([Map<String, String?>? result]) {
    if (!mounted || _allowPop) return;

    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    });
  }

  // Form validate karke updated information return karo
  void _saveChanges() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final updatedName = _nameController.text.trim();

    // Save ki hui values previous screen ko bhejo
    _closeScreen({'fullName': updatedName, 'gender': _selectedGender});
  }

  InputDecoration _inputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Map<String, String?>>(
      canPop: _allowPop,

      // System back aur swipe-back ko handle karo
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },

      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
              // Existing reusable HumRah top bar
              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: false,
                onMenuTap: _handleBack,
                onSafetyTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    HumrahSnackBar(
                      source: 'edit_personal_information_screen.dart:206',
                      content: Text('Safety screen coming soon'),
                    ),
                  );
                },
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SCREEN HEADING
                        const Text(
                          'Edit personal information',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Update details shared across Rider and Driver modes.',
                          style: TextStyle(fontSize: 12, color: AppColors.grey),
                        ),

                        const SizedBox(height: 15),

                        // EDITABLE DETAILS CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFEFC),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // FULL LEGAL NAME
                              const Text(
                                'Full Legal Name',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey,
                                ),
                              ),

                              const SizedBox(height: 7),

                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                maxLength: 80,
                                buildCounter: (
                                  context, {
                                  required currentLength,
                                  required isFocused,
                                  required maxLength,
                                }) => null,

                                decoration: _inputDecoration(
                                  hintText: 'Enter your full legal name',
                                ),

                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.black,
                                ),

                                onChanged: (_) {
                                  // Name change hone par UI update karo
                                  setState(() {});
                                },

                                validator: (value) {
                                  final name = value?.trim() ?? '';

                                  if (name.isEmpty) {
                                    return 'Full legal name is required';
                                  }

                                  if (name.length < 2) {
                                    return 'Name must contain at least 2 characters';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

                              // GENDER
                              const Text(
                                'Gender',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.grey,
                                ),
                              ),

                              const SizedBox(height: 7),

                              DropdownButtonFormField<String>(
                                initialValue: _selectedGender,
                                hint: const Text(
                                  'Not added',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.grey,
                                  ),
                                ),

                                decoration: _inputDecoration(),

                                isExpanded: true,

                                // Dropdown ke options generate karo
                                items: _genderOptions.map((gender) {
                                  return DropdownMenuItem<String>(
                                    value: gender,
                                    child: Text(
                                      gender,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.black,
                                      ),
                                    ),
                                  );
                                }).toList(),

                                onChanged: (value) {
                                  // Gender select karne par state update karo
                                  setState(() {
                                    _selectedGender = value;
                                  });
                                },
                              ),

                              const SizedBox(height: 12),

                              const Text(
                                'Male  ·  Female  ·  Prefer not to say',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),

                        // UNSAVED CHANGES INFORMATION
                        const Text(
                          'Leaving this screen without saving will ask for confirmation.',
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
              ),
            ],
          ),
        ),

        // CANCEL AUR SAVE DONO FIXED RAHENGE
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // CANCEL BUTTON
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: TextButton(
                      onPressed: _handleBack,
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // SAVE CHANGES BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
