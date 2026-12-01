import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/profile_service.dart';

class AddChangePhoneScreen extends StatefulWidget {
  final String? currentPhoneNumber;

  const AddChangePhoneScreen({super.key, this.currentPhoneNumber});

  @override
  State<AddChangePhoneScreen> createState() => _AddChangePhoneScreenState();
}

class _AddChangePhoneScreenState extends State<AddChangePhoneScreen> {
  // Form ki validation handle karne ke liye
  final _formKey = GlobalKey<FormState>();

  // Phone input control karne ke liye
  final _phoneController = TextEditingController();
  // Current password input controller
  final _passwordController = TextEditingController();

  // Password hide ya show karne ke liye
  bool _obscurePassword = true;

  // API loading state
  bool _isSaving = false;

  // Backend communication services
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);
  // Check karo number pehle se added hai ya nahi
  bool get _isEditing =>
      widget.currentPhoneNumber != null &&
      widget.currentPhoneNumber!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();

    // Existing phone ko editable local format mein convert karo
    if (_isEditing) {
      _phoneController.text = _normalizePhone(widget.currentPhoneNumber!);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();

    // HTTP client close karo
    api.close();

    super.dispose();
  }

  // +923001234567, 03001234567 ya 3001234567
  // ko ek hi 10-digit format mein convert karo
  String _normalizePhone(String value) {
    String digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.startsWith('92') && digits.length == 12) {
      digits = digits.substring(2);
    }

    if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }

    return digits;
  }

  // ==========================================
  // OFFLINE PHONE VALIDATION
  // ==========================================
  // Pakistani mobile number validate karo
  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Please enter your phone number';
    }

    // +92 ke baad 10 digits honi chahiye
    if (!RegExp(r'^3[0-9]{9}$').hasMatch(phone)) {
      return 'Enter 10 digits starting with 3';
    }

    // Existing phone dobara save mat karo
    if (_isEditing && phone == _normalizePhone(widget.currentPhoneNumber!)) {
      return 'Enter a different phone number';
    }

    return null;
  }

  // ==========================================
  // SAVE PHONE — NO OTP, NO SMS, NO API
  // ==========================================
  // Actual backend mein phone number save karo
  Future<void> _savePhoneNumber() async {
    // Multiple requests prevent karo
    if (_isSaving) return;

    // Phone aur password validate karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Keyboard close karo
    FocusScope.of(context).unfocus();

    final phone = _phoneController.text.trim();

    // Backend ke liye international format
    final fullPhoneNumber = '0$phone';

    // Password ko trim nahi karna
    final currentPassword = _passwordController.text;

    setState(() {
      _isSaving = true;
    });

    String? error;

    try {
      // Backend mein actual number save karo
      error = await profileService.savePhoneNumber(
        newPhoneNumber: fullPhoneNumber,
        currentPassword: currentPassword,
        hasExistingPhone: _isEditing,
      );
    } catch (e) {
      error =
          'Unable to confirm the update. '
          'Check your profile before trying again.';
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    // Error aaye to screen close mat karo
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    // Sensitive password field clear karo
    _passwordController.clear();

    // Sirf successful response par wapas jao
    Navigator.pop(context, <String, dynamic>{'phoneNumber': fullPhoneNumber});
  }

  // ==========================================
  // REUSABLE INPUT DECORATION
  // ==========================================
  InputDecoration _inputDecoration(String hint) {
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
      focusedErrorBorder: OutlineInputBorder(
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
              // Existing HumRah topbar reuse karo
              HumRahTopBar(
                showBackButton: true,
                safetyIconOnly: false,
                onMenuTap: () {
                  if (!_isSaving) {
                    Navigator.pop(context);
                  }
                },
                onSafetyTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Safety screen coming later')),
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
                        // SCREEN TITLE
                        Text(
                          _isEditing
                              ? 'Change phone number'
                              : 'Add phone number',
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Add your number for account contact and safety.',
                          style: TextStyle(color: AppColors.grey, fontSize: 12),
                        ),

                        const SizedBox(height: 15),

                        // PHONE DETAILS CARD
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
                                'Country code',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 7),

                              // FYP Pakistan-only country code
                              Container(
                                width: double.infinity,
                                height: 52,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Text(
                                  '+92',
                                  style: TextStyle(
                                    color: AppColors.black,
                                    fontSize: 14,
                                  ),
                                ),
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
                                enabled: !_isSaving,
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,

                                // Sirf digits aur maximum 10 allow karo
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],

                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,

                                decoration: _inputDecoration('3XX XXXXXXX'),

                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.black,
                                ),

                                validator: _validatePhone,
                              ),

                              const SizedBox(height: 12),

                              const Text(
                                'Pakistan mobile number · '
                                '10 digits after +92.',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // CURRENT PASSWORD LABEL
                              const Text(
                                'Current password',
                                style: TextStyle(
                                  color: AppColors.grey,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 7),

                              // CURRENT PASSWORD INPUT
                              TextFormField(
                                controller: _passwordController,

                                obscureText: _obscurePassword,
                                enabled: !_isSaving,

                                autocorrect: false,
                                enableSuggestions: false,

                                decoration:
                                    _inputDecoration(
                                      'Enter your current password',
                                    ).copyWith(
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: AppColors.grey,
                                        ),

                                        onPressed: _isSaving
                                            ? null
                                            : () {
                                                setState(() {
                                                  _obscurePassword =
                                                      !_obscurePassword;
                                                });
                                              },
                                      ),
                                    ),

                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Current password is required';
                                  }

                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),

                        // OFFLINE VERIFICATION INFO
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
                                'Password required',
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              SizedBox(height: 8),

                              Text(
                                'Confirm your current password to save your '
                                'phone number. Phone confirmation is handled '
                                'in offline demo mode. No OTP or SMS is sent.',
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
              ),
            ],
          ),
        ),

        // ==========================================
        // FIXED BOTTOM BUTTONS
        // ==========================================
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _savePhoneNumber,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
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
                            _isEditing
                                ? 'Save Phone Number'
                                : 'Add Phone Number',

                            style: const TextStyle(
                              color: Colors.white,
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
