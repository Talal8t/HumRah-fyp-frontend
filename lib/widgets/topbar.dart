import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';

class HumRahTopBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onSafetyTap;

  final bool showBackButton;
  final bool safetyIconOnly;

  const HumRahTopBar({
    super.key,
    required this.onMenuTap,
    required this.onSafetyTap,
    this.showBackButton = false,
    this.safetyIconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final double sideWidth = safetyIconOnly ? 48 : 76;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),

      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          // LEFT: MENU OR BACK BUTTON
          SizedBox(
            width: sideWidth,
            child: Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: onMenuTap,
                icon: Icon(showBackButton ? Icons.arrow_back : Icons.menu),
                color: AppColors.black,
              ),
            ),
          ),

          // CENTER: HUMRAH BRAND
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.handshake_outlined,
                  size: 22,
                  color: AppColors.orange,
                ),

                const SizedBox(width: 4),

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
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // RIGHT: SAFETY BUTTON
          SizedBox(
            width: sideWidth,
            child: safetyIconOnly
                ? IconButton(
                    tooltip: 'Safety',
                    onPressed: onSafetyTap,
                    icon: const Icon(Icons.shield_outlined),
                    color: AppColors.orange,
                  )
                : TextButton.icon(
                    onPressed: onSafetyTap,
                    icon: const Icon(Icons.shield_outlined, size: 18),
                    label: const Text('Safety', style: TextStyle(fontSize: 11)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.grey,
                      padding: EdgeInsets.zero,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
