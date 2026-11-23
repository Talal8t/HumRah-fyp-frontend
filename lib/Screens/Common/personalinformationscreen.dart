import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:fyp/services/humrah_api.dart';
import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/Screens/Common/edit_personal_information_screen.dart';

class PersonalInformationScreen extends StatefulWidget {
  final HumrahApi? api;
  final String fullName;
  final String? gender;

  // Optional callback existing code ke saath compatibility ke liye
  final VoidCallback? onEditInformation;
  final ValueChanged<Map<String, String?>>? onChanged;

  const PersonalInformationScreen({
    super.key,
    required this.fullName,
    this.api,
    this.gender,
    this.onEditInformation,
    this.onChanged,
  });

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  // Screen par currently show hone wali information
  late String _fullName;
  String? _gender;

  @override
  void initState() {
    super.initState();

    // Parent screen se initial information receive karo
    _fullName = widget.fullName;
    _gender = widget.gender;
  }

  // Edit Personal Information screen open karo
  Future<void> _openEditScreen() async {
    // Edit screen se updated data receive karna hai
    final result = await Navigator.push<Map<String, String?>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditPersonalInformationScreen(fullName: _fullName, gender: _gender),
      ),
    );

    // Agar user ne Cancel kiya ya screen dispose ho gayi
    // to information update nahi karni
    if (!mounted || result == null) {
      return;
    }

    // Save Changes ke baad UI refresh karo
    final api = widget.api ?? HumrahApi.instance;
    try {
      await api.request(
        'PUT',
        '/api/profile/personal',
        body: {
          'fullName': result['fullName'] ?? _fullName,
          'gender': result['gender'],
        },
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        HumrahSnackBar(
          source: 'personalinformationscreen.dart:77',
          content: Text(
            error is ApiException ? error.message : 'Unable to save profile.',
          ),
        ),
      );
      return;
    }
    if (!mounted || !api.isLoggedIn) return;
    setState(() {
      _fullName = result['fullName'] ?? _fullName;
      _gender = result['gender'];
    });
    widget.onChanged?.call({'fullName': _fullName, 'gender': _gender});
  }

  @override
  Widget build(BuildContext context) {
    // Agar gender add nahi hua to "Not added" show hoga
    final String displayGender = (_gender == null || _gender!.trim().isEmpty)
        ? 'Not added'
        : _gender!.trim();

    return Scaffold(
      backgroundColor: AppColors.cream,

      // =========================
      // MAIN SCREEN BODY
      // =========================
      body: SafeArea(
        child: Column(
          children: [
            // Existing reusable HumRah top bar
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,

              onMenuTap: () {
                Navigator.pop(context);
              },

              onSafetyTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  HumrahSnackBar(
                    source: 'personalinformationscreen.dart:121',
                    content: Text('Safety screen will be connected later'),
                  ),
                );
              },
            ),

            // Content scroll hoga lekin button fixed rahega
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 42, 20, 24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // SCREEN TITLE
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // FIGMA HELPER TEXT
                    const Text(
                      'Your details are shared across Rider and Driver modes.',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // =========================
                    // PERSONAL DETAILS CARD
                    // =========================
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
                          // FULL LEGAL NAME LABEL
                          const Text(
                            'FULL LEGAL NAME',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Updated name yahan show hoga
                          Text(
                            _fullName,
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Divider(
                            color: AppColors.border,
                            thickness: 1,
                            height: 1,
                          ),

                          const SizedBox(height: 16),

                          // GENDER LABEL
                          const Text(
                            'GENDER',
                            style: TextStyle(
                              color: AppColors.grey,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Updated gender yahan show hoga
                          Text(
                            displayGender,
                            style: TextStyle(
                              color: displayGender == 'Not added'
                                  ? AppColors.grey
                                  : AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // =========================
      // STICKY EDIT BUTTON
      // =========================
      bottomNavigationBar: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),

          child: SizedBox(
            width: double.infinity,
            height: 54,

            child: ElevatedButton(
              onPressed: () {
                // Agar custom callback diya gaya hai to use chalao
                if (widget.onEditInformation != null) {
                  widget.onEditInformation!();
                } else {
                  // Otherwise apni Edit screen open karo
                  _openEditScreen();
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              child: const Text(
                'Edit Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
