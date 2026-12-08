import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

// dark green header at the top of the login screen with the hike crew logo pill in the corner
// week 3: moved out of the login screen so sign up can use it too
// week 4: a plain color now instead of the rock photo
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
            // the mountain icon and "hike crew" text inside the logo pill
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
