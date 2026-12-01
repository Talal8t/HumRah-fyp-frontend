import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';

class AppLocationField extends StatelessWidget {
  final String label;
  final String hint;

  final TextEditingController controller;

  final Color dotColor;
  final IconData trailingIcon;

  final ValueChanged<String> onChanged;

  final VoidCallback? onIconPressed;

  // Location field focus control karne ke liye
  final FocusNode? focusNode;

  // Field select hone par callback
  final VoidCallback? onTap;

  const AppLocationField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.dotColor,
    required this.trailingIcon,
    required this.onChanged,
    this.onIconPressed,
    this.focusNode,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Location indicator
        Container(
          width: 14,
          height: 14,

          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                label,

                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              TextField(
                controller: controller,

                focusNode: focusNode,

                onTap: onTap,

                onChanged: onChanged,

                textCapitalization: TextCapitalization.words,

                style: const TextStyle(fontSize: 14, color: AppColors.black),

                decoration: InputDecoration(
                  hintText: hint,

                  border: InputBorder.none,

                  isDense: true,

                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        IconButton(
          onPressed: onIconPressed,

          icon: Icon(trailingIcon),

          color: AppColors.orange,
        ),
      ],
    );
  }
}
