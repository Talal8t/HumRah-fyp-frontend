import 'package:fyp/widgets/humrah_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/app_button.dart';
import 'package:fyp/widgets/topbar.dart';

class GeneralErrorScreen extends StatelessWidget {
  final VoidCallback onRetry;
  const GeneralErrorScreen({super.key, required this.onRetry});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cream,
    body: SafeArea(
      child: Column(
        children: [
          HumRahTopBar(
            showBackButton: true,
            onMenuTap: () => Navigator.pop(context),
            onSafetyTap: () => ScaffoldMessenger.of(context).showSnackBar(
              HumrahSnackBar(
                source: 'general_error_screen.dart:22',
                content: Text(
                  'Safety features are outside this development phase.',
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 80,
                ),
                child: Column(
                  children: [
                    SvgPicture.asset(
                      'assets/images/figma_disconnected_route.svg',
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Something went wrong',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'We couldn’t complete your request. Please try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  title: 'Try Again',
                  onPressed: () {
                    Navigator.pop(context);
                    onRetry();
                  },
                ),
                const SizedBox(height: 12),
                AppButton(
                  title: 'Go Back',
                  variant: AppButtonVariant.outlined,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
