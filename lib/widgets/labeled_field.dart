import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

// a label with a text box under it, the login fields and every box on the create hike form
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
    this.obscureText = false,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  // week 2: the error line under the box on the create hike form
  final FormFieldValidator<String>? validator;
  // week 2: the date and time boxes open a picker instead of the keyboard
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  // week 4: hides the letters in the password boxes
  final bool obscureText;
  // week 4: the plan box on create hike is a few lines tall
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          readOnly: readOnly,
          onTap: onTap,
          obscureText: obscureText,
          maxLines: maxLines,
          // week 3: no light example text inside the box
          decoration: InputDecoration(suffixIcon: suffixIcon),
        ),
      ],
    );
  }
}

// the bold green label above a box, like "Email" or "Cell service"
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.darkGreen,
      ),
    );
  }
}
