import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/zaynify_models.dart';

/// Optional Firebase configuration holder.
/// Replace placeholder values or pass `--dart-define=FIREBASE_API_KEY=...`
/// to connect live Firebase Auth & Cloud Firestore without code edits.
class ZaynifyFirebaseConfig {
  static const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String messagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String authDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  static bool get hasCompileTimeOptions =>
      apiKey.isNotEmpty && appId.isNotEmpty && projectId.isNotEmpty;

  static FirebaseOptions get options => FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId:
            messagingSenderId.isEmpty ? '000000000000' : messagingSenderId,
        projectId: projectId,
        authDomain: authDomain.isEmpty ? '$projectId.firebaseapp.com' : authDomain,
        storageBucket:
            storageBucket.isEmpty ? '$projectId.appspot.com' : storageBucket,
      );
}

/// Safe bridge to Firebase Auth & Cloud Firestore across Android, iOS, macOS,
/// Windows, Linux, and Web. Automatically falls back to local storage whenever
/// Firebase credentials are not yet configured.
class ZaynifyFirebaseBridge {
  bool _initialized = false;
  String? _lastError;

  bool get isConnected => _initialized;
  String? get lastError => _lastError;

  Future<bool> initialize({FirebaseOptions? runtimeOptions}) async {
    if (_initialized) return true;
    try {
      if (Firebase.apps.isNotEmpty) {
        _initialized = true;
        return true;
      }
      if (runtimeOptions != null) {
        await Firebase.initializeApp(options: runtimeOptions);
        _initialized = true;
        return true;
      }
      if (ZaynifyFirebaseConfig.hasCompileTimeOptions) {
        await Firebase.initializeApp(options: ZaynifyFirebaseConfig.options);
        _initialized = true;
        return true;
      }
      // On Android/iOS/macOS with native google-services.json / plist present:
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS)) {
        await Firebase.initializeApp();
        _initialized = true;
        return true;
      }
    } catch (e) {
      _lastError = e.toString();
      _initialized = false;
    }
    return false;
  }

  User? get currentUser {
    if (!_initialized) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    if (!_initialized) return null;
    return FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential?> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    if (!_initialized) return null;
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(displayName);
    return cred;
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }

  Future<void> syncUserProfile(ZaynifyUserProfile profile) async {
    if (!_initialized || profile.isGuest) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(profile.uid)
          .set({
        'displayName': profile.displayName,
        'email': profile.email,
        'streamingQuality': profile.cellularQuality.name,
        'wifiQuality': profile.wifiQuality.name,
        'normalizeVolume': profile.normalizeVolume,
        'autoplay': profile.autoplay,
        'likedArtistIds': profile.likedArtistIds,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> syncPlaylist(ZaynifyPlaylist playlist) async {
    if (!_initialized) return;
    try {
      await FirebaseFirestore.instance
          .collection('playlists')
          .doc(playlist.id)
          .set({
        'title': playlist.title,
        'description': playlist.description,
        'ownerId': playlist.ownerId,
        'creatorName': playlist.creatorName,
        'coverUrl': playlist.coverUrl,
        'trackIds': playlist.trackIds,
        'isPublic': playlist.isPublic,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> deletePlaylist(String playlistId) async {
    if (!_initialized) return;
    try {
      await FirebaseFirestore.instance
          .collection('playlists')
          .doc(playlistId)
          .delete();
    } catch (_) {}
  }

  Future<void> syncFavorite({
    required String uid,
    required String itemId,
    required String itemType,
    required bool isFavorite,
  }) async {
    if (!_initialized) return;
    try {
      final ref = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .doc('${itemType}_$itemId');
      if (isFavorite) {
        await ref.set({
          'itemId': itemId,
          'itemType': itemType,
          'addedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.delete();
      }
    } catch (_) {}
  }
}
