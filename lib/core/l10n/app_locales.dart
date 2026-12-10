import 'package:material_ui/material_ui.dart';

/// The languages the app supports: English and Bangla.
abstract final class AppLocales {
  static const english = Locale('en');
  static const bangla = Locale('bn');

  static const supported = [english, bangla];
  static const fallback = english;
}
