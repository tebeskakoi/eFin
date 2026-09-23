import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _keyActiveWorkspaceUuid = 'active_workspace_uuid';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  String? get activeWorkspaceUuid =>
      _prefs.getString(_keyActiveWorkspaceUuid);

  Future<void> setActiveWorkspaceUuid(String uuid) async {
    await _prefs.setString(_keyActiveWorkspaceUuid, uuid);
  }
}

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  throw UnimplementedError('PreferencesService не инициализирован');
});