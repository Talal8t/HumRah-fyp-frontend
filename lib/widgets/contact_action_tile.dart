import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';

class ContactActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const ContactActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFFEFC),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        // Parent screen se received click function
        onTap: onTap,

        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 74),

          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),

          child: Row(
            children: [
              // Title aur subtitle available width lenge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              const Icon(
                Icons.chevron_right,
                size: 22,
                color: AppColors.orange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
