import 'dart:ffi' as ffi;
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';

typedef _GstInitNative = ffi.Void Function(
  ffi.Pointer<ffi.Int>,
  ffi.Pointer<ffi.Pointer<ffi.Pointer<Utf8>>>,
);
typedef _GstInitDart = void Function(
  ffi.Pointer<ffi.Int>,
  ffi.Pointer<ffi.Pointer<ffi.Pointer<Utf8>>>,
);

typedef _GstParseLaunchNative = ffi.Pointer<ffi.Void> Function(
  ffi.Pointer<Utf8>,
  ffi.Pointer<ffi.Pointer<ffi.Void>>,
);
typedef _GstParseLaunchDart = ffi.Pointer<ffi.Void> Function(
  ffi.Pointer<Utf8>,
  ffi.Pointer<ffi.Pointer<ffi.Void>>,
);

typedef _GstSetStateNative = ffi.Int32 Function(
  ffi.Pointer<ffi.Void>,
  ffi.Int32,
);
typedef _GstSetStateDart = int Function(ffi.Pointer<ffi.Void>, int);

typedef _GstQueryPosDurNative = ffi.Int32 Function(
  ffi.Pointer<ffi.Void>,
  ffi.Int32,
  ffi.Pointer<ffi.Int64>,
);
typedef _GstQueryPosDurDart = int Function(
  ffi.Pointer<ffi.Void>,
  int,
  ffi.Pointer<ffi.Int64>,
);

typedef _GstSeekSimpleNative = ffi.Int32 Function(
  ffi.Pointer<ffi.Void>,
  ffi.Int32,
  ffi.Int32,
  ffi.Int64,
);
typedef _GstSeekSimpleDart = int Function(
  ffi.Pointer<ffi.Void>,
  int,
  int,
  int,
);

typedef _GObjectSetDoubleNative = ffi.Void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<Utf8>,
  ffi.Double,
  ffi.Pointer<ffi.Void>,
);
typedef _GObjectSetDoubleDart = void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<Utf8>,
  double,
  ffi.Pointer<ffi.Void>,
);

typedef _GstObjectUnrefNative = ffi.Void Function(ffi.Pointer<ffi.Void>);
typedef _GstObjectUnrefDart = void Function(ffi.Pointer<ffi.Void>);

/// Zero-header Linux GStreamer FFI audio engine.
/// Dynamically binds `libgstreamer-1.0.so.0` at runtime so Linux Desktop
/// streams real FLAC/WAV/MP3 audio even when `-dev` C headers are absent.
class NativeDesktopAudioDriver {
  static const int _gstStateNull = 1;
  static const int _gstStatePaused = 3;
  static const int _gstStatePlaying = 4;
  static const int _gstFormatTime = 3;
  static const int _gstSeekFlagFlushAndKeyUnit = 1 | 4;

  bool _initialized = false;
  bool _available = false;

  _GstParseLaunchDart? _gstParseLaunch;
  _GstSetStateDart? _gstElementSetState;
  _GstQueryPosDurDart? _gstElementQueryPosition;
  _GstQueryPosDurDart? _gstElementQueryDuration;
  _GstSeekSimpleDart? _gstElementSeekSimple;
  _GObjectSetDoubleDart? _gObjectSetDouble;
  _GstObjectUnrefDart? _gstObjectUnref;

  ffi.Pointer<ffi.Void> _pipeline = ffi.nullptr;
  final Map<String, String> _extractedAssetCache = {};

  bool get isSupported {
    _ensureInit();
    return _available;
  }

  void _ensureInit() {
    if (_initialized) return;
    _initialized = true;
    if (!Platform.isLinux) return;

    try {
      final gstLib = ffi.DynamicLibrary.open('libgstreamer-1.0.so.0');
      final gobjLib = ffi.DynamicLibrary.open('libgobject-2.0.so.0');

      final gstInit =
          gstLib.lookupFunction<_GstInitNative, _GstInitDart>('gst_init');
      _gstParseLaunch = gstLib
          .lookupFunction<_GstParseLaunchNative, _GstParseLaunchDart>(
            'gst_parse_launch',
          );
      _gstElementSetState = gstLib
          .lookupFunction<_GstSetStateNative, _GstSetStateDart>(
            'gst_element_set_state',
          );
      _gstElementQueryPosition = gstLib
          .lookupFunction<_GstQueryPosDurNative, _GstQueryPosDurDart>(
            'gst_element_query_position',
          );
      _gstElementQueryDuration = gstLib
          .lookupFunction<_GstQueryPosDurNative, _GstQueryPosDurDart>(
            'gst_element_query_duration',
          );
      _gstElementSeekSimple = gstLib
          .lookupFunction<_GstSeekSimpleNative, _GstSeekSimpleDart>(
            'gst_element_seek_simple',
          );
      _gstObjectUnref = gstLib
          .lookupFunction<_GstObjectUnrefNative, _GstObjectUnrefDart>(
            'gst_object_unref',
          );
      _gObjectSetDouble = gobjLib
          .lookupFunction<_GObjectSetDoubleNative, _GObjectSetDoubleDart>(
            'g_object_set',
          );

      gstInit(ffi.nullptr, ffi.nullptr);
      _available = true;
    } catch (_) {
      _available = false;
    }
  }

  Future<String> _resolvePlayableUri(String assetOrUrl) async {
    if (assetOrUrl.startsWith('http://') ||
        assetOrUrl.startsWith('https://') ||
        assetOrUrl.startsWith('file://')) {
      return assetOrUrl;
    }
    final cached = _extractedAssetCache[assetOrUrl];
    if (cached != null && File(cached).existsSync()) {
      return Uri.file(cached).toString();
    }
    final data = await rootBundle.load(assetOrUrl);
    final safeName = assetOrUrl.replaceAll('/', '_');
    final file = File('${Directory.systemTemp.path}/zaynify_$safeName');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    _extractedAssetCache[assetOrUrl] = file.path;
    return Uri.file(file.path).toString();
  }

  Future<bool> playFileOrUri(String assetOrUrl, {double volume = 0.85}) async {
    _ensureInit();
    if (!_available) return false;
    try {
      stop();
      final uri = await _resolvePlayableUri(assetOrUrl);
      final desc = 'playbin uri="$uri"';
      final descPtr = desc.toNativeUtf8();
      try {
        _pipeline = _gstParseLaunch!(descPtr, ffi.nullptr);
      } finally {
        calloc.free(descPtr);
      }
      if (_pipeline == ffi.nullptr) return false;
      setVolume(volume);
      _gstElementSetState!(_pipeline, _gstStatePlaying);
      return true;
    } catch (_) {
      return false;
    }
  }

  void pause() {
    if (_available && _pipeline != ffi.nullptr) {
      _gstElementSetState!(_pipeline, _gstStatePaused);
    }
  }

  void resume() {
    if (_available && _pipeline != ffi.nullptr) {
      _gstElementSetState!(_pipeline, _gstStatePlaying);
    }
  }

  void stop() {
    if (_available && _pipeline != ffi.nullptr) {
      _gstElementSetState!(_pipeline, _gstStateNull);
      _gstObjectUnref!(_pipeline);
      _pipeline = ffi.nullptr;
    }
  }

  void setVolume(double volume) {
    if (!_available || _pipeline == ffi.nullptr || _gObjectSetDouble == null) {
      return;
    }
    final prop = 'volume'.toNativeUtf8();
    try {
      _gObjectSetDouble!(
        _pipeline,
        prop,
        volume.clamp(0.0, 1.0),
        ffi.nullptr,
      );
    } catch (_) {
    } finally {
      calloc.free(prop);
    }
  }

  void seek(Duration position) {
    if (!_available || _pipeline == ffi.nullptr) return;
    final ns = position.inMicroseconds * 1000;
    _gstElementSeekSimple!(
      _pipeline,
      _gstFormatTime,
      _gstSeekFlagFlushAndKeyUnit,
      ns < 0 ? 0 : ns,
    );
  }

  Duration? queryPosition() {
    if (!_available || _pipeline == ffi.nullptr) return null;
    final ptr = calloc<ffi.Int64>();
    try {
      final ok = _gstElementQueryPosition!(_pipeline, _gstFormatTime, ptr);
      if (ok != 0 && ptr.value >= 0) {
        return Duration(microseconds: ptr.value ~/ 1000);
      }
      return null;
    } finally {
      calloc.free(ptr);
    }
  }

  Duration? queryDuration() {
    if (!_available || _pipeline == ffi.nullptr) return null;
    final ptr = calloc<ffi.Int64>();
    try {
      final ok = _gstElementQueryDuration!(_pipeline, _gstFormatTime, ptr);
      if (ok != 0 && ptr.value > 0) {
        return Duration(microseconds: ptr.value ~/ 1000);
      }
      return null;
    } finally {
      calloc.free(ptr);
    }
  }

  void dispose() {
    stop();
  }
}
