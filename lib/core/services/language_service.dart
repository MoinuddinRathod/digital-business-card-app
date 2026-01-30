import 'dart:ui';
import 'package:get/get.dart';

import 'languages/english.dart';
import 'languages/gujarati.dart';
import 'languages/hindi.dart';

class LocalizationService extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': english,
    'hi_IN': hindi,
    'gu_IN': gujarati,
  };
  // selected locale
  static Locale selectedLocale = locales[0]['locale'];

  // supported languages
  static List<Map<String, dynamic>> locales = [
    {'locale': Locale('en', 'US'), 'name': 'English (US)'},
    {'locale': Locale('hi', 'IN'), 'name': 'हिन्दी (भारत)'},
    {'locale': Locale('gu', 'IN'), 'name': 'ગુજરાતી (ભારત)'},
  ];

  // update locale
  static void changeLanguage(Locale locale) {
    Get.updateLocale(locale);
    selectedLocale = locale;
  }
}
