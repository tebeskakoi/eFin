import 'dart:io';

import 'package:fintuck/core/constants/app_info.dart';
import 'package:fintuck/core/constants/legal_urls.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_images.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:fintuck/shared/widgets/base/app_file_tile.dart';
import 'package:fintuck/shared/widgets/base/app_settings_tile.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_files_group.dart';
import 'package:fintuck/shared/widgets/layout/app_settings_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutAppScreen extends ConsumerStatefulWidget {
  const AboutAppScreen({super.key});

  @override
  ConsumerState<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends ConsumerState<AboutAppScreen> {
  bool _isCopied = false;

  Future<void> _copySupportData() async {
    final appStateDao = ref.read(appStateDaoProvider);
    final user = await appStateDao.getActiveUser();
    final ws = await appStateDao.getActiveWorkspace();
    final sessionUuid = await appStateDao.getCurrentSessionUuid();

    final report =
        '''
=== Fintuck Support ===
Version: ${AppInfo.version} (${AppInfo.buildNumber})
OS: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}
User UUID: ${user?.uuid}
User firebase UID: ${user?.firebaseUid}
Workspace UUID: ${ws?.uuid}
Session UUID: $sessionUuid
''';

    await Clipboard.setData(ClipboardData(text: report));

    if (!mounted) return;

    setState(() => _isCopied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _isCopied = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s128,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: AppSpacing.s16,
            children: [
              ClipRRect(
                borderRadius: AppRadii.mdAll,
                child: Image.asset(
                  AppImages.appIconForeground,
                  width: AppSizes.appLogoSize,
                  height: AppSizes.appLogoSize,
                  fit: BoxFit.contain,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppText(l10n.appTitle, style: AppTypography.textH2),
                    AppText(
                      l10n.aboutVersion(
                        AppInfo.version,
                        AppInfo.buildNumber.toString(),
                      ),
                      style: AppTypography.textCaption,
                      color: context.colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s32),

          AppText(l10n.aboutContactHeader, style: AppTypography.textH3),
          const SizedBox(height: AppSpacing.s8),
          AppSettingsGroup(
            children: [
              AppSettingsTile(
                icon: Icons.email_rounded,
                title: LegalUrls.emailSupport,
                trailingType: AppTileTrailing.externalLink,
                onTap: () => context.launchUrlSafe(
                  'mailto:${LegalUrls.emailSupport}',
                  mode: LaunchMode.externalApplication,
                ),
              ),
              AppSettingsTile(
                icon: Icons.telegram_rounded,
                title: l10n.aboutTelegramName,
                subtitle: LegalUrls.telegramSupportHandle,
                trailingType: AppTileTrailing.externalLink,
                onTap: () => context.launchUrlSafe(LegalUrls.telegramSupport),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),

          AppText(l10n.aboutDocumentsHeader, style: AppTypography.textH3),
          const SizedBox(height: AppSpacing.s8),
          AppFilesGroup(
            children: [
              AppFileTile(
                title: l10n.aboutPrivacyPolicy,
                onTap: () => context.launchUrlSafe(LegalUrls.privacyPolicy),
              ),
              AppFileTile(
                title: l10n.aboutTermsOfUse,
                onTap: () => context.launchUrlSafe(LegalUrls.termsOfUse),
              ),
              AppFileTile(
                title: l10n.aboutDataConsent,
                onTap: () => context.launchUrlSafe(LegalUrls.dataConsent),
              ),
              AppFileTile(
                title: l10n.aboutOpenSourceLicenses,
                onTap: () =>
                    showLicensePage(context: context, useRootNavigator: true),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s32),

          AppButton(
            _isCopied ? l10n.aboutCopied : l10n.aboutCopySupportData,
            _copySupportData,
          ),
        ],
      ),
    );
  }
}
