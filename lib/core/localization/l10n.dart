import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_localizations.dart';

class L10n {
  static AppLocalizations of(BuildContext context) {
    return AppLocalizations.of(context);
  }

  static const supportedLocales = [
    Locale('en'), // English
    Locale('vi'), // Vietnamese
    Locale('ar'), // Arabic
    Locale('zh'), // Simplified Chinese
    Locale('th'), // Thai
  ];

  static const localizationsDelegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];
}
