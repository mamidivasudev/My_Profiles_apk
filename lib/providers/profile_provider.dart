import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile.dart';
import '../services/database_service.dart';
import '../services/system_settings_service.dart';

class ProfilesNotifier extends Notifier<List<Profile>> {
  final _db = DatabaseService();
  final _system = SystemSettingsService();

  @override
  List<Profile> build() {
    loadProfiles();
    return [];
  }

  Future<void> loadProfiles() async {
    state = await _db.getProfiles();
  }

  Future<void> addProfile(Profile profile) async {
    await _db.insertProfile(profile);
    await loadProfiles();
  }

  Future<void> updateProfile(Profile profile) async {
    await _db.updateProfile(profile);
    await loadProfiles();
  }

  Future<void> deleteProfile(String id) async {
    await _db.deleteProfile(id);
    await loadProfiles();
  }

  Future<void> applyProfile(Profile profile) async {
    await _system.applyProfile(profile);
  }
}

final profilesProvider = NotifierProvider<ProfilesNotifier, List<Profile>>(() {
  return ProfilesNotifier();
});

class ActiveProfileNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  set state(String? value) => super.state = value;
}

final activeProfileProvider = NotifierProvider<ActiveProfileNotifier, String?>(() {
  return ActiveProfileNotifier();
});

class PermissionsNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  set state(bool value) => super.state = value;
}

final permissionsGrantedProvider = NotifierProvider<PermissionsNotifier, bool>(() {
  return PermissionsNotifier();
});
