# TIDAL — Multi-Platform HiRes Music & HD Video App (Flutter)

A 1:1 TIDAL-inspired cross-platform music and video streaming application built with **Flutter 3.50** (`Dart 3.14`) for **Android, iOS, macOS, Windows, Linux, and Web**.

## Design & Brand Kit
- **Canva Brand & UI System Presentation**: https://canva.link/95fvjvfh73wx9lw
- **Color Palette**: Pure Pitch-Black (`#000000`), Charcoal Surfaces (`#121214`, `#1A1A1E`), HiFi Lossless Cyan (`#00FFFF`), HiRes `MAX` Gold (`#FFD43B`), and Spatial `DOLBY ATMOS` Violet (`#9B87F5`).

## Core Features
- **3-Tier Responsive Shell**:
  - **Mobile (`< 640px`)**: Floating glass mini-player (swipe horizontally to skip tracks) + 4-tab bottom navigation (`Home`, `Explore`, `Videos`, `Collection`) + immersive fullscreen Now Playing sheet.
  - **Tablet (`640px – 1039px`)**: Collapsible Navigation Rail + persistent bottom transport bar + slide-over Queue/Lyrics/Credits drawer.
  - **Desktop & Web (`>= 1040px`)**: Left TIDAL Sidebar with pinned & user playlists, `<` / `>` navigation history, global search bar, optional docked right-hand panel (`Queue`, `Time-Synced Lyrics`, `Studio Credits`), and 3-zone persistent bottom player bar.
- **Unified Audio & HD Video Engine**:
  - Seamless **`Audio | Video` pill toggle** on tracks with music videos while preserving playback progress.
  - `just_audio` + `video_player` across Android, iOS, macOS, and Web, plus a zero-header `libgstreamer-1.0.so.0` Dart FFI hardware audio engine and 60fps Cinema Stage visualizer on Linux Desktop.
  - Interactive **Audio Signal Path** modal (`MAX 24-bit/192 kHz HiRes FLAC`, `HIGH 16-bit/44.1 kHz`, `DOLBY ATMOS`, `LOW`), output device selector, Theater Mode, and floating Mini-Video Picture-in-Picture (PiP).
  - Clickable **Time-Synced Lyrics** (tap any lyric line to seek) and full **Track Credits**.
- **Firebase Auth, Cloud Firestore & Offline Persistence**:
  - Production-hardened [firestore.rules](firestore.rules), [firestore.indexes.json](firestore.indexes.json), and [firebase.json](firebase.json).
  - Works immediately out-of-the-box with bundled stereo WAV audio samples, 16 HD artworks, and local persistence (`SharedPreferences`), and automatically activates live **Firebase Auth** & **Cloud Firestore** sync when Firebase keys are supplied.

## Running on Any Platform

```bash
# Linux Desktop
flutter run -d linux

# Web (Chrome / Brave)
flutter run -d chrome

# Android / iOS / macOS / Windows
flutter run -d android
flutter run -d ios
flutter run -d macos
flutter run -d windows
```

### Connecting Live Firebase Project (Optional)
Pass your Firebase Web/App credentials via `--dart-define` (or place native `google-services.json` / `GoogleService-Info.plist`):

```bash
flutter run -d chrome \
  --dart-define=FIREBASE_PROJECT_ID=your-project-id \
  --dart-define=FIREBASE_API_KEY=your-api-key \
  --dart-define=FIREBASE_APP_ID=your-app-id
```

## Desktop & Web Keyboard Shortcuts
| Shortcut | Action |
| :--- | :--- |
| `Space` | Play / Pause |
| `←` / `→` | Seek -10s / +10s |
| `↑` / `↓` | Volume Up / Down |
| `M` | Mute / Unmute |
| `L` | Toggle Synced Lyrics Panel |
| `Q` | Toggle Play Queue Panel |
| `Ctrl / Cmd + K` | Focus Global Search |
