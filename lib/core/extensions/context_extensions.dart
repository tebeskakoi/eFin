import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

extension AppContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  AppCustomColors get colors => Theme.of(this).extension<AppCustomColors>()!;

  Future<T?> showAppBottomSheet<T>(WidgetBuilder builder) {
    return showModalBottomSheet<T>(
      context: this,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: builder,
    );
  }

  Future<void> launchUrlSafe(
    String url, {
    LaunchMode mode = LaunchMode.inAppBrowserView,
  }) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: mode);
    } else {
      debugPrint('Не удалось открыть ссылку: $url');
    }
  }
}
