import 'package:fintuck/data/local/database_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final activeWorkspaceUuidProvider = StreamProvider<String?>((ref) {
  return ref.watch(appStateDaoProvider).watchActiveWorkspaceUuid();
});
