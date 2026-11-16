import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

class AddEditEmergencyContactScreen extends StatefulWidget {
  // Edit ke waqt existing contact aayega
  // Add ke waqt null hoga
  final Map<String, dynamic>? contact;

  // Pehla contact lazmi primary hona chahiye
  final bool mustBePrimary;

  // Duplicate numbers prevent karne ke liye
  final List<String> otherPhoneNumbers;

  const AddEditEmergencyContactScreen({
    super.key,
    this.contact,
    this.mustBePrimary = false,
    this.otherPhoneNumbers = const [],
  });

  @override
  State<AddEditEmergencyContactScreen> createState() =>
      _AddEditEmergencyContactScreenState();
}

class _AddEditEmergencyContactScreenState
    extends State<AddEditEmergencyContactScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  String? _relationship;
  bool _isPrimary = false;

  final List<String> _relationships = const [
    'Family',
    'Friend',
    'Colleague',
    'Other',
  ];

  bool get _isEditing => widget.contact != null;

  @override
  void initState() {
    super.initState();

    // Edit ke waqt existing values fields mein show karo
    _nameController = TextEditingController(
      text: widget.contact?['name']?.toString() ?? '',
    );

    _phoneController = TextEditingController(
      text: widget.contact?['phone']?.toString() ?? '',
    );

    final savedRelationship = widget.contact?['relationship']?.toString();

    _relationship = _relationships.contains(savedRelationship)
        ? savedRelationship
        : null;

    // Pehla contact automatically primary rahega
    _isPrimary = widget.mustBePrimary || widget.contact?['isPrimary'] == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Pakistani number ko standard 10 digits mein convert karo
  String _normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    // Example: +923001234567 -> 3001234567
    if (digits.length == 12 && digits.startsWith('92')) {
      return digits.substring(2);
    }

    // Example: 03001234567 -> 3001234567
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }

    return digits;
  }

  String? _validatePhone(String? value) {
    final phone = _normalizePhone(value ?? '');

    if (phone.isEmpty) {
      return 'Phone number is required';
    }

    // Pakistan mobile number: 10 digits starting with 3
    if (!RegExp(r'^3[0-9]{9}$').hasMatch(phone)) {
      return 'Enter a valid Pakistani mobile number';
    }

    // Same phone number kisi doosre contact ka na ho
    for (final existing in widget.otherPhoneNumbers) {
      if (_normalizePhone(existing) == phone) {
        return 'This phone number is already added';
      }
    }

    return null;
  }

  void _saveContact() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final phone = _normalizePhone(_phoneController.text);

    // Database model ke baghair simple Map return karo
    final Map<String, dynamic> updatedContact = {
      'name': _nameController.text.trim(),
      'phone': '+92$phone',
      'relationship': _relationship!,
      'isPrimary': _isPrimary,
    };

    Navigator.pop(context, updatedContact);
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9D9690), fontSize: 14),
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
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing
                            ? 'Edit emergency contact'
                            : 'Add emergency contact',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Required contact details can be reused in Driver Mode.',
                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),

                      const SizedBox(height: 15),

                      // CONTACT FORM CARD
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
                            const Text(
                              'Contact name',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 7),

                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              maxLength: 80,
                              decoration: _decoration('Full name')
                                  .copyWith(counterText: ''),
                              validator: (value) {
                                if ((value ?? '').trim().length < 2) {
                                  return 'Enter a valid contact name';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Phone number',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 7),

                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9+\s-]'),
                                ),
                                LengthLimitingTextInputFormatter(20),
                              ],
                              decoration: _decoration('+92 3XX XXXXXXX'),
                              validator: _validatePhone,
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Relationship',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 7),

                            DropdownButtonFormField<String>(
                              initialValue: _relationship,
                              isExpanded: true,
                              decoration: _decoration('Select relationship'),
                              items: _relationships.map((relation) {
                                return DropdownMenuItem<String>(
                                  value: relation,
                                  child: Text(relation),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _relationship = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Select a relationship';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // PRIMARY CONTACT SELECTION
                      Material(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: widget.mustBePrimary
                              ? null
                              : () {
                                  setState(() {
                                    _isPrimary = !_isPrimary;
                                  });
                                },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Set as primary contact',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Use this contact first in emergencies',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  _isPrimary
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: AppColors.orange,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFEFC),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Safety validation',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'At least one valid active contact must remain on the account.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.grey,
                              ),
                            ),
                          ],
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

      // STICKY CANCEL + SAVE
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 44,
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.grey),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                height: 54,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveContact,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Contact',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
