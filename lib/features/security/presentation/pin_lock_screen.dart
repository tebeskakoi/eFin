import 'dart:async';

import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/security/data/app_lock_notifier.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_header.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_input_view.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_keyboard_button.dart';
import 'package:fintuck/features/user/data/active_user_provider.dart';
import 'package:fintuck/shared/widgets/base/app_dialog_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_alert_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  Timer? _blockedTimer;

  @override
  void initState() {
    super.initState();
    _startBlockedTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onBiometrics());
  }

  @override
  void dispose() {
    _blockedTimer?.cancel();
    super.dispose();
  }

  void _startBlockedTicker() {
    _blockedTimer?.cancel();
    _blockedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final state = ref.read(appLockProvider).value;
      if (state?.blockedUntil != null) {
        ref.read(appLockProvider.notifier).refreshBlockout();
      }
    });
  }

  Future<void> _onCompleted(String pin, PinInputController controller) async {
    final ok = await ref.read(appLockProvider.notifier).verifyPin(pin);
    if (!mounted) return;

    if (ok.valueOrNull == true) return controller.playSuccess();

    await controller.playError();
  }

  Future<void> _onBiometrics() async {
    final state = await ref.read(appLockProvider.future);
    if (!mounted) return;
    if (!state.isBiometricEnabled || state.isBlocked) return;

    await ref
        .read(appLockProvider.notifier)
        .authenticateBiometrically(reason: context.l10n.biometricReason);
  }

  Future<void> _onForgotPin() async {
    final user = (await ref.read(activeUserProvider.future)).valueOrNull;
    final isOnline = user?.firebaseUid != null;
    if (!mounted) return;

    final l10n = context.l10n;

    await AppAlertDialog.show(
      context,
      title: l10n.pinForgotTitle,
      content: isOnline
          ? l10n.pinForgotContentOnline
          : l10n.pinForgotContentOffline,
      firstButtonBuilder: (_) => AppDialogButton(
        l10n.pinForgotCancel,
        type: AppDialogButtonType.cancel,
      ),
      secondButtonBuilder: (_) => AppDialogButton(
        isOnline
            ? l10n.pinForgotConfirmOnline
            : l10n.pinForgotConfirmOffline,
        type: isOnline
            ? AppDialogButtonType.destructive
            : AppDialogButtonType.primary,
        action: () async {
          if (!isOnline) return;
          await ref.read(authRepositoryProvider).signOut();
          await ref.read(appLockProvider.notifier).removePin();
        },
      ),
    );
  }

  String _blockedCountdown(DateTime blockedUntil) {
    final left = blockedUntil.difference(DateTime.now());
    if (left.isNegative) return '';
    final m = left.inMinutes;
    final s = left.inSeconds % 60;
    if (m > 0) {
      return context.l10n.pinBlockedCountdownInMinutes('$m:${s.toString().padLeft(2, '0')}');
    }
    return context.l10n.pinBlockedCountdownInSeconds('$s');
  }

  Widget? _buildHint(AppLockState state, bool showBio) {
    if (state.isBlocked) {
      return AppText(
        _blockedCountdown(state.blockedUntil!),
        style: AppTypography.textBodySmall,
        color: context.colors.negative,
      );
    }
    if (showBio) {
      return AppText(
        context.l10n.pinBiometricHint,
        style: AppTypography.textBodySmall,
        color: context.colors.textSecondary,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final lockAsync = ref.watch(appLockProvider);
    final state = lockAsync.value;
    if (state == null) return const SizedBox.shrink();

    final isBlocked = state.isBlocked;
    final showBio = state.isBiometricEnabled && !isBlocked;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Column(
            children: [
              const Spacer(),
              PinHeader(
                title: context.l10n.pinWelcome,
                subtitle: context.l10n.pinEnterCode,
              ),
              const SizedBox(height: AppSpacing.s32),
              PinInputView(
                onCompleted: _onCompleted,
                disabled: isBlocked,
                hint: _buildHint(state, showBio),
                leading: showBio
                    ? PinKeyboardButton(
                        onPressed: _onBiometrics,
                        child: Icon(
                          Icons.fingerprint_rounded,
                          color: context.colors.primary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.s8),
              if (!isBlocked)
                TextButton(
                  onPressed: _onForgotPin,
                  child: AppText(
                    context.l10n.pinForgotButton,
                    style: AppTypography.buttonSmall,
                    color: context.colors.textSecondary,
                  ),
                )
              else
                const SizedBox(height: AppSpacing.s32),
            ],
          ),
        ),
      ),
    );
  }
}
