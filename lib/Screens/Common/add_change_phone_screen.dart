import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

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
  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Please enter your phone number';
    }

    // +92 ke baad 10 digits aur pehla digit 3
    if (!RegExp(r'^3[0-9]{9}$').hasMatch(phone)) {
      return 'Enter 10 digits starting with 3';
    }

    return null;
  }

  // ==========================================
  // SAVE PHONE — NO OTP, NO SMS, NO API
  // ==========================================
  void _savePhoneNumber() {
    // Form invalid ho to save mat karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final phone = _phoneController.text.trim();
    final fullPhoneNumber = '+92$phone';

    // FYP offline rule:
    // Valid format hone par demo verification successful
    // Number aur status previous screen ko return karo
    Navigator.pop(context, <String, dynamic>{
      'phoneNumber': fullPhoneNumber,
      'isPhoneVerified': true,
    });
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
    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah topbar reuse karo
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,
              onMenuTap: () => Navigator.pop(context),
              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  HumrahSnackBar(
                    source: 'add_change_phone_screen.dart:149',
                    content: Text('Safety screen coming later'),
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
                      // SCREEN TITLE
                      Text(
                        _isEditing ? 'Change phone number' : 'Add phone number',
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
                              'Offline verification',
                              style: TextStyle(
                                color: AppColors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'HumRah offline demo mein valid '
                              'phone number automatically accepted '
                              'and marked as verified hoga. '
                              'No OTP or SMS required.',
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
                  onPressed: () => Navigator.pop(context),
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
                  onPressed: _savePhoneNumber,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Phone Number',
                    style: TextStyle(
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
    );
  }
}
