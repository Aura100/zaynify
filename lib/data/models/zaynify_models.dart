import 'package:material_ui/material_ui.dart';
import '../../core/widgets/zaynify_badges.dart';

export '../../core/widgets/zaynify_badges.dart' show AudioQualityTier;

class LyricLine {
  final Duration timestamp;
  final String text;

  const LyricLine({required this.timestamp, required this.text});

  Map<String, dynamic> toJson() => {
        'timestampMs': timestamp.inMilliseconds,
        'text': text,
      };

  factory LyricLine.fromJson(Map<String, dynamic> json) => LyricLine(
        timestamp: Duration(milliseconds: (json['timestampMs'] as num?)?.toInt() ?? 0),
        text: (json['text'] as String?) ?? '',
      );
}

class TrackCredit {
  final String role;
  final String name;

  const TrackCredit({required this.role, required this.name});

  Map<String, dynamic> toJson() => {'role': role, 'name': name};

  factory TrackCredit.fromJson(Map<String, dynamic> json) => TrackCredit(
        role: (json['role'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
      );
}

class ZaynifyArtist {
  final String id;
  final String name;
  final String bio;
  final String heroImageUrl;
  final String avatarUrl;
  final List<String> genres;
  final int monthlyListeners;
  final bool verified;
  final int accentColorValue;

  const ZaynifyArtist({
    required this.id,
    required this.name,
    required this.bio,
    required this.heroImageUrl,
    required this.avatarUrl,
    required this.genres,
    required this.monthlyListeners,
    this.verified = true,
    this.accentColorValue = 0xFF00FFFF,
  });

  Color get accentColor => Color(accentColorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bio': bio,
        'heroImageUrl': heroImageUrl,
        'avatarUrl': avatarUrl,
        'genres': genres,
        'monthlyListeners': monthlyListeners,
        'verified': verified,
        'accentColorValue': accentColorValue,
      };
}

class ZaynifyAlbum {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String coverUrl;
  final int releaseYear;
  final String releaseType; // Album, EP, Single
  final AudioQualityTier quality;
  final List<String> trackIds;
  final int accentColorValue;
  final String editorialNote;
  final bool explicit;

  const ZaynifyAlbum({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.coverUrl,
    required this.releaseYear,
    this.releaseType = 'Album',
    this.quality = AudioQualityTier.max,
    required this.trackIds,
    this.accentColorValue = 0xFF00FFFF,
    this.editorialNote = '',
    this.explicit = false,
  });

  Color get accentColor => Color(accentColorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artistId': artistId,
        'artistName': artistName,
        'coverUrl': coverUrl,
        'releaseYear': releaseYear,
        'releaseType': releaseType,
        'quality': quality.name,
        'trackIds': trackIds,
        'accentColorValue': accentColorValue,
        'editorialNote': editorialNote,
        'explicit': explicit,
      };
}

class ZaynifyTrack {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final List<String> featuredArtists;
  final String albumId;
  final String albumTitle;
  final String coverUrl;
  final String audioAsset;
  final String? remoteStreamUrl;
  final String? videoId;
  final Duration duration;
  final int trackNumber;
  final bool explicit;
  final AudioQualityTier quality;
  final int bpm;
  final String musicalKey;
  final String signalPathSpec;
  final List<LyricLine> lyrics;
  final List<TrackCredit> credits;
  final int accentColorValue;
  final int playCount;

  const ZaynifyTrack({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    this.featuredArtists = const [],
    required this.albumId,
    required this.albumTitle,
    required this.coverUrl,
    required this.audioAsset,
    this.remoteStreamUrl,
    this.videoId,
    required this.duration,
    required this.trackNumber,
    this.explicit = false,
    this.quality = AudioQualityTier.max,
    this.bpm = 120,
    this.musicalKey = 'Am',
    this.signalPathSpec = 'FLAC • 24-bit • 192 kHz • 5,412 kbps',
    this.lyrics = const [],
    this.credits = const [],
    this.accentColorValue = 0xFF00FFFF,
    this.playCount = 100000,
  });

  Color get accentColor => Color(accentColorValue);

  bool get hasVideo => videoId != null && videoId!.isNotEmpty;

  String get fullArtistLine {
    if (featuredArtists.isEmpty) return artistName;
    return '$artistName feat. ${featuredArtists.join(', ')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artistId': artistId,
        'artistName': artistName,
        'featuredArtists': featuredArtists,
        'albumId': albumId,
        'albumTitle': albumTitle,
        'coverUrl': coverUrl,
        'audioAsset': audioAsset,
        'remoteStreamUrl': remoteStreamUrl,
        'videoId': videoId,
        'durationMs': duration.inMilliseconds,
        'trackNumber': trackNumber,
        'explicit': explicit,
        'quality': quality.name,
        'bpm': bpm,
        'musicalKey': musicalKey,
        'signalPathSpec': signalPathSpec,
        'accentColorValue': accentColorValue,
        'playCount': playCount,
      };
}

class ZaynifyVideo {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String thumbnailUrl;
  final String videoStreamUrl;
  final String fallbackAudioAsset;
  final String? linkedTrackId;
  final Duration duration;
  final int releaseYear;
  final String resolutionLabel;
  final String category; // Music Video, Live Session, Zaynify Original, 360 Spatial
  final int accentColorValue;
  final int viewsCount;
  final String description;

  const ZaynifyVideo({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.thumbnailUrl,
    required this.videoStreamUrl,
    required this.fallbackAudioAsset,
    this.linkedTrackId,
    required this.duration,
    required this.releaseYear,
    this.resolutionLabel = '1080P HD',
    this.category = 'Music Video',
    this.accentColorValue = 0xFF00FFFF,
    this.viewsCount = 420000,
    this.description = '',
  });

  Color get accentColor => Color(accentColorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artistId': artistId,
        'artistName': artistName,
        'thumbnailUrl': thumbnailUrl,
        'videoStreamUrl': videoStreamUrl,
        'fallbackAudioAsset': fallbackAudioAsset,
        'linkedTrackId': linkedTrackId,
        'durationMs': duration.inMilliseconds,
        'releaseYear': releaseYear,
        'resolutionLabel': resolutionLabel,
        'category': category,
        'accentColorValue': accentColorValue,
        'viewsCount': viewsCount,
        'description': description,
      };
}

class ZaynifyPlaylist {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String creatorName;
  final String ownerId;
  final String coverUrl;
  final List<String> trackIds;
  final bool isEditorial;
  final bool isMix;
  final bool isPublic;
  final AudioQualityTier? qualityBadge;
  final int accentColorValue;
  final DateTime updatedAt;

  const ZaynifyPlaylist({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.description,
    this.creatorName = 'ZAYNIFY',
    this.ownerId = 'zaynify_editorial',
    required this.coverUrl,
    required this.trackIds,
    this.isEditorial = true,
    this.isMix = false,
    this.isPublic = true,
    this.qualityBadge,
    this.accentColorValue = 0xFF00FFFF,
    required this.updatedAt,
  });

  Color get accentColor => Color(accentColorValue);

  ZaynifyPlaylist copyWith({
    String? title,
    String? subtitle,
    String? description,
    String? coverUrl,
    List<String>? trackIds,
    bool? isPublic,
    int? accentColorValue,
    DateTime? updatedAt,
  }) {
    return ZaynifyPlaylist(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      creatorName: creatorName,
      ownerId: ownerId,
      coverUrl: coverUrl ?? this.coverUrl,
      trackIds: trackIds ?? this.trackIds,
      isEditorial: isEditorial,
      isMix: isMix,
      isPublic: isPublic ?? this.isPublic,
      qualityBadge: qualityBadge,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'description': description,
        'creatorName': creatorName,
        'ownerId': ownerId,
        'coverUrl': coverUrl,
        'trackIds': trackIds,
        'isEditorial': isEditorial,
        'isMix': isMix,
        'isPublic': isPublic,
        'accentColorValue': accentColorValue,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ZaynifyPlaylist.fromJson(Map<String, dynamic> json) => ZaynifyPlaylist(
        id: (json['id'] as String?) ?? '',
        title: (json['title'] as String?) ?? 'Untitled Playlist',
        subtitle: (json['subtitle'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        creatorName: (json['creatorName'] as String?) ?? 'You',
        ownerId: (json['ownerId'] as String?) ?? 'local_user',
        coverUrl: (json['coverUrl'] as String?) ?? 'assets/images/albums/midnight_flac.png',
        trackIds: ((json['trackIds'] as List?) ?? const []).map((e) => e.toString()).toList(),
        isEditorial: (json['isEditorial'] as bool?) ?? false,
        isMix: (json['isMix'] as bool?) ?? false,
        isPublic: (json['isPublic'] as bool?) ?? true,
        accentColorValue: (json['accentColorValue'] as num?)?.toInt() ?? 0xFF00FFFF,
        updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? DateTime(2026, 1, 1),
      );
}

class ZaynifyGenreCategory {
  final String id;
  final String title;
  final String subtitle;
  final int accentColorValue;
  final String coverUrl;
  final IconData icon;

  const ZaynifyGenreCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.accentColorValue,
    required this.coverUrl,
    required this.icon,
  });

  Color get accentColor => Color(accentColorValue);
}

class ZaynifyUserProfile {
  final String uid;
  final String displayName;
  final String email;
  final bool isGuest;
  final bool isFirebaseConnected;
  final AudioQualityTier wifiQuality;
  final AudioQualityTier cellularQuality;
  final bool normalizeVolume;
  final bool autoplay;
  final bool explicitContentAllowed;
  final List<String> likedArtistIds;
  final bool onboarded;

  const ZaynifyUserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.isGuest = true,
    this.isFirebaseConnected = false,
    this.wifiQuality = AudioQualityTier.max,
    this.cellularQuality = AudioQualityTier.high,
    this.normalizeVolume = true,
    this.autoplay = true,
    this.explicitContentAllowed = true,
    this.likedArtistIds = const [],
    this.onboarded = false,
  });

  ZaynifyUserProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    bool? isGuest,
    bool? isFirebaseConnected,
    AudioQualityTier? wifiQuality,
    AudioQualityTier? cellularQuality,
    bool? normalizeVolume,
    bool? autoplay,
    bool? explicitContentAllowed,
    List<String>? likedArtistIds,
    bool? onboarded,
  }) {
    return ZaynifyUserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
      isFirebaseConnected: isFirebaseConnected ?? this.isFirebaseConnected,
      wifiQuality: wifiQuality ?? this.wifiQuality,
      cellularQuality: cellularQuality ?? this.cellularQuality,
      normalizeVolume: normalizeVolume ?? this.normalizeVolume,
      autoplay: autoplay ?? this.autoplay,
      explicitContentAllowed: explicitContentAllowed ?? this.explicitContentAllowed,
      likedArtistIds: likedArtistIds ?? this.likedArtistIds,
      onboarded: onboarded ?? this.onboarded,
    );
  }
}
