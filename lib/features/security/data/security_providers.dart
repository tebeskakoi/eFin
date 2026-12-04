import 'package:fintuck/features/security/data/biometric_service.dart';
import 'package:fintuck/features/security/data/pin_attempts_service.dart';
import 'package:fintuck/features/security/data/pin_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  ),
);

final pinServiceProvider = Provider<PinService>(
  (ref) => PinService(ref.watch(secureStorageProvider)),
);

final pinAttemptsServiceProvider = Provider<PinAttemptsService>(
  (ref) => PinAttemptsService(ref.watch(secureStorageProvider)),
);

final biometricServiceProvider = Provider<BiometricService>(
  (_) => BiometricService(),
);

final biometricAvailabilityProvider = FutureProvider<bool>(
  (ref) => ref.read(biometricServiceProvider).isAvailable(),
);
