import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// every color in the app
class AppColors {
  // titles, text and the big buttons
  static const darkGreen = Color(0xFF183C31);
  // difficulty pills and the bottom nav bubble
  static const lime = Color(0xFFDDECB5);
  // background behind every screen
  static const cream = Color(0xFFF7F5EF);
  // date lines and the log out link
  static const orange = Color(0xFFB8481B);
  // smaller text like locations and "8 going"
  static const grey = Color(0xFF66665E);
  // thin lines and box borders
  static const border = Color(0xFFDDDCD2);
  // text boxes, meeting spot card and bookmark button
  static const white = Colors.white;
}

// the app's look, fonts, buttons, fields, chips and nav
class AppTheme {
  // min button size so it's easy to tap
  static const double minTouch = 44;

  static ThemeData light() {
    final base = ThemeData(useMaterial3: true);

    // text sizes, set first so inter loads the bold weights
    final sized = base.textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontSize: 38,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.1,
      ),
      headlineMedium: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.15,
      ),
      titleLarge: const TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      bodyLarge: const TextStyle(fontSize: 16),
      bodyMedium: const TextStyle(fontSize: 15, height: 1.4),
      bodySmall: const TextStyle(fontSize: 13),
      labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );

    // inter everywhere, dark green by default
    final text = GoogleFonts.interTextTheme(
      sized,
    ).apply(bodyColor: AppColors.darkGreen, displayColor: AppColors.darkGreen);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.cream,

      // colors for flutter's built in widgets
      colorScheme: const ColorScheme.light(
        primary: AppColors.darkGreen,
        onPrimary: AppColors.white,
        secondary: AppColors.lime,
        onSecondary: AppColors.darkGreen,
        surface: AppColors.white,
        onSurface: AppColors.darkGreen,
        outline: AppColors.border,
        error: AppColors.orange,
      ),

      // grey for smaller text
      textTheme: text.copyWith(
        bodyMedium: text.bodyMedium?.copyWith(color: AppColors.grey),
        bodySmall: text.bodySmall?.copyWith(color: AppColors.grey),
      ),

      // styling for the top bar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkGreen,
        ),
      ),

      // styling for the big green buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: AppColors.white,
          // week 2: the lime you are hosting button
          disabledBackgroundColor: AppColors.lime,
          disabledForegroundColor: AppColors.darkGreen,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // week 2: outlined pill buttons
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkGreen,
          backgroundColor: AppColors.white,
          minimumSize: const Size(minTouch, minTouch),
          side: const BorderSide(color: AppColors.darkGreen),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // week 2: details and gear tabs
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.darkGreen,
        unselectedLabelColor: AppColors.grey,
        indicatorColor: AppColors.darkGreen,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: AppColors.border,
        labelStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
      ),

      // week 2: toggles and the cell service picker
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.darkGreen,
          selectedBackgroundColor: AppColors.darkGreen,
          selectedForegroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(minTouch, 48),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // week 2: gear checkboxes, green when packed
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.darkGreen;
          return AppColors.white;
        }),
        side: const BorderSide(color: AppColors.grey, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),

      // week 2: the packed progress bar on the crew gear card
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.darkGreen,
        linearTrackColor: AppColors.white,
      ),

      // week 2: the message after publishing
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkGreen,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: GoogleFonts.inter(
          fontSize: 15,
          color: AppColors.white,
        ),
      ),

      // week 2: popups
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.cream,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: AppColors.darkGreen,
        ),
      ),

      // styling for text links
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.darkGreen,
          minimumSize: const Size(minTouch, minTouch),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // keeps icon buttons big enough to tap
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouch, minTouch),
        ),
      ),

      // styling for text boxes
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: GoogleFonts.inter(color: AppColors.grey, fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkGreen, width: 1.5),
        ),
        // week 2: orange error outline and message
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.orange),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        errorStyle: GoogleFonts.inter(color: AppColors.orange, fontSize: 13),
      ),

      // styling for the filter chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cream,
        selectedColor: AppColors.darkGreen,
        showCheckmark: false,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),

      // thin divider lines
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      // bottom nav with the lime bubble
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.cream,
        indicatorColor: AppColors.lime,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.darkGreen : AppColors.grey,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.darkGreen : AppColors.grey,
          );
        }),
      ),
    );
  }
}
