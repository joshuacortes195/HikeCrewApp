import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

// rock photo at the top of the login screen with the hike crew logo pill in the corner
// week 3: moved out of the login screen so sign up can use it too
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, this.height = 270});

  final double height; // sign up uses a shorter photo

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          'assets/images/rock.jpg',
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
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
