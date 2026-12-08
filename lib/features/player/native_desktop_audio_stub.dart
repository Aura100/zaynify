/// Web-safe stub for desktop FFI audio playback (Web uses `just_audio_web`).
class NativeDesktopAudioDriver {
  bool get isSupported => false;

  Future<bool> playFileOrUri(String uri, {double volume = 1.0}) async => false;
  void pause() {}
  void resume() {}
  void stop() {}
  void setVolume(double volume) {}
  void seek(Duration position) {}
  Duration? queryPosition() => null;
  Duration? queryDuration() => null;
  void dispose() {}
}
