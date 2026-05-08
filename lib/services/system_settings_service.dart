import 'package:real_volume/real_volume.dart';
import '../models/profile.dart';

class SystemSettingsService {
  static final SystemSettingsService _instance = SystemSettingsService._internal();
  factory SystemSettingsService() => _instance;
  SystemSettingsService._internal();

  Future<bool> checkPermissions() async {
    // WRITE_SETTINGS is a special permission
    // real_volume handles some ringer mode permissions via ACCESS_NOTIFICATION_POLICY
    bool hasNotificationPolicyAccess = await RealVolume.isPermissionGranted() ?? false;
    return hasNotificationPolicyAccess;
  }

  Future<void> requestPermissions() async {
    await RealVolume.openDoNotDisturbSettings();
  }

  Future<void> applyProfile(Profile profile) async {
    try {
      // 1. Set Ringer Mode
      switch (profile.ringerMode) {
        case AudioProfileMode.normal:
          await RealVolume.setRingerMode(RingerMode.NORMAL);
          break;
        case AudioProfileMode.vibrate:
          await RealVolume.setRingerMode(RingerMode.VIBRATE);
          break;
        case AudioProfileMode.silent:
          await RealVolume.setRingerMode(RingerMode.SILENT);
          break;
      }

      // 2. Set Volumes
      // Stream types: ring, notification, music, alarm
      await RealVolume.setVolume(profile.ringtoneVolume, streamType: StreamType.RING);
      await RealVolume.setVolume(profile.notificationVolume, streamType: StreamType.NOTIFICATION);
      await RealVolume.setVolume(profile.mediaVolume, streamType: StreamType.MUSIC);
      await RealVolume.setVolume(profile.alarmVolume, streamType: StreamType.ALARM);

      // 3. DND (if granted)
      if (profile.dndEnabled) {
        // This usually requires permission
        // RealVolume might not have a direct "toggle DND" other than setting silent mode
      }
    } catch (e) {
      print('Error applying profile: $e');
    }
  }

  Future<double> getCurrentVol(StreamType type) async {
    return await RealVolume.getCurrentVol(type) ?? 0.0;
  }

  Future<AudioProfileMode> getCurrentRingerMode() async {
    final mode = await RealVolume.getRingerMode();
    switch (mode) {
      case RingerMode.NORMAL:
        return AudioProfileMode.normal;
      case RingerMode.VIBRATE:
        return AudioProfileMode.vibrate;
      case RingerMode.SILENT:
        return AudioProfileMode.silent;
      default:
        return AudioProfileMode.normal;
    }
  }
}
