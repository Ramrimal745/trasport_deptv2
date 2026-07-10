import 'dart:ui';

import 'package:flutter/material.dart';

class AppColors {
  static const MaterialColor primarySwatch = MaterialColor(
    0xFFBD6437,
    <int, Color>{
      50:  Color(0xFFF7ECE6), // very light
      100: Color(0xFFECCFC1),
      200: Color(0xFFDEAE98),
      300: Color(0xFFD08D6F),
      400: Color(0xFFC87450),
      500: Color(0xFFBD6437), // Primary
      600: Color(0xFFAC5A31),
      700: Color(0xFF984E2A),
      800: Color(0xFF844223),
      900: Color(0xFF6A351C), // Dark primary
    },
  );

  ///LOGO
  static const Color primaryColor = Color(0xFFBD6437);
  static const Color dashBordTextColor = Color(0xFFFFFFFF);
  static const Color dashBordButtonColor = Color(0xFFB0C4DE);
  static const Color dashBordPlantColor = Color(0xFF000000);
  static const Color sumPlantColor = Color(0xFF333333);
  static const Color profileTextColor = Color(0xFFFFFFFF);

  static const Color secondaryColor = Color(0xFF49bc77);
  static const Color scaffoldColor=Color(0xFFE6EDF6);
  static const Color logoBackgroundColor = Color(0xFFD9D9D9);
  static const Color whiteTextColor = Color(0xFFFFFFFF);
  ///TEXT COLORS
  static const Color primaryTextBlackColor = Color(0xFF000000);
  static const Color primaryTextBlueColor = Color(0xFF1877F2);
  static const Color secondaryTextColor = Color(0x4D101317);

/// main colors in this app only
  static const Color secondaryTextColorPrimary= Color(0xFF1E603D);
  static const secondaryTextColorShade= Color(0xFF5ACA86);
  static const secondaryTextColorAccent = Color(0xFF49bc77);
  static const secondaryTextColorDisabled= Color(0xFFB0C4DE);

  static const Color lightBlue = Color(0xFF83C0CF);
  static const Color pageViewExist = Color(0x4D101317);
  static const Color pageViewBackGround = Color(0xE6EDF6);
  ///form field label colors
  static const Color formLabelColor = Color(0xFF101317);
  static const Color formHintColor = Color(0x4D101317);
  ///checkboxEpty
  static const Color checkBoxEmpty = Color(0x1A101317);
  ///


  static const Color successColor = Colors.green;
}


class AppGradients {
  static const LinearGradient mainGradient = LinearGradient(
    colors: [
      AppColors.lightBlue,
      Color(0xffc3dafe),
      Color(0xffa5b4fc),
      Color(0xffc3dafe),
      AppColors.primaryColor,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient mainGradient2 = LinearGradient(
    colors: [Color(0xFF6A82FB), Color(0xFFFC5C7D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
double getResponsiveFontSize(BuildContext context, {double mobileSize = 16, double tabletSize = 26}) {
  return MediaQuery.of(context).size.width > 600 ? tabletSize : mobileSize;
}