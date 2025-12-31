import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  Future<void> playNotificationSound() async {
    // On web, we must play the sound manually. On mobile, the notification
    // itself will play the default sound, so we do nothing here.
    if (kIsWeb) {
      final player = AudioPlayer();
      try {
        await player.setReleaseMode(ReleaseMode.release);
        await player.play(AssetSource('sounds/notification.mp3'));
      } catch (e) {
        if (kDebugMode) {
          print("Error playing sound on web: $e");
        }
        await player.dispose();
      }
    }
  }
}
