import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

TextStyle appTextStyle({
  required String font,
  Color? color,
  double? fontSize,
  FontWeight? fontWeight,
  double? letterSpacing,
  FontStyle? fontStyle,
  TextDecoration? decoration,
  TextOverflow? overflow,
  double? height,
})
{
  switch (font.toLowerCase()) {
    case 'poppins':
      return GoogleFonts.poppins(
        textStyle: _buildTextStyle(color, fontSize, fontWeight, letterSpacing, fontStyle, decoration, overflow, height),
      );
    case 'lato':
      return GoogleFonts.lato(
        textStyle: _buildTextStyle(color, fontSize, fontWeight, letterSpacing, fontStyle, decoration, overflow, height),
      );
    case 'lexend':
      return GoogleFonts.lexend(
        textStyle: _buildTextStyle(color, fontSize, fontWeight, letterSpacing, fontStyle, decoration, overflow, height),
      );
    case 'montserrat':
    default:
      return GoogleFonts.montserrat(
        textStyle: _buildTextStyle(color, fontSize, fontWeight, letterSpacing, fontStyle, decoration, overflow, height),
      );
  }
}
TextStyle _buildTextStyle(
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    FontStyle? fontStyle,
    TextDecoration? decoration,
    TextOverflow? overflow,
    double? height,
    ) {
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
    decoration: decoration,
    overflow: overflow,
    height: height,
  );
}void printRed(String msg) {
  const red = "\x1B[31m";
  const reset = "\x1B[0m";
  print("$red🔴 ERROR: $msg$reset");
}

void printGreen(String msg) {
  const green = "\x1B[32m";
  const reset = "\x1B[0m";
  print("$green🟢 SUCCESS: $msg$reset");
}

void printBlue(String msg) {
  const blue = "\x1B[34m";
  const reset = "\x1B[0m";
  print("$blue🔵 INFO: $msg$reset");
}
