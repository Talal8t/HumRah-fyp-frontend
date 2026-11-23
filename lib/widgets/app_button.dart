import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppButtonVariant { primary, secondary, outlined, text }

class AppButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;

  final double? width;
  final double height;
  final double borderRadius;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  final AppButtonVariant variant;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final Color loadingColor;
  final bool showShadow;

  final IconData? icon;
  final bool iconOnRight;

  final bool isLoading;
  final String loadingText;

  const AppButton({
    super.key,
    required this.title,
    required this.onPressed,

    this.width = double.infinity,
    this.height = 48,
    this.borderRadius = 8,
    this.fontSize = 15,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),

    this.variant = AppButtonVariant.primary,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.loadingColor = AppColors.black,
    this.showShadow = false,

    this.icon,
    this.iconOnRight = false,

    this.isLoading = false,
    this.loadingText = 'Please wait...',
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;

    final bool isFilled =
        variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.secondary;

    final Color defaultBackground = variant == AppButtonVariant.primary
        ? AppColors.orange
        : variant == AppButtonVariant.secondary
        ? AppColors.black
        : Colors.transparent;

    final Color defaultText = isFilled ? Colors.white : AppColors.orange;

    // Active, disabled and loading colors
    final Color buttonColor = isLoading
        ? loadingColor
        : onPressed == null
        ? (isFilled ? AppColors.border : Colors.transparent)
        : (backgroundColor ?? defaultBackground);

    final Color foreground = isLoading
        ? Colors.white
        : onPressed == null
        ? AppColors.grey
        : (textColor ?? defaultText);

    final radius = BorderRadius.circular(borderRadius);

    return SizedBox(
      width: width,
      height: height,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: radius,

          border: variant == AppButtonVariant.outlined && !isLoading
              ? Border.all(
                  color: onPressed == null
                      ? AppColors.border
                      : (borderColor ?? AppColors.orange),
                )
              : null,

          boxShadow: showShadow && isFilled && onPressed != null
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: padding,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isLoading
                      ? Row(
                          key: const ValueKey('loading'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                loadingText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          key: const ValueKey('normal'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null && !iconOnRight) ...[
                              Icon(icon, color: foreground, size: 20),
                              const SizedBox(width: 8),
                            ],

                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            if (icon != null && iconOnRight) ...[
                              const SizedBox(width: 8),
                              Icon(icon, color: foreground, size: 20),
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
