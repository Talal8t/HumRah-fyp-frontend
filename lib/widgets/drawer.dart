import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';

// HumRah ke do modes hain
enum HumRahMode { rider, driver }

class HumRahDrawer extends StatelessWidget {
  final HumRahMode mode;
  final String userName;
  final String userEmail;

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
  });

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

              leading: const CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFFFFE6D6),
                child: Icon(Icons.person_outline, color: AppColors.orange),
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

                  sectionTitle('OTHER'),

                  menuItem(context, 'Notifications', Icons.notifications_none),

                  menuItem(context, 'Safety', Icons.shield_outlined),

                  menuItem(context, 'Settings', Icons.settings_outlined),

                  menuItem(context, 'FAQs', Icons.help_outline),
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
