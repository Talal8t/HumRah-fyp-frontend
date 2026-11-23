import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fyp/models/place_result.dart';
import 'package:fyp/services/rider_ride_service.dart';
import 'package:fyp/Screens/Common/safety_security_screen.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/topbar.dart';
import 'package:fyp/widgets/location_picker.dart';

void openRiderSafety(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const SafetySecurityScreen(
        email: 'ahmed.khan@example.com',
        isEmailVerified: false,
        phoneNumber: null,
        isPhoneVerified: false,
      ),
    ),
  );
}

class RiderPage extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? footer;
  final Widget? drawer;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final VoidCallback? onBack;
  final bool sheetFooter;
  const RiderPage({
    super.key,
    required this.title,
    required this.children,
    this.footer,
    this.drawer,
    this.scaffoldKey,
    this.onBack,
    this.sheetFooter = false,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    key: scaffoldKey,
    backgroundColor: AppColors.cream,
    drawer: drawer,
    body: SafeArea(
      child: Column(
        children: [
          HumRahTopBar(
            showBackButton: drawer == null,
            onMenuTap: drawer != null
                ? () => scaffoldKey?.currentState?.openDrawer()
                : onBack ?? () => Navigator.maybePop(context),
            onSafetyTap: () => openRiderSafety(context),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, color: AppColors.orange, size: 8),
                  SizedBox(width: 6),
                  Text(
                    'RIDER MODE',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                ...children,
              ],
            ),
          ),
          if (footer != null)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: BoxDecoration(
                color: sheetFooter ? Colors.white : AppColors.cream,
                borderRadius: sheetFooter
                    ? const BorderRadius.vertical(top: Radius.circular(24))
                    : null,
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Material(color: Colors.transparent, child: footer),
            ),
        ],
      ),
    ),
  );
}

class RiderCard extends StatelessWidget {
  final List<Widget> children;
  final bool selected;
  const RiderCard({super.key, required this.children, this.selected = false});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: selected ? const Color(0xFFFFF8F2) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: selected ? AppColors.orange : AppColors.border),
    ),
    child: Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
}

Widget riderIcon(String name) =>
    SvgPicture.asset('assets/images/figma_$name.svg');
Widget riderInfo(String label, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 7),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
    ],
  ),
);
Widget riderNote(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Text(
    text,
    style: const TextStyle(color: AppColors.grey, fontSize: 12, height: 1.5),
  ),
);

Future<PlaceResult?> chooseRiderLocation(
  BuildContext context,
  String title,
  PlaceResult? initial,
) async {
  final selection = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              riderNote('Sample locations for offline ride matching'),
              ...MockRiderRideService.locations.map(
                (place) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(place.address),
                  leading: const Icon(
                    Icons.place_outlined,
                    color: AppColors.orange,
                  ),
                  onTap: () => Navigator.pop(sheetContext, place),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.map_outlined),
                title: const Text('Search or select on map'),
                onTap: () => Navigator.pop(sheetContext, 'map'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (selection is PlaceResult) return selection;
  if (selection == 'map' && context.mounted) {
    return Navigator.push<PlaceResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LocationPickerScreen(title: title, initialPlace: initial),
      ),
    );
  }
  return null;
}
