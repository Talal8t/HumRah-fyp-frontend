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
  // Form validation handle karne ke liye
  final _formKey = GlobalKey<FormState>();

  // Phone input ko control karne ke liye
  final TextEditingController _phoneController = TextEditingController();

  // Check karo ke phone pehle se added hai ya nahi
  bool get _isEditing =>
      widget.currentPhoneNumber != null &&
      widget.currentPhoneNumber!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();

    // Agar pehle se number hai to input field mein show karo
    if (_isEditing) {
      String phone = widget.currentPhoneNumber!.trim();

      // +92 ko remove karo kyunke country code alag hai
      if (phone.startsWith('+92')) {
        phone = phone.substring(3);
      }

      // Local format 03XXXXXXXXX ko 3XXXXXXXXX mein badlo
      if (phone.startsWith('0') && phone.length == 11) {
        phone = phone.substring(1);
      }

      _phoneController.text = phone;
    }
  }

  @override
  void dispose() {
    // Screen close hone par controller dispose karo
    _phoneController.dispose();
    super.dispose();
  }

  // ==========================================
  // PHONE VALIDATION
  // ==========================================
  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    // Empty number reject karo
    if (phone.isEmpty) {
      return 'Please enter your phone number';
    }

    // Pakistan mobile number mein +92 ke baad
    // exactly 10 digits hone chahiye, starting with 3
    final phonePattern = RegExp(r'^3[0-9]{9}$');

    if (!phonePattern.hasMatch(phone)) {
      return 'Enter 10 digits starting with 3';
    }

    return null;
  }

  // ==========================================
  // SEND VERIFICATION CODE
  // ==========================================
  void _sendVerificationCode() {
    // Pehle form validate karo
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Country code ke sath complete number banao
    final phone = _phoneController.text.trim();
    final fullPhoneNumber = '+92$phone';

    // Abhi actual SMS service connected nahi hai
    // Isliye number ko verified mark nahi karenge
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$fullPhoneNumber is valid. '
          'SMS verification is not connected yet.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // REUSABLE INPUT DECORATION
  // ==========================================
  InputDecoration _inputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,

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

      // ==========================================
      // MAIN BODY
      // ==========================================
      body: SafeArea(
        child: Column(
          children: [
            // Existing HumRah top bar reuse karo
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Safety screen will be connected later'),
                  ),
                );
              },
            ),

            // Main content scroll ho sakta hai
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // ==========================================
                      // SCREEN TITLE
                      // ==========================================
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
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ==========================================
                      // PHONE ENTRY CARD
                      // ==========================================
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
                            // COUNTRY CODE LABEL
                            const Text(
                              'Country code',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 7),

                            // COUNTRY CODE FIELD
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
                                  fontSize: 14,
                                  color: AppColors.black,
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // PHONE NUMBER LABEL
                            const Text(
                              'Phone number',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 7),

                            // ==========================================
                            // PHONE INPUT
                            // ==========================================
                            TextFormField(
                              controller: _phoneController,

                              // Mobile numeric keyboard show karo
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.done,

                              // Sirf digits allow karo
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,

                                // Maximum 10 digits allow karo
                                LengthLimitingTextInputFormatter(10),
                              ],

                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,

                              style: const TextStyle(
                                color: AppColors.black,
                                fontSize: 14,
                              ),

                              decoration: _inputDecoration(
                                hintText: '3XX XXXXXXX',
                              ),

                              validator: _validatePhone,
                            ),

                            const SizedBox(height: 12),

                            // FORMAT INFORMATION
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

                      // ==========================================
                      // VERIFICATION INFORMATION CARD
                      // ==========================================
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
                              'Verification',
                              style: TextStyle(
                                color: AppColors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Phone status remains unverified '
                              'until the confirmation code is checked.',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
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
      // STICKY BOTTOM BUTTONS
      // ==========================================
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              // CANCEL BUTTON
              SizedBox(
                width: double.infinity,
                height: 44,

                child: TextButton(
                  onPressed: () {
                    // Bina changes save kiye wapas jao
                    Navigator.pop(context);
                  },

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

              // SEND VERIFICATION CODE BUTTON
              SizedBox(
                width: double.infinity,
                height: 54,

                child: ElevatedButton(
                  onPressed: _sendVerificationCode,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: const Text(
                    'Send Verification Code',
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
