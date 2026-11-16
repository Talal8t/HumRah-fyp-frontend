import 'package:flutter/material.dart';
import 'package:fyp/theme/app_colors.dart';
import 'package:fyp/widgets/drawer.dart';

class Profileheadercard extends StatelessWidget {
  final String userName;
  final String userEmail;
  final HumRahMode mode;
  bool get isDriver => mode == HumRahMode.driver;
  const Profileheadercard({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.mode,
  });
  @override
  Widget build(BuildContext context) {
    return // BASIC PROFILE CARD
    Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Color(0xFFFFE6D6),
                child: Icon(Icons.person, color: AppColors.orange),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      userEmail,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            isDriver ? '● Driver Mode' : '● Rider Mode',
            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
