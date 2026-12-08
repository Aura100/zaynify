import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/zaynify_models.dart';
import '../seed/zaynify_seed_catalog.dart';
import '../services/firebase_bridge.dart';

enum ZaynifySection {
  home,
  explore,
  videos,
  collection,
  artistDetail,
  albumDetail,
  playlistDetail,
  genreDetail,
  settings,
}

enum ZaynifySidePanelTab { queue, lyrics, credits }

class ZaynifyRoute {
  final ZaynifySection section;
  final String? entityId;
  final String? title;
  final int collectionTabIndex;

  const ZaynifyRoute({
    required this.section,
    this.entityId,
    this.title,
    this.collectionTabIndex = 0,
  });

  @override
  bool operator ==(Object other) =>
      other is ZaynifyRoute &&
      other.section == section &&
      other.entityId == entityId &&
      other.collectionTabIndex == collectionTabIndex;

  @override
  int get hashCode => Object.hash(section, entityId, collectionTabIndex);
}

/// Central reactive application state for Zaynify across all 6 platforms.
/// Coordinates catalog lookups, navigation history (`<` `>`), search,
/// favorites, custom playlist CRUD, user auth/onboarding, and Firebase sync.
class ZaynifyAppState extends ChangeNotifier {
  final ZaynifyFirebaseBridge firebase = ZaynifyFirebaseBridge();
  SharedPreferences? _prefs;

  // Auth & Profile
  bool _showAuthScreen = false;
  bool _showArtistOnboarding = false;
  ZaynifyUserProfile _profile = const ZaynifyUserProfile(
    uid: 'zaynify_listener_local',
    displayName: 'Zaynify HiRes Listener',
    email: 'listener@zaynify.app',
    isGuest: true,
    onboarded: true,
    likedArtistIds: ['artist_kael', 'artist_aria', 'artist_cipher'],
  );

  // Navigation Stack (`<` and `>` like Zaynify Desktop/Web)
  final List<ZaynifyRoute> _history = [
    const ZaynifyRoute(section: ZaynifySection.home),
  ];
  int _historyIndex = 0;

  // Desktop/Tablet Docked Right Side Panel
  bool _isSidePanelOpen = false;
  ZaynifySidePanelTab _sidePanelTab = ZaynifySidePanelTab.queue;

  // Global Search
  String _searchQuery = '';
  String _searchFilter = 'All'; // All, Tracks, Albums, Artists, Videos, Playlists

  // Favorites & User Library
  final Set<String> _favoriteTrackIds = {'trk_1', 'trk_4', 'trk_10', 'trk_17'};
  final Set<String> _favoriteAlbumIds = {'album_obsidian', 'album_velvet'};
  final Set<String> _favoriteArtistIds = {
    'artist_kael',
    'artist_aria',
    'artist_nordic',
  };
  final Set<String> _favoriteVideoIds = {'vid_1', 'vid_2'};
  final Set<String> _favoritePlaylistIds = {
    'pl_daily_discovery',
    'pl_hires_masters',
  };
  final Set<String> _downloadedIds = {'album_obsidian', 'pl_hires_masters'};

  final List<ZaynifyPlaylist> _userPlaylists = [];
  final List<String> _recentTrackIds = ['trk_1', 'trk_4', 'trk_10', 'trk_7'];

  // Getters
  ZaynifyUserProfile get profile => _profile;
  bool get showAuthScreen => _showAuthScreen;
  bool get showArtistOnboarding => _showArtistOnboarding;
  bool get isFirebaseConnected => firebase.isConnected;

  ZaynifyRoute get currentRoute => _history[_historyIndex];
  bool get canGoBack => _historyIndex > 0;
  bool get canGoForward => _historyIndex < _history.length - 1;

  int get primaryTabIndex => switch (currentRoute.section) {
        ZaynifySection.home => 0,
        ZaynifySection.explore || ZaynifySection.genreDetail => 1,
        ZaynifySection.videos => 2,
        ZaynifySection.collection => 3,
        _ => _lastPrimaryTabIndex,
      };
  int _lastPrimaryTabIndex = 0;

  bool get isSidePanelOpen => _isSidePanelOpen;
  ZaynifySidePanelTab get sidePanelTab => _sidePanelTab;

  String get searchQuery => _searchQuery;
  String get searchFilter => _searchFilter;

  List<ZaynifyArtist> get artists => ZaynifySeedCatalog.artists;
  List<ZaynifyAlbum> get albums => ZaynifySeedCatalog.albums;
  List<ZaynifyTrack> get tracks => ZaynifySeedCatalog.tracks;
  List<ZaynifyVideo> get videos => ZaynifySeedCatalog.videos;
  List<ZaynifyGenreCategory> get genres => ZaynifySeedCatalog.genres;

  List<ZaynifyPlaylist> get editorialPlaylists => ZaynifySeedCatalog.playlists;
  List<ZaynifyPlaylist> get userPlaylists => List.unmodifiable(_userPlaylists);
  List<ZaynifyPlaylist> get allPlaylists => [
        ..._userPlaylists,
        ...ZaynifySeedCatalog.playlists,
      ];

  Set<String> get favoriteTrackIds => Set.unmodifiable(_favoriteTrackIds);
  Set<String> get favoriteAlbumIds => Set.unmodifiable(_favoriteAlbumIds);
  Set<String> get favoriteArtistIds => Set.unmodifiable(_favoriteArtistIds);
  Set<String> get favoriteVideoIds => Set.unmodifiable(_favoriteVideoIds);
  Set<String> get favoritePlaylistIds => Set.unmodifiable(_favoritePlaylistIds);
  Set<String> get downloadedIds => Set.unmodifiable(_downloadedIds);

  List<ZaynifyTrack> get favoriteTracks =>
      tracks.where((t) => _favoriteTrackIds.contains(t.id)).toList();
  List<ZaynifyAlbum> get favoriteAlbums =>
      albums.where((a) => _favoriteAlbumIds.contains(a.id)).toList();
  List<ZaynifyArtist> get favoriteArtists =>
      artists.where((a) => _favoriteArtistIds.contains(a.id)).toList();
  List<ZaynifyVideo> get favoriteVideos =>
      videos.where((v) => _favoriteVideoIds.contains(v.id)).toList();
  List<ZaynifyPlaylist> get savedPlaylists => [
        ..._userPlaylists,
        ...editorialPlaylists
            .where((p) => _favoritePlaylistIds.contains(p.id)),
      ];
  List<ZaynifyTrack> get recentTracks => _recentTrackIds
      .map(getTrackById)
      .whereType<ZaynifyTrack>()
      .toList();

  Future<void> initialize() async {
    final fbReady = await firebase.initialize();
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadFromPrefs();
    } catch (_) {
      // Safe fallback in test environments without mocked plugins.
    }
    if (_userPlaylists.isEmpty) {
      _userPlaylists.add(
        ZaynifyPlaylist(
          id: 'pl_user_late_night',
          title: 'Late Night HiRes Reference',
          subtitle: 'Created by you',
          description: 'Personal reference tracks for headphones & studio speakers.',
          creatorName: _profile.displayName,
          ownerId: _profile.uid,
          coverUrl: 'assets/images/albums/midnight_flac.png',
          trackIds: const ['trk_1', 'trk_4', 'trk_17', 'trk_10'],
          isEditorial: false,
          accentColorValue: 0xFF00FFFF,
          updatedAt: DateTime(2026, 12, 7),
        ),
      );
    }
    final fbUser = firebase.currentUser;
    if (fbReady && fbUser != null) {
      _profile = _profile.copyWith(
        uid: fbUser.uid,
        displayName: (fbUser.displayName?.isNotEmpty ?? false)
            ? fbUser.displayName
            : (fbUser.email?.split('@').first ?? 'Zaynify Member'),
        email: fbUser.email ?? _profile.email,
        isGuest: false,
        isFirebaseConnected: true,
      );
    } else {
      _profile = _profile.copyWith(isFirebaseConnected: fbReady);
    }
    notifyListeners();
  }

  void _loadFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;
    final favTracks = prefs.getStringList('fav_tracks');
    if (favTracks != null) {
      _favoriteTrackIds
        ..clear()
        ..addAll(favTracks);
    }
    final favAlbums = prefs.getStringList('fav_albums');
    if (favAlbums != null) {
      _favoriteAlbumIds
        ..clear()
        ..addAll(favAlbums);
    }
    final favArtists = prefs.getStringList('fav_artists');
    if (favArtists != null) {
      _favoriteArtistIds
        ..clear()
        ..addAll(favArtists);
    }
    final favVideos = prefs.getStringList('fav_videos');
    if (favVideos != null) {
      _favoriteVideoIds
        ..clear()
        ..addAll(favVideos);
    }
    final favPlaylists = prefs.getStringList('fav_playlists');
    if (favPlaylists != null) {
      _favoritePlaylistIds
        ..clear()
        ..addAll(favPlaylists);
    }
    final rawUserPlaylists = prefs.getStringList('user_playlists_json');
    if (rawUserPlaylists != null) {
      _userPlaylists.clear();
      for (final item in rawUserPlaylists) {
        try {
          _userPlaylists.add(
            ZaynifyPlaylist.fromJson(jsonDecode(item) as Map<String, dynamic>),
          );
        } catch (_) {}
      }
    }
    final savedName = prefs.getString('profile_name');
    final savedEmail = prefs.getString('profile_email');
    final savedGuest = prefs.getBool('profile_is_guest');
    if (savedName != null || savedEmail != null) {
      _profile = _profile.copyWith(
        displayName: savedName ?? _profile.displayName,
        email: savedEmail ?? _profile.email,
        isGuest: savedGuest ?? _profile.isGuest,
      );
    }
  }

  Future<void> _persistPrefs() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setStringList('fav_tracks', _favoriteTrackIds.toList());
    await prefs.setStringList('fav_albums', _favoriteAlbumIds.toList());
    await prefs.setStringList('fav_artists', _favoriteArtistIds.toList());
    await prefs.setStringList('fav_videos', _favoriteVideoIds.toList());
    await prefs.setStringList('fav_playlists', _favoritePlaylistIds.toList());
    await prefs.setStringList(
      'user_playlists_json',
      _userPlaylists.map((p) => jsonEncode(p.toJson())).toList(),
    );
    await prefs.setString('profile_name', _profile.displayName);
    await prefs.setString('profile_email', _profile.email);
    await prefs.setBool('profile_is_guest', _profile.isGuest);
  }

  // Entity Lookups
  ZaynifyArtist? getArtistById(String id) {
    for (final a in artists) {
      if (a.id == id) return a;
    }
    return null;
  }

  ZaynifyAlbum? getAlbumById(String id) {
    for (final a in albums) {
      if (a.id == id) return a;
    }
    return null;
  }

  ZaynifyTrack? getTrackById(String id) {
    for (final t in tracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  ZaynifyVideo? getVideoById(String id) {
    for (final v in videos) {
      if (v.id == id) return v;
    }
    return null;
  }

  ZaynifyPlaylist? getPlaylistById(String id) {
    for (final p in allPlaylists) {
      if (p.id == id) return p;
    }
    return null;
  }

  ZaynifyGenreCategory? getGenreById(String id) {
    for (final g in genres) {
      if (g.id == id) return g;
    }
    return null;
  }

  List<ZaynifyTrack> tracksForAlbum(String albumId) {
    final album = getAlbumById(albumId);
    if (album == null) return const [];
    return album.trackIds.map(getTrackById).whereType<ZaynifyTrack>().toList();
  }

  List<ZaynifyTrack> tracksForPlaylist(String playlistId) {
    final pl = getPlaylistById(playlistId);
    if (pl == null) return const [];
    return pl.trackIds.map(getTrackById).whereType<ZaynifyTrack>().toList();
  }

  List<ZaynifyTrack> tracksForArtist(String artistId) =>
      tracks.where((t) => t.artistId == artistId).toList();

  List<ZaynifyAlbum> albumsForArtist(String artistId) =>
      albums.where((a) => a.artistId == artistId).toList();

  List<ZaynifyVideo> videosForArtist(String artistId) =>
      videos.where((v) => v.artistId == artistId).toList();

  List<ZaynifyTrack> tracksForGenre(String genreId) {
    return switch (genreId) {
      'cat_hires' =>
        tracks.where((t) => t.quality == AudioQualityTier.max).toList(),
      'cat_atmos' =>
        tracks.where((t) => t.quality == AudioQualityTier.dolbyAtmos).toList(),
      'cat_electronic' =>
        tracks.where((t) => t.artistId == 'artist_kael' || t.artistId == 'artist_mira').toList(),
      'cat_rnb' =>
        tracks.where((t) => t.artistId == 'artist_aria').toList(),
      'cat_hiphop' =>
        tracks.where((t) => t.artistId == 'artist_cipher').toList(),
      'cat_classical' =>
        tracks.where((t) => t.artistId == 'artist_nordic').toList(),
      'cat_pop' =>
        tracks.where((t) => t.artistId == 'artist_mira').toList(),
      'cat_indie' =>
        tracks.where((t) => t.artistId == 'artist_helios').toList(),
      _ => tracks,
    };
  }

  // Navigation
  void navigateTo(ZaynifyRoute route) {
    if (route == currentRoute) return;
    if (route.section == ZaynifySection.home) _lastPrimaryTabIndex = 0;
    if (route.section == ZaynifySection.explore) _lastPrimaryTabIndex = 1;
    if (route.section == ZaynifySection.videos) _lastPrimaryTabIndex = 2;
    if (route.section == ZaynifySection.collection) _lastPrimaryTabIndex = 3;

    if (_historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
    }
    _history.add(route);
    _historyIndex = _history.length - 1;
    notifyListeners();
  }

  void openHome() => navigateTo(const ZaynifyRoute(section: ZaynifySection.home));
  void openExplore() =>
      navigateTo(const ZaynifyRoute(section: ZaynifySection.explore));
  void openVideos() =>
      navigateTo(const ZaynifyRoute(section: ZaynifySection.videos));
  void openCollection({int tabIndex = 0}) => navigateTo(
        ZaynifyRoute(
          section: ZaynifySection.collection,
          collectionTabIndex: tabIndex,
        ),
      );
  void openSettings() =>
      navigateTo(const ZaynifyRoute(section: ZaynifySection.settings));

  void openArtist(String artistId) => navigateTo(
        ZaynifyRoute(section: ZaynifySection.artistDetail, entityId: artistId),
      );
  void openAlbum(String albumId) => navigateTo(
        ZaynifyRoute(section: ZaynifySection.albumDetail, entityId: albumId),
      );
  void openPlaylist(String playlistId) => navigateTo(
        ZaynifyRoute(section: ZaynifySection.playlistDetail, entityId: playlistId),
      );
  void openGenre(String genreId) => navigateTo(
        ZaynifyRoute(section: ZaynifySection.genreDetail, entityId: genreId),
      );

  void goBack() {
    if (!canGoBack) return;
    _historyIndex--;
    notifyListeners();
  }

  void goForward() {
    if (!canGoForward) return;
    _historyIndex++;
    notifyListeners();
  }

  // Side Panel
  void toggleSidePanel([ZaynifySidePanelTab? tab]) {
    if (tab != null) {
      if (_isSidePanelOpen && _sidePanelTab == tab) {
        _isSidePanelOpen = false;
      } else {
        _sidePanelTab = tab;
        _isSidePanelOpen = true;
      }
    } else {
      _isSidePanelOpen = !_isSidePanelOpen;
    }
    notifyListeners();
  }

  void closeSidePanel() {
    if (!_isSidePanelOpen) return;
    _isSidePanelOpen = false;
    notifyListeners();
  }

  // Search
  void setSearchQuery(String query) {
    _searchQuery = query;
    if (query.trim().isNotEmpty &&
        currentRoute.section != ZaynifySection.explore) {
      openExplore();
    } else {
      notifyListeners();
    }
  }

  void setSearchFilter(String filter) {
    _searchFilter = filter;
    notifyListeners();
  }

  // Favorites & Downloads
  bool isTrackFavorite(String id) => _favoriteTrackIds.contains(id);
  bool isAlbumFavorite(String id) => _favoriteAlbumIds.contains(id);
  bool isArtistFavorite(String id) => _favoriteArtistIds.contains(id);
  bool isVideoFavorite(String id) => _favoriteVideoIds.contains(id);
  bool isPlaylistFavorite(String id) => _favoritePlaylistIds.contains(id);
  bool isDownloaded(String id) => _downloadedIds.contains(id);

  void toggleTrackFavorite(String id) {
    final added = !_favoriteTrackIds.remove(id);
    if (added) _favoriteTrackIds.add(id);
    notifyListeners();
    _persistPrefs();
    firebase.syncFavorite(
      uid: _profile.uid,
      itemId: id,
      itemType: 'track',
      isFavorite: added,
    );
  }

  void toggleAlbumFavorite(String id) {
    final added = !_favoriteAlbumIds.remove(id);
    if (added) _favoriteAlbumIds.add(id);
    notifyListeners();
    _persistPrefs();
    firebase.syncFavorite(
      uid: _profile.uid,
      itemId: id,
      itemType: 'album',
      isFavorite: added,
    );
  }

  void toggleArtistFavorite(String id) {
    final added = !_favoriteArtistIds.remove(id);
    if (added) _favoriteArtistIds.add(id);
    notifyListeners();
    _persistPrefs();
    firebase.syncFavorite(
      uid: _profile.uid,
      itemId: id,
      itemType: 'artist',
      isFavorite: added,
    );
  }

  void toggleVideoFavorite(String id) {
    final added = !_favoriteVideoIds.remove(id);
    if (added) _favoriteVideoIds.add(id);
    notifyListeners();
    _persistPrefs();
    firebase.syncFavorite(
      uid: _profile.uid,
      itemId: id,
      itemType: 'video',
      isFavorite: added,
    );
  }

  void togglePlaylistFavorite(String id) {
    final added = !_favoritePlaylistIds.remove(id);
    if (added) _favoritePlaylistIds.add(id);
    notifyListeners();
    _persistPrefs();
    firebase.syncFavorite(
      uid: _profile.uid,
      itemId: id,
      itemType: 'playlist',
      isFavorite: added,
    );
  }

  void toggleDownloaded(String id) {
    if (!_downloadedIds.remove(id)) {
      _downloadedIds.add(id);
    }
    notifyListeners();
  }

  void recordRecentTrack(String trackId) {
    _recentTrackIds.remove(trackId);
    _recentTrackIds.insert(0, trackId);
    if (_recentTrackIds.length > 20) {
      _recentTrackIds.removeRange(20, _recentTrackIds.length);
    }
    notifyListeners();
  }

  // Custom Playlist CRUD
  ZaynifyPlaylist createPlaylist({
    required String title,
    String description = '',
    List<String> initialTrackIds = const [],
  }) {
    final cover = initialTrackIds.isNotEmpty
        ? (getTrackById(initialTrackIds.first)?.coverUrl ??
            'assets/images/albums/midnight_flac.png')
        : 'assets/images/albums/midnight_flac.png';
    final playlist = ZaynifyPlaylist(
      id: 'pl_custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim().isEmpty ? 'My Playlist #${_userPlaylists.length + 1}' : title.trim(),
      subtitle: 'Created by ${_profile.displayName}',
      description: description.trim(),
      creatorName: _profile.displayName,
      ownerId: _profile.uid,
      coverUrl: cover,
      trackIds: List<String>.from(initialTrackIds),
      isEditorial: false,
      accentColorValue: 0xFF00FFFF,
      updatedAt: DateTime.now(),
    );
    _userPlaylists.insert(0, playlist);
    notifyListeners();
    _persistPrefs();
    firebase.syncPlaylist(playlist);
    return playlist;
  }

  void updatePlaylist(
    String playlistId, {
    String? title,
    String? description,
  }) {
    final idx = _userPlaylists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final updated = _userPlaylists[idx].copyWith(
      title: title,
      description: description,
      updatedAt: DateTime.now(),
    );
    _userPlaylists[idx] = updated;
    notifyListeners();
    _persistPrefs();
    firebase.syncPlaylist(updated);
  }

  void deletePlaylist(String playlistId) {
    _userPlaylists.removeWhere((p) => p.id == playlistId);
    if (currentRoute.section == ZaynifySection.playlistDetail &&
        currentRoute.entityId == playlistId) {
      openCollection(tabIndex: 0);
    } else {
      notifyListeners();
    }
    _persistPrefs();
    firebase.deletePlaylist(playlistId);
  }

  void addTrackToPlaylist(String playlistId, String trackId) {
    final idx = _userPlaylists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final current = _userPlaylists[idx];
    if (current.trackIds.contains(trackId)) return;
    final nextTracks = [...current.trackIds, trackId];
    final cover = getTrackById(nextTracks.first)?.coverUrl ?? current.coverUrl;
    final updated = current.copyWith(
      trackIds: nextTracks,
      coverUrl: cover,
      updatedAt: DateTime.now(),
    );
    _userPlaylists[idx] = updated;
    notifyListeners();
    _persistPrefs();
    firebase.syncPlaylist(updated);
  }

  void removeTrackFromPlaylist(String playlistId, String trackId) {
    final idx = _userPlaylists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final current = _userPlaylists[idx];
    final nextTracks = current.trackIds.where((id) => id != trackId).toList();
    final updated = current.copyWith(
      trackIds: nextTracks,
      updatedAt: DateTime.now(),
    );
    _userPlaylists[idx] = updated;
    notifyListeners();
    _persistPrefs();
    firebase.syncPlaylist(updated);
  }

  // Auth, Onboarding & Settings
  void openAuthModal({bool onboarding = false}) {
    _showAuthScreen = !onboarding;
    _showArtistOnboarding = onboarding;
    notifyListeners();
  }

  void closeAuthOverlays() {
    _showAuthScreen = false;
    _showArtistOnboarding = false;
    notifyListeners();
  }

  Future<String?> signIn({
    required String email,
    required String password,
    String? displayName,
    bool isSignUp = false,
  }) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    if (firebase.isConnected) {
      try {
        final cred = isSignUp
            ? await firebase.signUpWithEmail(
                cleanEmail,
                password,
                displayName?.trim().isNotEmpty == true
                    ? displayName!.trim()
                    : cleanEmail.split('@').first,
              )
            : await firebase.signInWithEmail(cleanEmail, password);
        final u = cred?.user;
        if (u != null) {
          _profile = _profile.copyWith(
            uid: u.uid,
            displayName: u.displayName ?? cleanEmail.split('@').first,
            email: u.email ?? cleanEmail,
            isGuest: false,
            isFirebaseConnected: true,
          );
        }
      } catch (e) {
        return e.toString();
      }
    } else {
      // Seamless local account session when Firebase keys are not yet attached.
      _profile = _profile.copyWith(
        uid: 'local_${cleanEmail.hashCode.abs()}',
        displayName: (displayName?.trim().isNotEmpty ?? false)
            ? displayName!.trim()
            : cleanEmail.split('@').first,
        email: cleanEmail,
        isGuest: false,
      );
    }

    _showAuthScreen = false;
    if (isSignUp) {
      _showArtistOnboarding = true;
    }
    notifyListeners();
    await _persistPrefs();
    await firebase.syncUserProfile(_profile);
    return null;
  }

  Future<void> signOutToGuest() async {
    await firebase.signOut();
    _profile = _profile.copyWith(
      uid: 'zaynify_listener_local',
      displayName: 'Zaynify HiRes Listener',
      email: 'listener@zaynify.app',
      isGuest: true,
    );
    notifyListeners();
    await _persistPrefs();
  }

  void completeArtistOnboarding(Set<String> pickedArtistIds) {
    for (final id in pickedArtistIds) {
      _favoriteArtistIds.add(id);
    }
    _profile = _profile.copyWith(
      likedArtistIds: pickedArtistIds.toList(),
      onboarded: true,
    );
    _showArtistOnboarding = false;
    notifyListeners();
    _persistPrefs();
    firebase.syncUserProfile(_profile);
  }

  void updateSettings({
    AudioQualityTier? wifiQuality,
    AudioQualityTier? cellularQuality,
    bool? normalizeVolume,
    bool? autoplay,
    bool? explicitContentAllowed,
  }) {
    _profile = _profile.copyWith(
      wifiQuality: wifiQuality,
      cellularQuality: cellularQuality,
      normalizeVolume: normalizeVolume,
      autoplay: autoplay,
      explicitContentAllowed: explicitContentAllowed,
    );
    notifyListeners();
    _persistPrefs();
    firebase.syncUserProfile(_profile);
  }
}
