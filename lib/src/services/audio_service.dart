
import '../di/fx_service_locator.dart';

class AudioAsset {
  AudioAsset({
    required this.name,
    required this.path,
    required this.duration,
  });

  factory AudioAsset.fromJson(Map<String, dynamic> json) {
    return AudioAsset(
      name: json['name'] as String,
      path: json['path'] as String,
      duration: json['duration'] != null
          ? Duration(milliseconds: json['duration'] as int)
          : Duration.zero,
    );
  }

  final String name;
  final String path;
  final Duration duration;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'duration': duration.inMilliseconds,
    };
  }
}

/// Placeholder audio service.
///
/// Override by registering a concrete implementation with [FxServiceLocator]
/// before calling [instance]. Apps that need real audio playback should
/// subclass and register their own implementation via GetX DI:
///
/// ```dart
/// Get.put<AudioService>(MyAudioServiceImpl());
/// ```
class AudioService {
  // ignore: prefer_constructors_over_static_methods
  static final AudioService _default = AudioService._internal();
  AudioService._internal();

  static AudioService get instance =>
      FxServiceLocator.instance.find<AudioService>() ?? _default;

  /// Plays the audio file at [path].
  ///
  /// The default implementation does nothing.
  /// Register a concrete subclass via [FxServiceLocator] to provide real playback.
  Future<void> play(String path) async {}

  /// Stops the currently playing audio.
  Future<void> stop() async {}

  /// Pauses the currently playing audio.
  Future<void> pause() async {}

  /// Resumes paused audio.
  Future<void> resume() async {}
}
