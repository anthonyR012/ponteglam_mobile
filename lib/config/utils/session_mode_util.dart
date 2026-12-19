import 'package:ponte_glam/config/constant/enum_constant.dart';
import 'package:ponte_glam/config/constant/keys_constant.dart';
import 'package:ponte_glam/di/get_it_instance.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionModeStore {
  const SessionModeStore._();

  static SharedPreferences get _prefs => getIt<SharedPreferences>();

  static UserMode get mode {
    switch (_prefs.getString(keyMode)) {
      case 'owner':
        return UserMode.owner;
      case 'worker':
        return UserMode.worker;
      case 'client':
        return UserMode.client;
    }
    final legacyPlace = _prefs.getInt(keyPlace);
    return legacyPlace != null && legacyPlace != -1
        ? UserMode.owner
        : UserMode.client;
  }

  static int? get ownerPlaceId {
    final id = _prefs.getInt(keyPlace);
    return id == -1 ? null : id;
  }

  static int? get workerPlaceId => _prefs.getInt(keyWorkerPlace);

  static Future<void> setClient() async {
    await _prefs.setString(keyMode, UserMode.client.name);
    await _prefs.remove(keyPlace);
    await _prefs.remove(keyWorkerPlace);
  }

  static Future<void> setOwner(int headquarterId) async {
    await _prefs.setString(keyMode, UserMode.owner.name);
    await _prefs.setInt(keyPlace, headquarterId);
    await _prefs.remove(keyWorkerPlace);
  }

  static Future<void> setWorker(int headquarterId) async {
    await _prefs.setString(keyMode, UserMode.worker.name);
    await _prefs.setInt(keyWorkerPlace, headquarterId);
    await _prefs.remove(keyPlace);
  }

  static Future<void> clear() async {
    await _prefs.remove(keyMode);
    await _prefs.remove(keyPlace);
    await _prefs.remove(keyWorkerPlace);
    await _prefs.remove(keyUserRoles);
  }
}
