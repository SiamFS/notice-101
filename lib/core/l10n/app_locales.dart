import 'package:material_ui/material_ui.dart';

/// The languages the app supports (brief → Stack and rules: Bangla and
/// English).
abstract final class AppLocales {
  static const english = Locale('en');
  static const bangla = Locale('bn');

  static const supported = [english, bangla];
  static const fallback = english;
}
