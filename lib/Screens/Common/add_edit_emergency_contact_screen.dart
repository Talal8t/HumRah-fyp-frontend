import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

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
  // Backend communication services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  // Save request ki loading state
  bool _isSaving = false;
  String? _relationship;
  bool _isPrimary = false;

  final List<String> _relationships = [
    'Family',
    'Friend',
    'Colleague',
    'Other',
  ];

  bool get _isEditing => widget.contact != null;

  @override
  void initState() {
    super.initState();

    // Backend se existing contact name lo
    _nameController = TextEditingController(
      text: widget.contact?['contactName']?.toString() ?? '',
    );

    // Backend se existing phone number lo
    _phoneController = TextEditingController(
      text: widget.contact?['phoneNumber']?.toString() ?? '',
    );

    final savedRelationship = widget.contact?['relationship']?.toString();

    // Existing relationship ko accidentally remove mat karo
    if (savedRelationship != null &&
        savedRelationship.trim().isNotEmpty &&
        !_relationships.contains(savedRelationship)) {
      _relationships.add(savedRelationship);
    }

    _relationship = _relationships.contains(savedRelationship)
        ? savedRelationship
        : null;

    // Primary status backend se receive karo
    _isPrimary = widget.mustBePrimary || widget.contact?['isPrimary'] == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }

  // Pakistani mobile number ko 10 digits mein convert karo
  String _normalizePhone(String value) {
    String phone = value.trim().replaceAll(' ', '').replaceAll('-', '');

    // International number se +92 remove karo
    if (phone.startsWith('+92') && phone.length == 13) {
      return phone.substring(3);
    }

    // Local number se starting zero remove karo
    if (phone.startsWith('0') && phone.length == 11) {
      return phone.substring(1);
    }

    return phone;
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

  // Contact backend mein save karo
  Future<void> _saveContact() async {
    // Duplicate save requests prevent karo
    if (_isSaving) return;

    // Form validate karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final contactName = _nameController.text.trim();

    final phone = _normalizePhone(_phoneController.text);

    // API ke liye local Pakistani format
    final phoneNumber = '0$phone';

    final relationship = _relationship!;

    // Existing contact edit ho raha hai to ID lo
    final contactId = widget.contact?['contactId'];

    // Edit ke liye actual database ID required hai
    if (_isEditing && contactId is! int) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Invalid contact ID.')));

      return;
    }

    setState(() {
      _isSaving = true;
    });

    String? error;

    try {
      if (_isEditing) {
        // Existing contact update karo
        error = await profileService.updateEmergencyContact(
          contactId: contactId as int,
          contactName: contactName,
          phoneNumber: phoneNumber,
          relationship: relationship,
        );
      } else {
        // Naya contact create karo
        error = await profileService.addEmergencyContact(
          contactName: contactName,
          phoneNumber: phoneNumber,
          relationship: relationship,
        );
      }
    } catch (e) {
      error =
          'Unable to confirm the save. '
          'Check your saved contacts before trying again.';
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    // Backend error aaye to screen close mat karo
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    // Successful API response ke baad previous screen kholo
    Navigator.pop(context, true);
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
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        backgroundColor: AppColors.cream,

        body: SafeArea(
          child: Column(
            children: [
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
                                enabled: !_isSaving,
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
                                onChanged: _isSaving
                                    ? null
                                    : (value) {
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
                            onTap: null,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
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
                                    _isPrimary ? Icons.star : Icons.star_border,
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
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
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
                    onPressed: _isSaving ? null : _saveContact,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            _isEditing ? 'Save Changes' : 'Save Contact',

                            style: const TextStyle(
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
