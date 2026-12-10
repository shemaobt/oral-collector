import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../l10n/app_localizations.dart';

const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  _EnglishFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _EnglishFallback<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
];

class _EnglishFallback<T> extends LocalizationsDelegate<T> {
  const _EnglishFallback(this._flutter);

  final LocalizationsDelegate<T> _flutter;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) => _flutter.load(const Locale('en'));

  @override
  bool shouldReload(_EnglishFallback<T> old) => false;
}
