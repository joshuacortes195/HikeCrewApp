import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

// green header with the logo pill
// week 3: own file so sign up can use it
// week 4: plain color now, no photo
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, this.height = 270});

  final double height; // sign up uses a shorter header

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: height,
          width: double.infinity,
          color: AppColors.darkGreen,
        ),
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: const ShapeDecoration(
              color: AppColors.cream,
              shape: StadiumBorder(),
            ),
            // mountain icon and "hike crew"
            child: Row(
              children: [
                const Icon(
                  Icons.landscape_outlined,
                  color: AppColors.darkGreen,
                ),
                const SizedBox(width: 8),
                Text(
                  'hike crew',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppColors.darkGreen,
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
