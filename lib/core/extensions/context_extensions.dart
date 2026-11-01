import 'package:fintuck/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

extension AppContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
