import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:fyp/Screens/Common/loginscreen.dart';
import 'package:fyp/services/api_service.dart';
import 'package:fyp/services/session_service.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/notification_badge.dart';

// HumRah ke do modes hain
enum HumRahMode { rider, driver }

class HumRahDrawer extends StatelessWidget {
  final HumRahMode mode;
  final String userName;
  final String userEmail;
  // Backend se received profile photo
  final Uint8List? profilePhoto;
  // Ye functions parent screen se milenge
  final VoidCallback onProfileTap;
  final VoidCallback onSwitchModeTap;
  final ValueChanged<String> onMenuItemTap;

  const HumRahDrawer({
    super.key,
    required this.mode,
    required this.userName,
    required this.userEmail,
    required this.onProfileTap,
    required this.onSwitchModeTap,
    required this.onMenuItemTap,
    this.profilePhoto,
  });
  // Photo available na ho to naam ke initials show karo
  String getInitials() {
    final name = userName.trim();

    if (name.isEmpty || name == 'Name not added') {
      return '?';
    }

    final names = name.split(RegExp(r'\s+'));

    if (names.length == 1) {
      return names.first[0].toUpperCase();
    }

    return (names.first[0] + names.last[0]).toUpperCase();
  }

  Future<void> logout(BuildContext context) async {
    // Logout ki loading state
    bool isLoggingOut = false;

    // Error message store karne ke liye
    String? errorMessage;

    // User se logout ki confirmation lo
    final bool? serverRevoked = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return PopScope(
              canPop: !isLoggingOut,
              child: AlertDialog(
                title: const Text('Logout'),

                content: Text(
                  isLoggingOut
                      ? 'Logging out...'
                      : errorMessage ?? 'Are you sure you want to logout?',
                ),

                actions: [
                  TextButton(
                    // Logout chal raha ho to cancel disable karo
                    onPressed: isLoggingOut
                        ? null
                        : () {
                            Navigator.pop(dialogContext);
                          },
                    child: const Text('Cancel'),
                  ),

                  TextButton(
                    // Dobara logout request bhejne se roko
                    onPressed: isLoggingOut
                        ? null
                        : () async {
                            setDialogState(() {
                              isLoggingOut = true;
                              errorMessage = null;
                            });

                            // Services ke objects banao
                            final api = ApiService();
                            final session = SessionService();

                            try {
                              // Backend aur mobile se logout karo
                              final result = await session.logout(api);

                              if (!dialogContext.mounted) return;

                              // Logout ka result wapas bhejo
                              Navigator.pop(dialogContext, result);
                            } catch (_) {
                              if (!dialogContext.mounted) return;

                              setDialogState(() {
                                isLoggingOut = false;
                                errorMessage =
                                    'Unable to logout. Please try again.';
                              });
                            } finally {
                              // HTTP client ke resources release karo
                              api.close();
                            }
                          },

                    child: Text(isLoggingOut ? 'Logging out...' : 'Logout'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    // User cancel kare to logout mat karo
    if (serverRevoked == null || !context.mounted) {
      return;
    }

    // Server logout confirm nahi hua
    if (!serverRevoked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Logged out locally. Server logout could not be confirmed.',
          ),
        ),
      );
    }

    // Purani tamam screens remove karke login kholo
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const Loginscreen()),
      (route) => false,
    );
  }

  // Rider aur Driver check karne ke liye
  bool get isDriver => mode == HumRahMode.driver;

  // Pehle drawer close, phir selected action
  void selectItem(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  // Reusable menu item
  Widget menuItem(
    BuildContext context,
    String title,
    IconData icon, {
    bool selected = false,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.orange : AppColors.grey),

      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: selected ? AppColors.orange : AppColors.black,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),

      // Optional widget right side par show karo
      trailing: trailing,

      tileColor: selected ? const Color(0xFFFFEDE0) : Colors.transparent,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),

      onTap: () {
        selectItem(context, () => onMenuItemTap(title));
      },
    );
  }

  // Section headings
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.5,
          color: AppColors.grey,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 310,
      backgroundColor: const Color(0xFFF8F6F2),

      child: SafeArea(
        child: Column(
          children: [
            // PROFILE HEADER
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),

              leading: CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFFFE6D6),

                // Actual photo available hai ya nahi
                child: profilePhoto == null
                    ? Text(
                        getInitials(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.orange,
                        ),
                      )
                    : ClipOval(
                        child: Image.memory(
                          profilePhoto!,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,

                          // Image display na ho to initials show karo
                          errorBuilder: (context, error, stackTrace) {
                            return Text(
                              getInitials(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.orange,
                              ),
                            );
                          },
                        ),
                      ),
              ),

              title: Text(
                userName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Text(
                userEmail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),

              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.orange,
              ),

              onTap: () {
                selectItem(context, onProfileTap);
              },
            ),

            const Divider(),

            // SCROLLABLE MENU ITEMS
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),

                children: [
                  sectionTitle('QUICK ACTIONS'),

                  // Profile shared between both modes
                  ListTile(
                    leading: const Icon(
                      Icons.person_outline,
                      color: AppColors.orange,
                    ),
                    title: const Text('Profile'),
                    onTap: () {
                      selectItem(context, onProfileTap);
                    },
                  ),

                  menuItem(
                    context,
                    isDriver ? 'Offer a Ride' : 'Find a Ride',
                    isDriver ? Icons.add : Icons.search,
                    selected: true,
                  ),

                  menuItem(context, 'My Rides', Icons.directions_car_outlined),

                  menuItem(
                    context,
                    'Upcoming Rides',
                    Icons.calendar_today_outlined,
                  ),

                  menuItem(context, 'Regular Groups', Icons.groups_outlined),
// User ke saved routes
                  menuItem(context, 'Saved Routes', Icons.bookmark_outline),

                  // User ki frequently visited locations
                  menuItem(context, 'Saved Places', Icons.location_on_outlined),
                  sectionTitle('OTHER'),

                  menuItem(context, 'Notifications', Icons.notifications_none),
                  menuItem(context, 'Messages', Icons.chat_bubble_outline),

                  menuItem(context, 'Safety', Icons.shield_outlined),

                  menuItem(context, 'Settings', Icons.settings_outlined),

                  menuItem(context, 'FAQs', Icons.help_outline),
                  // Logout ka button
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text(
                      'Logout',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () => logout(context),
                  ),
                ],
              ),
            ),

            // SWITCH MODE BUTTON
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                onPressed: () {
                  selectItem(context, onSwitchModeTap);
                },

                icon: const Icon(Icons.swap_horiz, color: AppColors.orange),

                label: Text(
                  isDriver ? 'Switch to Rider Mode' : 'Switch to Driver Mode',
                ),

                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  foregroundColor: AppColors.black,
                  side: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
