import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  // ----- UUID активного пространства ------------------------------------------

  static const _keyActiveWorkspaceUuid = 'active_workspace_uuid';

  String? get activeWorkspaceUuid => _prefs.getString(_keyActiveWorkspaceUuid);

  Future<void> setActiveWorkspaceUuid(String uuid) async {
    await _prefs.setString(_keyActiveWorkspaceUuid, uuid);
  }

  bool get hasActiveWorkspace => activeWorkspaceUuid != null;
}

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  throw UnimplementedError('PreferencesService не инициализирован');
});
