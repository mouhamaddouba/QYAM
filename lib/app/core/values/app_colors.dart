import 'package:flutter/material.dart';

abstract class AppColors {
  //region light color scheme
  static const Color primary = Color(0xFF3B4CCA);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE4E7FF);
  static const Color onPrimaryContainer = Color(0xFF111A57);

  static const Color secondary = Color(0xFF0F9F95);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFCFF4EF);
  static const Color onSecondaryContainer = Color(0xFF00332F);

  static const Color error = Color(0xFFD93F4C);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFE1E3);
  static const Color onErrorContainer = Color(0xFF410002);

  static const Color outline = Color(0xFF7B7F99);
  static const Color darkOutline = Color(0xFFA3A8C6);

  static const Color background = Color(0xFFF5F6FB);
  static const Color onBackground = Color(0xFF161936);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF161936);
  static const Color surfaceVariant = Color(0xFFE6E8F3);
  static const Color onSurfaceVariant = Color(0xFF474B66);

  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);

  static const Color containerTab = Color(0xFFE4E7FF);
  static const Color darkContainerTab = Color(0xFF262D63);
  //endregion light color scheme

  //region dark color scheme
  static const Color darkPrimary = Color(0xFFA7B2FF);
  static const Color darkOnPrimary = Color(0xFF14194A);
  static const Color darkPrimaryContainer = Color(0xFF222A5E);
  static const Color darkOnPrimaryContainer = Color(0xFFE4E7FF);
  static const Color darkSecondary = Color(0xFF5FE0D1);
  static const Color darkOnSecondary = Color(0xFF00332F);
  static const Color darkSecondaryContainer = Color(0xFF0C4A45);
  static const Color darkOnSecondaryContainer = Color(0xFFCFF4EF);
  static const Color darkError = Color(0xFFffb4ab);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000a);
  static const Color darkOnErrorContainer = Color(0xFFffdad6);
  static const Color darkBackground = Color(0xFF0C0F21);
  static const Color darkOnBackground = Color(0xFFE5E7F6);
  static const Color darkSurface = Color(0xFF161A33);
  static const Color darkOnSurface = Color(0xFFE5E7F6);
  static const Color darkSurfaceVariant = Color(0xFF2A2F52);
  static const Color darkOnSurfaceVariant = Color(0xFFC3C7E2);
  static const Color darkShadow = Color(0xFF000000);
  static const Color darkScrim = Color(0xFF000000);
  //endregion dark color scheme

  // //region primary ligh
  static const Color white01 = Colors.white;
  static const Color whiteBlue = Color(0xFFF1F3FC);
  static const Color iconLight = onLight300;
  static const Color gray01 = Color(0xFFF5F5F4);
  static const Color gray02 = Color(0xFFD9D9D9);
  static const Color gray03 = Color(0xFF959494);
  static const Color gray04 = Color(0xFFfafafa);
  static const Color onLight300 = Color(0xFF939393);
  static const Color onLight500 = Color(0xFFF0F0F0);
  static const Color black00 = Color(0x00000000);
  static const Color black01 = Color(0xFF08010E);
  static const Color black02 = Color(0x8f000000);
  static const Color red01 = Color(0xFFEA6666);

  //region usecase dialog
  static const Color errorLight = Color(0xFFD93F4C);
  static const Color warningLight = Color(0xFFF2A33A);
  static const Color successLight = Color(0xFF1FA971);

  //region accents
  static const Color violet = Color(0xFF6A4DE0);
  static const Color darkVioletGlow = Color(0xFF8C7BFF);
  static const Color amber = Color(0xFFF2A33A);
  static const Color mint = Color(0xFF1FB89F);
  static const Color rose = Color(0xFFE85D75);

  //region gradient light
  static const LinearGradient linearGradient01 = LinearGradient(
    begin: AlignmentDirectional.bottomStart,
    end: AlignmentDirectional.topEnd,
    colors: [primary, violet],
  );

  //region gradient dark
  static const LinearGradient darkLinearGradient01 = LinearGradient(
    begin: AlignmentDirectional.bottomStart,
    end: AlignmentDirectional.topEnd,
    colors: [Color(0xFF3B4CCA), darkVioletGlow],
  );

  //region gradient of the active (now) class
  static const LinearGradient liveGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [mint, secondary],
  );
}
