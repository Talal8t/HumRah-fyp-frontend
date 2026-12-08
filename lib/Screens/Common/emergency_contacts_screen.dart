import 'package:flutter/material.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/profile_service.dart';
import 'package:fyp/services/protected_api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';

import 'add_edit_emergency_contact_screen.dart';

class EmergencyContactsScreen extends StatefulWidget {
  // Parent se existing contacts receive kar sakte hain
  final List<Map<String, dynamic>> initialContacts;

  // Parent screen ko updated contacts inform karo
  final ValueChanged<List<Map<String, dynamic>>>? onChanged;

  const EmergencyContactsScreen({
    super.key,
    this.initialContacts = const [],
    this.onChanged,
  });

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  // No model class: simple list of Maps
  late List<Map<String, dynamic>> _contacts = [];
  final api = ApiService();
  final session = SessionService();

  late final protectedApi = ProtectedApiService(api: api, session: session);

  late final profileService = ProfileService(protectedApi: protectedApi);

  bool _isLoading = true;
  bool _isBusy = false;

  String? _errorMessage;
  @override
  void initState() {
    super.initState();

    loadContacts();
  }

  // Backend se actual emergency contacts retrieve karo
  Future<void> loadContacts() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // ProfileService ke through API call karo
      final contacts = await profileService.getEmergencyContacts();

      if (!mounted) return;

      // Actual contacts state mein save karo
      setState(() {
        _contacts = contacts;
      });

      // Parent screen ko updated contacts bhejo
      _notifyParent();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _contacts = [];
        _errorMessage = 'Unable to load emergency contacts.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Parent ko current contacts ki new copy bhejo
  void _notifyParent() {
    widget.onChanged?.call(
      _contacts.map((contact) => Map<String, dynamic>.from(contact)).toList(),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Add ya Edit contact screen open karo
  Future<void> _openContactForm({int? editIndex}) async {
    if (_isLoading || _isBusy || _errorMessage != null) {
      return;
    }

    // Maximum 3 contacts add kar sakte hain
    if (editIndex == null && _contacts.length >= 3) {
      _showMessage('Maximum 3 emergency contacts allowed');

      return;
    }

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditEmergencyContactScreen(
          // Edit par actual contact pass karo
          contact: editIndex == null
              ? null
              : Map<String, dynamic>.from(_contacts[editIndex]),

          // First contact automatically primary hoga
          mustBePrimary: editIndex == null ? _contacts.isEmpty : false,

          // Duplicate phone checking ke liye list
          otherPhoneNumbers: [
            for (int i = 0; i < _contacts.length; i++)
              if (i != editIndex) _contacts[i]['phoneNumber']?.toString() ?? '',
          ],
        ),
      ),
    );

    if (!mounted) return;

    // Database se latest contacts retrieve karo
    await loadContacts();
  }

  // Contact ko primary banane ka action
  // Contact ko database mein primary banao
  Future<void> _setPrimary(int index) async {
    if (_isLoading || _isBusy || _errorMessage != null) {
      return;
    }

    final contact = _contacts[index];

    // Already primary hai toh API call ki zaroorat nahi
    if (contact['isPrimary'] == true) {
      return;
    }

    // Database ki actual contact ID retrieve karo
    final contactId = contact['contactId'];

    if (contactId is! int) {
      _showMessage('Invalid contact ID.');
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      // Backend API call karo
      final error = await profileService.setPrimaryEmergencyContact(contactId);

      if (!mounted) return;

      if (error == null) {
        _showMessage('Primary contact updated');
      } else {
        _showMessage(error);
      }

      // Database se latest contacts retrieve karo
      await loadContacts();
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to confirm primary contact update.');

      await loadContacts();
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // Contact ko database se remove karo
  Future<void> _deleteContact(int index) async {
    if (_isLoading || _isBusy || _errorMessage != null) {
      return;
    }

    // Minimum one contact mandatory hai
    if (_contacts.length <= 1) {
      _showMessage('At least one emergency contact is required');
      return;
    }

    // Database ki actual contact ID
    final contactId = _contacts[index]['contactId'];

    if (contactId is! int) {
      _showMessage('Invalid contact ID.');
      return;
    }

    // User se confirmation lo
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove contact?'),

          content: const Text('Do you want to remove this emergency contact?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true || _isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      // Backend DELETE API call karo
      final error = await profileService.deleteEmergencyContact(contactId);

      if (!mounted) return;

      if (error == null) {
        _showMessage('Emergency contact removed');
      } else {
        _showMessage(error);
      }

      // Database se latest contacts retrieve karo
      await loadContacts();
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to confirm contact removal.');

      await loadContacts();
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // Figma ke Manage saved contacts button ka action
  void _showManageContacts() {
    if (_isLoading || _isBusy || _errorMessage != null) {
      return;
    }
    if (_contacts.isEmpty) {
      _showMessage('Add your first emergency contact');
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFEFC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manage saved contacts',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),

                const SizedBox(height: 12),

                for (int i = 0; i < _contacts.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _contacts[i]['contactName'].toString(),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(_contacts[i]['phoneNumber'].toString()),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // EDIT
                        IconButton(
                          tooltip: 'Edit contact',
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: AppColors.orange,
                          ),
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _openContactForm(editIndex: i);
                          },
                        ),

                        // SET PRIMARY
                        IconButton(
                          tooltip: 'Set primary',
                          icon: Icon(
                            _contacts[i]['isPrimary'] == true
                                ? Icons.star
                                : Icons.star_border,
                            color: AppColors.orange,
                          ),
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _setPrimary(i);
                          },
                        ),

                        // DELETE
                        IconButton(
                          tooltip: 'Remove contact',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _deleteContact(i);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Figma ke saved contacts card mein ek item
  Widget _contactDetails(Map<String, dynamic> contact) {
    final bool primary = contact['isPrimary'] == true;
    debugPrint('UI Primary status: $primary');
    debugPrint('Name available: ${contact['contactName']}');
    debugPrint('Phone available: ${contact['phoneNumber']}');
    debugPrint('Relationship: ${contact['relationship']}');
    debugPrint('Primary: ${contact['isPrimary']}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${primary ? "PRIMARY · " : ""}'
          '${contact['contactName'].toString().toUpperCase()}',
          style: const TextStyle(
            color: AppColors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          contact['phoneNumber'].toString(),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${contact['relationship'] ?? 'Not specified'} · '
          '${primary ? "Primary contact" : "Secondary contact"}',

          style: const TextStyle(color: AppColors.orange, fontSize: 11),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canAdd = _contacts.length < 3;

    return Scaffold(
      backgroundColor: AppColors.cream,

      body: SafeArea(
        child: Column(
          children: [
            HumRahTopBar(
              showBackButton: true,
              safetyIconOnly: false,
              onMenuTap: () => Navigator.pop(context),
              onSafetyTap: () {
                if (_isBusy) {
                  return;
                }
                HumRahTopBar.openSafetyCentre(context);
              },
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 31, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Emergency Contacts',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Keep a trusted person available for emergencies.',
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),

                    const SizedBox(height: 15),

                    // CONTACTS LIST CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFEFC),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _errorMessage != null
                          ? Column(
                              children: [
                                Text(_errorMessage!),
                                TextButton(
                                  onPressed: _isBusy ? null : loadContacts,
                                  child: const Text('Retry'),
                                ),
                              ],
                            )
                          : _contacts.isEmpty
                          // Yahan existing empty contact widget
                          ? const Text(
                              'No contacts added. Add your first emergency contact.',
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 13,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0; i < _contacts.length; i++) ...[
                                  if (i > 0) ...[
                                    const SizedBox(height: 12),
                                    const Divider(
                                      color: AppColors.border,
                                      height: 1,
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  _contactDetails(_contacts[i]),
                                ],
                              ],
                            ),
                    ),

                    const SizedBox(height: 15),

                    // MANAGE SAVED CONTACTS
                    Material(
                      color: const Color(0xFFFFFEFC),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _showManageContacts,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Manage saved contacts',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Edit, remove or set primary',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: AppColors.orange,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // MINIMUM CONTACTS RULE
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
                            'At least one contact required',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'You must keep at least one valid active emergency contact before removing the last one.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      '${_contacts.length} of 3 contacts added',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // STICKY ADD BUTTON
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 54,
            width: double.infinity,
            child: ElevatedButton(
              // 3 contacts hone par button disabled
              onPressed:
                  canAdd && !_isLoading && !_isBusy && _errorMessage == null
                  ? () => _openContactForm()
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                canAdd ? 'Add Emergency Contact' : 'Maximum 3 Contacts Added',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
