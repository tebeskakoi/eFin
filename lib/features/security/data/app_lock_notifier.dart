import 'dart:async';

import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/features/security/data/security_providers.dart';
import 'package:fintuck/features/security/domain/app_lock_error.dart';
import 'package:fintuck/features/security/domain/security_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppLockState {
  const AppLockState({
    required this.isLocked,
    required this.hasPin,
    required this.isBiometricEnabled,
    this.failedAttempts = 0,
    this.blockedUntil,
  });

  final bool isLocked;
  final bool hasPin;
  final bool isBiometricEnabled;
  final int failedAttempts;
  final DateTime? blockedUntil;

  bool get isBlocked =>
      blockedUntil != null && blockedUntil!.isAfter(DateTime.now());

  int get remainingAttempts {
    final left = SecurityConstants.maxAttemptsBeforeBlock - failedAttempts;
    return left > 0 ? left : 0;
  }

  AppLockState copyWith({
    bool? isLocked,
    bool? hasPin,
    bool? isBiometricEnabled,
    int? failedAttempts,
    DateTime? blockedUntil,
    bool clearBlockedUntil = false,
  }) {
    return AppLockState(
      isLocked: isLocked ?? this.isLocked,
      hasPin: hasPin ?? this.hasPin,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      blockedUntil: clearBlockedUntil
          ? null
          : (blockedUntil ?? this.blockedUntil),
    );
  }
}

class AppLockNotifier extends AsyncNotifier<AppLockState> {
  Timer? _lockTimer;
  DateTime? _backgroundedAt;
  bool _verifying = false;

  @override
  Future<AppLockState> build() async {
    ref.onDispose(() => _lockTimer?.cancel());

    final pinService = ref.read(pinServiceProvider);
    final attemptsService = ref.read(pinAttemptsServiceProvider);

    final hasPin = await pinService.hasPin();
    final bio = await pinService.isBiometricEnabled();
    final blockedUntil = await attemptsService.getBlockedUntil();
    final attempts = await attemptsService.getFailedAttempts();

    return AppLockState(
      isLocked: hasPin,
      hasPin: hasPin,
      isBiometricEnabled: bio,
      failedAttempts: attempts,
      blockedUntil: blockedUntil,
    );
  }

  void onBackground() {
    _lockTimer?.cancel();

    final current = state.value;
    if (current == null || !current.hasPin || current.isLocked) {
      _backgroundedAt = null;
      return;
    }

    _backgroundedAt = DateTime.now();
    _lockTimer = Timer(SecurityConstants.lockGracePeriod, () {
      _backgroundedAt = null;
      _lockTimer = null;
      lock();
    });
  }

  void onForeground() {
    final backgroundedAt = _backgroundedAt;
    _backgroundedAt = null;
    _lockTimer?.cancel();
    _lockTimer = null;

    if (backgroundedAt == null) return;

    final elapsed = DateTime.now().difference(backgroundedAt);
    if (elapsed >= SecurityConstants.lockGracePeriod) lock();
  }

  void lock() {
    final current = state.value;
    if (current == null || !current.hasPin) return;
    state = AsyncData(current.copyWith(isLocked: true));
  }

  Future<void> unlock() async {
    final current = state.value;
    if (current == null) return;

    await ref.read(pinAttemptsServiceProvider).resetAttempts();
    state = AsyncData(
      current.copyWith(
        isLocked: false,
        clearBlockedUntil: true,
        failedAttempts: 0,
      ),
    );
  }

  Future<SecurityResult<bool>> verifyPin(String pin) async {
    if (_verifying) {
      return const SecurityFailure(AppLockError.verificationInProgress);
    }
    final current = state.value;
    if (current == null || !current.hasPin) {
      return const SecurityFailure(AppLockError.pinNotSet);
    }

    if (current.isBlocked) return const SecurityFailure(AppLockError.blocked);

    _verifying = true;
    try {
      final ok = await ref.read(pinServiceProvider).verifyPin(pin);
      if (ok) {
        await unlock();
        return const SecuritySuccess(true);
      }

      final pinAttemptsService = ref.read(pinAttemptsServiceProvider);

      await pinAttemptsService.registerFailedAttempt();
      final attempts = await pinAttemptsService.getFailedAttempts();
      final blockedUntil = await pinAttemptsService.getBlockedUntil();

      state = AsyncData(
        current.copyWith(
          failedAttempts: attempts,
          blockedUntil: blockedUntil,
          clearBlockedUntil: blockedUntil == null,
        ),
      );

      return blockedUntil != null
          ? const SecurityFailure(AppLockError.blocked)
          : const SecurityFailure(AppLockError.wrongPin);
    } finally {
      _verifying = false;
    }
  }

  Future<SecurityResult<bool>> authenticateBiometrically({
    required String reason,
  }) async {
    final current = state.value;
    if (current == null || !current.hasPin || !current.isBiometricEnabled) {
      return const SecurityFailure(AppLockError.biometricsUnavailable);
    }

    final biometric = ref.read(biometricServiceProvider);
    if (!await biometric.isAvailable()) {
      await disableBiometrics();
      return const SecurityFailure(AppLockError.biometricsUnavailable);
    }

    if (!await biometric.authenticate(reason: reason)) {
      return const SecurityFailure(AppLockError.biometricsAuthFailed);
    }

    await unlock();
    return const SecuritySuccess(true);
  }

  Future<SecurityResult<bool>> enableBiometrics({
    required String reason,
  }) async {
    unawaited(
      ref.read(analyticsProvider).track(const AppLockBiometricEnabled()),
    );

    final current = state.value;
    if (current == null || !current.hasPin) {
      return const SecurityFailure(AppLockError.pinNotSet);
    }

    final biometric = ref.read(biometricServiceProvider);
    if (!await biometric.isAvailable()) {
      return const SecurityFailure(AppLockError.biometricsCannotEnable);
    }

    if (!await biometric.authenticate(reason: reason)) {
      return const SecurityFailure(AppLockError.biometricsEnableFailed);
    }

    await ref.read(pinServiceProvider).setBiometricEnabled(true);
    state = AsyncData(current.copyWith(isBiometricEnabled: true));
    return const SecuritySuccess(true);
  }

  Future<void> disableBiometrics() async {
    await ref.read(pinServiceProvider).setBiometricEnabled(false);
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(isBiometricEnabled: false));
  }

  Future<void> savePin(String pin) async {
    unawaited(ref.read(analyticsProvider).track(const AppLockPinEnabled()));

    await ref.read(pinServiceProvider).setPin(pin);
    await ref.read(pinAttemptsServiceProvider).resetAttempts();
    final bio = await ref.read(pinServiceProvider).isBiometricEnabled();
    state = AsyncData(
      AppLockState(isLocked: false, hasPin: true, isBiometricEnabled: bio),
    );
  }

  Future<void> removePin() async {
    await ref.read(pinServiceProvider).removePin();
    await ref.read(pinAttemptsServiceProvider).resetAttempts();
    state = const AsyncData(
      AppLockState(isLocked: false, hasPin: false, isBiometricEnabled: false),
    );
  }

  void refreshBlockout() {
    final current = state.value;
    if (current == null || current.blockedUntil == null) return;
    if (!current.isBlocked) {
      state = AsyncData(current.copyWith(clearBlockedUntil: true));
    } else {
      state = AsyncData(current.copyWith());
    }
  }
}

final appLockProvider = AsyncNotifierProvider<AppLockNotifier, AppLockState>(
  AppLockNotifier.new,
);
