import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:fyp/theme/app_colors.dart';

class AppImageUploadField extends StatelessWidget {
  final String title;
  final XFile? image;
  final VoidCallback onTap;
  // Field mandatory hai ya optional
  final bool isRequired;
  const AppImageUploadField({
    super.key,
    required this.title,
    required this.image,
    required this.onTap,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isRequired ? '$title *' : '$title (optional)',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),

          child: Container(
            height: 82,
            padding: const EdgeInsets.all(10),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),

            child: Row(
              children: [
                if (image == null)
                  const Icon(
                    Icons.upload_file_outlined,
                    size: 26,
                    color: AppColors.orange,
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      File(image!.path),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    image == null
                        ? 'Tap to upload\nJPG, PNG'
                        : 'Selected\nTap to replace',
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 11,
                      color: image == null ? AppColors.grey : AppColors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
