import 'dart:io';

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's fonts (Lato light, regular and bold; Vazir regular and
/// bold), so goldens
/// show real letters in English and Persian rather than boxes.
Future<void> loadAppFonts() async {
  for (final (family, files) in [
    (
      'Lato',
      [
        'assets/fonts/Lato-Light.ttf',
        'assets/fonts/Lato-Regular.ttf',
        'assets/fonts/Lato-Bold.ttf',
      ],
    ),
    (
      'Vazir',
      [
        'assets/fonts/Vazir/Vazirmatn-Regular.ttf',
        'assets/fonts/Vazir/Vazirmatn-Bold.ttf',
      ],
    ),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File(file).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
}

/// Sets the app font for [language], as the app does when it changes, and
/// back to English after the test.
void useAppFontFor(String language) {
  AppTheme.updateFontFamilyForLocale(Locale(language));
  addTearDown(() => AppTheme.updateFontFamilyForLocale(const Locale('en')));
}
