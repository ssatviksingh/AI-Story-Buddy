import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/ui_state.dart';

/// Service to handle looping background music using audioplayers.
class MusicService {
  final AudioPlayer _player = AudioPlayer();
  bool _isInitialized = false;
  int _retryCount = 0;
  static const int _maxRetries = 4;

  /// Initializes the audio player with a soothing kid-friendly lullaby preview URL.
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      // Loop background music indefinitely
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.12); // low volume by default so it's a soft background
      
      // Direct stream URL for a soothing, gentle lullaby preview
      await _player.play(UrlSource('https://assets.mixkit.co/music/preview/mixkit-lullaby-by-the-sea-155.mp3'));
      _isInitialized = true;
      _retryCount = 0; // reset retry counter on successful playback
      debugPrint("Background soothing music playing successfully via audioplayers.");
    } catch (e) {
      debugPrint("Error initializing background music (attempt ${_retryCount + 1}): $e");
      if (_retryCount < _maxRetries) {
        _retryCount++;
        final retryDelay = Duration(seconds: 3 * _retryCount);
        debugPrint("Retrying background music initialization in ${retryDelay.inSeconds} seconds...");
        Future.delayed(retryDelay, () => init());
      } else {
        debugPrint("Max retries reached. Background music will not be played.");
      }
    }
  }

  /// Sets volume based on mute state.
  void setMuted(bool isMuted) {
    _player.setVolume(isMuted ? 0.0 : 0.12);
  }

  /// Disposes the audio player resources.
  void dispose() {
    _player.stop();
    _player.dispose();
  }
}

/// Provider exposing the [MusicService] instance.
/// Listens to [musicMutedProvider] to update volume in real-time.
final musicServiceProvider = Provider<MusicService>((ref) {
  final service = MusicService();
  service.init();

  // Listen to mute toggle state changes
  ref.listen<bool>(musicMutedProvider, (previous, next) {
    service.setMuted(next);
  });

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});
