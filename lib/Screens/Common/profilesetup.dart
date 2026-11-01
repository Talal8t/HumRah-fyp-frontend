import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/choosemode.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/text_field.dart';

// Stores one emergency contact
class EmergencyContact {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  String? relationship;

  void dispose() {
    nameController.dispose();
    phoneController.dispose();
  }
}

class ProfileSetupScreen extends StatefulWidget {
  final String identifier;
  final bool useEmail;

  const ProfileSetupScreen({
    super.key,
    required this.identifier,
    required this.useEmail,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final otherContactController = TextEditingController();

  String? gender;

  // Start with one mandatory emergency contact
  final List<EmergencyContact> contacts = [EmergencyContact()];

  void addContact() {
    if (contacts.length < 3) {
      setState(() {
        contacts.add(EmergencyContact());
      });
    }
  }

  void removeContact(int index) {
    if (index == 0) return;

    final removedContact = contacts[index];

    setState(() {
      contacts.removeAt(index);
    });

    removedContact.dispose();
  }

  void completeProfile() {
    if (formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ChooseModeScreen()),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    otherContactController.dispose();

    for (var contact in contacts) {
      contact.dispose();
    }

    super.dispose();
  }

  // One emergency contact section
  Widget buildEmergencyContact(int index) {
    final contact = contacts[index];

    return Container(
      key: ObjectKey(contact),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Contact heading and Remove button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                index == 0 ? 'Primary Contact' : 'Contact ${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.black,
                ),
              ),

              if (index > 0)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    removeContact(index);
                  },
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Contact Name
          AppTextField(
            label: 'Contact Name *',
            hint: 'Enter contact name',
            controller: contact.nameController,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter contact name';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Relationship
          const Text(
            'Relationship *',
            style: TextStyle(
              color: AppColors.grey,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: contact.relationship,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            hint: const Text('Select relationship'),

            items:
                [
                  'Parent',
                  'Spouse',
                  'Sibling',
                  'Friend',
                  'Relative',
                  'Other',
                ].map((item) {
                  return DropdownMenuItem(value: item, child: Text(item));
                }).toList(),

            onChanged: (value) {
              setState(() {
                contact.relationship = value;
              });
            },

            validator: (value) {
              if (value == null) {
                return 'Select relationship';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Emergency Phone Number
          AppTextField(
            label: 'Phone Number *',
            hint: '03XXXXXXXXX or +92...',
            controller: contact.phoneController,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter phone number';
              }

              if (value.trim().length < 10) {
                return 'Enter a valid phone number';
              }

              return null;
            },
          ),
        ],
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
            // ============================
            // FIXED HEADER
            // ============================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                  ),

                  Row(
                    children: [
                      const Icon(
                        Icons.handshake_outlined,
                        size: 64,
                        color: AppColors.orange,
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
                    'Tell us about yourself',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Complete your profile',
                    style: TextStyle(color: AppColors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // ============================
            // SCROLLABLE FORM
            // ============================
            Expanded(
              child: Form(
                key: formKey,

                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full Legal Name
                      AppTextField(
                        label: 'Full Legal Name *',
                        hint: 'Enter your full legal name',
                        controller: nameController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your full name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Gender
                      const Text(
                        'Gender',
                        style: TextStyle(fontSize: 13, color: AppColors.grey),
                      ),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<String>(
                        initialValue: gender,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        hint: const Text('Select your gender'),

                        items: ['Male', 'Female', 'Prefer not to say'].map((
                          item,
                        ) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),

                        onChanged: (value) {
                          setState(() {
                            gender = value;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      // Other contact detail
                      // Email signup -> ask for phone
                      // Phone signup -> ask for email
                      AppTextField(
                        label: widget.useEmail
                            ? 'Phone Number'
                            : 'Email Address',
                        hint: widget.useEmail
                            ? 'Enter your phone number'
                            : 'Enter your email address',
                        controller: otherContactController,
                        keyboardType: widget.useEmail
                            ? TextInputType.phone
                            : TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 30),

                      // Emergency Contacts Heading
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Emergency Contacts',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.black,
                            ),
                          ),

                          Text(
                            '${contacts.length}/3',
                            style: const TextStyle(
                              color: AppColors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Add at least one trusted person '
                        'we can contact in an emergency.',
                        style: TextStyle(fontSize: 13, color: AppColors.grey),
                      ),

                      const SizedBox(height: 20),

                      // Dynamic Emergency Contacts
                      for (int i = 0; i < contacts.length; i++)
                        buildEmergencyContact(i),

                      // Add Contact Button
                      AppButton(
                        title: 'Add Emergency Contact',
                        icon: Icons.add,
                        variant: AppButtonVariant.outlined,
                        height: 48,
                        onPressed: contacts.length < 3 ? addContact : null,
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),

            // ============================
            // STICKY BOTTOM BUTTON
            // ============================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: const BoxDecoration(
                color: AppColors.cream,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),

              child: AppButton(
                title: 'Complete Profile',
                height: 48,
                onPressed: completeProfile,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
