import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:qyam_novers_mobile/app/core/translations/app_translations.dart';
import 'package:qyam_novers_mobile/app/core/themes/app_themes.dart';
import 'package:qyam_novers_mobile/app/core/themes/app_theme_reveal.dart';
import 'package:qyam_novers_mobile/app/core/themes/app_page_transitions.dart';
import 'package:qyam_novers_mobile/app/core/themes/app_scroll_behavior.dart';
import 'package:qyam_novers_mobile/app/core/values/app_strings.dart';
import 'package:qyam_novers_mobile/app/routes/app_pages.dart';

class App extends StatelessWidget {
  const App({
    Key? key,
  }) : super(
          key: key,
        );

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      title: AppStrings.appName.tr,

      // Routing
      getPages: AppPages.pages,
      initialRoute: AppRoutes.splash,
      customTransition: AppDepthTransition(),
      transitionDuration: AppPageTransitions.duration,

      // Smooth iOS-like scrolling everywhere
      scrollBehavior: const AppScrollBehavior(),

      // Circular reveal when the theme or language changes
      builder: (BuildContext context, Widget? child) {
        return AppThemeRevealWidget.wrap(
          child,
        );
      },

      // Theme
      theme: AppThemes.getAppTheme(),
      darkTheme: AppThemes.getAppDarkTheme(),
      themeMode: AppThemes.getAppThemeMode(),

      // Locale
      locale: AppTranslations.getAppLocale(),
      translations: AppTranslations(),
    );
  }
}
