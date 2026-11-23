import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/security/data/app_lock_notifier.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_header.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_input_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  String? _firstPin;
  bool _isConfirming = false;
  bool _isSaving = false;

  Future<void> _onCompleted(String pin, PinInputController controller) async {
    if (_isSaving) return;

    if (!_isConfirming) {
      controller.playSuccess();
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() {
        _firstPin = pin;
        _isConfirming = true;
      });
      controller.reset();
      return;
    }

    if (pin != _firstPin) {
      await controller.playError(context.l10n.pinSetupMismatch);
      if (!mounted) return;
      setState(() {
        _firstPin = null;
        _isConfirming = false;
      });
      return;
    }

    _isSaving = true;
    controller.playSuccess();
    await ref.read(appLockProvider.notifier).savePin(pin);
    if (!mounted) return;
    Navigator.of(context).pop();
  }




  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      children: [
        const Spacer(),
        PinHeader(
          title: _isConfirming
              ? l10n.pinSetupConfirmTitle
              : l10n.pinSetupCreateTitle,
          subtitle: _isConfirming
              ? l10n.pinSetupConfirmSubtitle
              : l10n.pinSetupCreateSubtitle,
        ),
        const SizedBox(height: AppSpacing.s16),
        PinInputView(onCompleted: _onCompleted),
        const SizedBox(height: AppSpacing.s64),
      ],
    );
  }
}
