import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  static TextStyle flashcardFront(Color color) => GoogleFonts.fraunces(
    fontSize: 28,
    fontWeight: FontWeight.w500,
    color: color,
  );

  static TextStyle screenTitle(Color color) => GoogleFonts.fraunces(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle sectionTitle(Color color) => GoogleFonts.publicSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle body(Color color) => GoogleFonts.publicSans(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: color,
  );

  static TextStyle caption(Color color) => GoogleFonts.publicSans(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: color,
  );

  static TextStyle buttonLabel(Color color) => GoogleFonts.publicSans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color,
  );
}
