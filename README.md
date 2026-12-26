# El3Almey Download Manager (Flutter Android App)

A Flutter Android application implementing the **El3Almey Download Manager** UI design with deep-navy dark mode (plus light mode toggle), persistent state, direct HTTP/HTTPS media downloads, playlist selection, history management, and an interactive media player screen.

## Implemented Screens (8/8)

1. **Splash Screen** (`lib/screens/splash_screen.dart`): Layered wave background, glossy 3D blue download logo, tagline, and animated sweep-arc loader.
2. **Home Dashboard** (`lib/screens/home_screen.dart`): Live Total / Active / Completed / Failed gradient cards, Download Speed sparkline chart, Available Storage progress card, Quick Download CTA, Shortcuts row, navigation Drawer, and Alerts sheet.
3. **Quick Download** (`lib/screens/quick_download_screen.dart`): URL input with clipboard paste, Video / Audio segmented switch, Format & Quality selectors, expandable Advanced Options, clapperboard/cloud artwork, and automatic YouTube playlist detection.
4. **Downloads** (`lib/screens/downloads_screen.dart`): Inline search, `All / Active / Completed / Failed` filter chips, progress bars with live speeds, pause/resume/retry actions, swipe-to-delete, and bulk menu actions.
5. **Playlists** (`lib/screens/playlists_screen.dart`): Playlist header card, `Select All` toggle, per-video checkboxes, `+` import URL dialog, and batch `Download Selected (N)` action.
6. **Now Playing** (`lib/screens/now_playing_screen.dart`): Large preview stage, interactive scrubber, play/pause/skip/shuffle/repeat transport controls, and playback speed selector (`0.5x`–`2.0x`).
7. **History** (`lib/screens/history_screen.dart`): `Completed / Failed` segmented toggle, search, saved location preview, link share copy, retry for failed items, and Clear History confirmation.
8. **Settings** (`lib/screens/settings_screen.dart`): Persistent download folder, concurrent download count, default video/audio quality & formats, notifications, live **Dark / Light Theme** switch, Wi-Fi only & auto-retry toggles, and JSON backup copy.

## Project Structure

```text
lib/
  main.dart
  theme/          # Color tokens and dark/light ThemeData
  models/         # DownloadItem, PlaylistModel, AppSettings
  services/       # StorageService, MetadataService, DownloadEngine
  providers/      # DownloadProvider (ChangeNotifier)
  data/           # Initial sample data matching UI showcase
  widgets/        # BrandLogo, WaveBackground, SpeedSparkline, QuickDownloadArt, etc.
  screens/        # All 8 application screens + MainShell
assets/images/    # Bundled thumbnail images for sample cards
```

## Notes on Downloads

- **Direct HTTP/HTTPS media links** (`.mp4`, `.mp3`, `.mkv`, `.webm`, `.m4a`, etc.) are downloaded directly to the device storage using `dio` with live speed calculation and cancel/pause support.
- **YouTube URLs**: Public metadata (title, channel, thumbnail) is fetched using YouTube's official public oEmbed endpoint (`https://www.youtube.com/oembed`). No DRM bypass or scraping code is included; direct file extraction from protected YouTube streams is restricted by YouTube Terms of Service.

## Running & Building

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
