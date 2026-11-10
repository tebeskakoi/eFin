import 'package:fintuck/core/constants/legal_urls.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/shared/widgets/base/app_dialog_button.dart';
import 'package:fintuck/shared/widgets/layout/app_alert_dialog.dart';
import 'package:flutter/material.dart';

class LegalConsentDialog {
  static Future<void> show(BuildContext context, VoidCallback action) async {
    final l10n = context.l10n;

    await AppAlertDialog.show(
      context,
      title: l10n.legalConsentTitle,
      content: l10n.legalConsentContent(
        LegalUrls.privacyPolicy,
        LegalUrls.termsOfUse,
        LegalUrls.dataConsent,
      ),
      firstButtonBuilder: (_) => AppDialogButton(
        l10n.legalConsentCancel,
        type: AppDialogButtonType.cancel,
      ),
      secondButtonBuilder: (_) => AppDialogButton(
        l10n.legalConsentAccept,
        type: AppDialogButtonType.primary,
        action: action,
      ),
    );
  }
}
