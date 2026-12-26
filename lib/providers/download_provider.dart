import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/seed_data.dart';
import '../models/app_settings.dart';
import '../models/download_item.dart';
import '../models/playlist_model.dart';
import '../services/download_engine.dart';
import '../services/metadata_service.dart';
import '../services/storage_service.dart';

class DownloadProvider extends ChangeNotifier {
  DownloadProvider({
    StorageService? storageService,
    MetadataService? metadataService,
    DownloadEngine? downloadEngine,
    bool enableLiveTicker = true,
  })  : _storage = storageService ?? StorageService(),
        _metadata = metadataService ?? MetadataService(),
        _engine = downloadEngine ?? DownloadEngine() {
    _downloads = SeedData.initialDownloads();
    _playlists = SeedData.initialPlaylists();
    _speedHistory = [1.4, 1.8, 1.6, 2.2, 2.0, 2.6, 2.4, 2.8, 2.5, 2.8];
    if (enableLiveTicker) {
      _startTicker();
    }
  }

  final StorageService _storage;
  final MetadataService _metadata;
  final DownloadEngine _engine;

  List<DownloadItem> _downloads = [];
  List<PlaylistModel> _playlists = [];
  AppSettings _settings = const AppSettings();
  List<double> _speedHistory = [];
  int _currentTabIndex = 0;
  DownloadFilter _activeFilter = DownloadFilter.all;
  bool _initialized = false;
  Timer? _ticker;
  int _tickCounter = 0;

  List<DownloadItem> get downloads => List.unmodifiable(_downloads);
  List<PlaylistModel> get playlists => List.unmodifiable(_playlists);
  AppSettings get settings => _settings;
  List<double> get speedHistory => List.unmodifiable(_speedHistory);
  int get currentTabIndex => _currentTabIndex;
  DownloadFilter get activeFilter => _activeFilter;
  bool get initialized => _initialized;

  int get totalCount => _downloads.length;
  int get activeCount => _downloads.where((d) => d.isActive).length;
  int get completedCount =>
      _downloads.where((d) => d.status == DownloadStatus.completed).length;
  int get failedCount =>
      _downloads.where((d) => d.status == DownloadStatus.failed).length;

  double get totalSpeedBytesPerSec => _downloads
      .where((d) => d.status == DownloadStatus.downloading)
      .fold(0.0, (sum, item) => sum + item.speedBytesPerSec);

  double get totalSpeedMbPerSec => totalSpeedBytesPerSec / (1024 * 1024);

  String get formattedTotalSpeed =>
      '${totalSpeedMbPerSec.toStringAsFixed(1)} MB/s';

  List<DownloadItem> get completedItems =>
      _downloads.where((d) => d.status == DownloadStatus.completed).toList();

  List<DownloadItem> get failedItems =>
      _downloads.where((d) => d.status == DownloadStatus.failed).toList();

  List<DownloadItem> filteredDownloads(String searchQuery) {
    final query = searchQuery.trim().toLowerCase();
    return _downloads.where((item) {
      final matchesFilter = switch (_activeFilter) {
        DownloadFilter.all => true,
        DownloadFilter.active => item.status == DownloadStatus.downloading || item.status == DownloadStatus.queued,
        DownloadFilter.paused => item.status == DownloadStatus.paused,
        DownloadFilter.completed => item.status == DownloadStatus.completed,
        DownloadFilter.failed => item.status == DownloadStatus.failed,
      };
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.channel.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  MetadataService get metadataService => _metadata;

  Future<void> initialize() async {
    if (_initialized) return;
    final savedDownloads = await _storage.loadDownloads();
    final savedPlaylists = await _storage.loadPlaylists();
    final savedSettings = await _storage.loadSettings();

    if (savedDownloads != null && savedDownloads.isNotEmpty) {
      _downloads = savedDownloads;
    }
    if (savedPlaylists != null && savedPlaylists.isNotEmpty) {
      _playlists = savedPlaylists;
    }
    if (savedSettings != null) {
      _settings = savedSettings;
    }
    _initialized = true;
    notifyListeners();
  }

  void setTab(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void setDownloadFilter(DownloadFilter filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void openDownloadsWithFilter(DownloadFilter filter) {
    _activeFilter = filter;
    _currentTabIndex = 2;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickCounter++;
      var changed = false;

      for (final item in _downloads) {
        // Real direct downloads update themselves via Dio onReceiveProgress.
        if (item.isDirectUrl) continue;
        if (item.status == DownloadStatus.downloading) {
          final wave = ((_tickCounter % 5) - 2) * 0.08 * 1024 * 1024;
          final base = item.speedBytesPerSec > 0
              ? item.speedBytesPerSec
              : 1.2 * 1024 * 1024;
          final step = (base + wave).clamp(0.4 * 1024 * 1024, 4.5 * 1024 * 1024);
          item.downloadedBytes =
              (item.downloadedBytes + step.round()).clamp(0, item.totalBytes);
          item.speedBytesPerSec = step;
          if (item.downloadedBytes >= item.totalBytes) {
            item.status = DownloadStatus.completed;
            item.speedBytesPerSec = 0;
            item.completedAt = DateTime.now();
            item.localPath =
                '${_settings.downloadFolder}/${_engine.sanitizeFileName(item.title, item.format)}';
          }
          changed = true;
        }
      }

      // Update live sparkline history.
      final currentMb = totalSpeedMbPerSec;
      _speedHistory.add(currentMb > 0 ? currentMb : 0.0);
      if (_speedHistory.length > 14) {
        _speedHistory.removeAt(0);
      }

      if (changed || currentMb > 0) {
        notifyListeners();
      }
    });
  }

  Future<DownloadItem> addDownloadFromUrl({
    required String url,
    required MediaType mediaType,
    required String format,
    required String quality,
    bool subtitlesEnabled = false,
  }) async {
    final trimmed = url.trim();
    final info = await _metadata.resolve(trimmed);
    final isDirect = info.kind == UrlKind.directMedia &&
        trimmed.startsWith(RegExp(r'https?://'));
    final id = 'dl-${DateTime.now().microsecondsSinceEpoch}';

    final estimatedMb = switch (mediaType) {
      MediaType.audio => 10,
      MediaType.video => quality.contains('2160') || quality.contains('4K')
          ? 240
          : quality.contains('1080')
              ? 125
              : quality.contains('720')
                  ? 72
                  : 40,
    };

    final item = DownloadItem(
      id: id,
      title: info.title,
      channel: info.channel,
      url: trimmed,
      mediaType: mediaType,
      format: format,
      quality: quality,
      status: DownloadStatus.downloading,
      totalBytes: estimatedMb * 1024 * 1024,
      downloadedBytes: 0,
      speedBytesPerSec: isDirect ? 0 : 1.3 * 1024 * 1024,
      thumbnailAsset: info.thumbnailUrl == null
          ? (mediaType == MediaType.video
              ? 'assets/images/nature_4k.jpg'
              : null)
          : null,
      thumbnailUrl: info.thumbnailUrl,
      isDirectUrl: isDirect,
      subtitlesEnabled: subtitlesEnabled,
      createdAt: DateTime.now(),
    );

    _downloads.insert(0, item);
    _persistDownloads();
    notifyListeners();

    if (isDirect) {
      unawaited(_runRealDirectDownload(item));
    }
    return item;
  }

  Future<void> _runRealDirectDownload(DownloadItem item) async {
    try {
      final path = await _engine.startDirectDownload(
        id: item.id,
        url: item.url,
        title: item.title,
        format: item.format,
        folder: _settings.downloadFolder,
        onProgress: (received, total, speed) {
          item.downloadedBytes = received;
          if (total > 0) item.totalBytes = total;
          item.speedBytesPerSec = speed;
          notifyListeners();
        },
      );
      item.status = DownloadStatus.completed;
      item.downloadedBytes = item.totalBytes;
      item.speedBytesPerSec = 0;
      item.localPath = path;
      item.completedAt = DateTime.now();
    } catch (e) {
      if (item.status == DownloadStatus.paused) {
        // User intentionally paused it.
        item.speedBytesPerSec = 0;
      } else {
        item.status = DownloadStatus.failed;
        item.speedBytesPerSec = 0;
        item.errorMessage = 'Download interrupted';
      }
    }
    _persistDownloads();
    notifyListeners();
  }

  void togglePauseResume(String id) {
    final idx = _downloads.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    final item = _downloads[idx];

    if (item.status == DownloadStatus.downloading) {
      item.status = DownloadStatus.paused;
      item.speedBytesPerSec = 0;
      if (item.isDirectUrl) {
        _engine.cancel(item.id);
      }
    } else if (item.status == DownloadStatus.paused ||
        item.status == DownloadStatus.queued ||
        item.status == DownloadStatus.failed) {
      item.status = DownloadStatus.downloading;
      item.errorMessage = null;
      if (item.isDirectUrl) {
        unawaited(_runRealDirectDownload(item));
      } else {
        item.speedBytesPerSec = 1.2 * 1024 * 1024;
      }
    }
    _persistDownloads();
    notifyListeners();
  }

  void pauseAll() {
    for (final item in _downloads) {
      if (item.status == DownloadStatus.downloading) {
        item.status = DownloadStatus.paused;
        item.speedBytesPerSec = 0;
        if (item.isDirectUrl) _engine.cancel(item.id);
      }
    }
    _persistDownloads();
    notifyListeners();
  }

  void resumeAll() {
    for (final item in _downloads) {
      if (item.status == DownloadStatus.paused ||
          item.status == DownloadStatus.queued) {
        item.status = DownloadStatus.downloading;
        if (item.isDirectUrl) {
          unawaited(_runRealDirectDownload(item));
        } else {
          item.speedBytesPerSec = 1.1 * 1024 * 1024;
        }
      }
    }
    _persistDownloads();
    notifyListeners();
  }

  void deleteDownload(String id) {
    _engine.cancel(id);
    _downloads.removeWhere((d) => d.id == id);
    _persistDownloads();
    notifyListeners();
  }

  void clearHistory({required bool completedTab}) {
    final target =
        completedTab ? DownloadStatus.completed : DownloadStatus.failed;
    _downloads.removeWhere((d) => d.status == target);
    _persistDownloads();
    notifyListeners();
  }

  void clearCompleted() {
    _downloads.removeWhere((d) => d.status == DownloadStatus.completed);
    _persistDownloads();
    notifyListeners();
  }

  // Playlist Management
  void togglePlaylistEntry(String playlistId, String entryId) {
    final pl = _playlists.where((p) => p.id == playlistId).firstOrNull;
    if (pl == null) return;
    final entry = pl.entries.where((e) => e.id == entryId).firstOrNull;
    if (entry == null) return;
    entry.isSelected = !entry.isSelected;
    _persistPlaylists();
    notifyListeners();
  }

  void toggleSelectAllPlaylist(String playlistId) {
    final pl = _playlists.where((p) => p.id == playlistId).firstOrNull;
    if (pl == null) return;
    final next = !pl.allSelected;
    for (final e in pl.entries) {
      e.isSelected = next;
    }
    _persistPlaylists();
    notifyListeners();
  }

  void removePlaylist(String playlistId) {
    _playlists.removeWhere((playlist) => playlist.id == playlistId);
    _persistPlaylists();
    notifyListeners();
  }

  int queueSelectedFromPlaylist(String playlistId) {
    final pl = _playlists.where((p) => p.id == playlistId).firstOrNull;
    if (pl == null) return 0;
    final selected = pl.entries.where((e) => e.isSelected).toList();
    for (final entry in selected.reversed) {
      final item = DownloadItem(
        id: 'dl-pl-${DateTime.now().microsecondsSinceEpoch}-${entry.id}',
        title: entry.title,
        channel: entry.channel,
        url: entry.url,
        mediaType: MediaType.video,
        format: _settings.defaultVideoFormat,
        quality: _settings.defaultVideoQuality,
        status: DownloadStatus.downloading,
        totalBytes: entry.estimatedBytes,
        downloadedBytes: 0,
        speedBytesPerSec: 1.0 * 1024 * 1024,
        durationSeconds: entry.durationSeconds,
        thumbnailAsset: entry.thumbnailAsset,
        thumbnailUrl: entry.thumbnailUrl,
        createdAt: DateTime.now(),
      );
      _downloads.insert(0, item);
    }
    _activeFilter = DownloadFilter.active;
    _currentTabIndex = 1;
    _persistDownloads();
    notifyListeners();
    return selected.length;
  }

  Future<PlaylistModel> addPlaylistFromUrl(String rawUrl) async {
    final info = await _metadata.resolve(rawUrl);
    final pl = PlaylistModel(
      id: 'pl-${DateTime.now().microsecondsSinceEpoch}',
      title: info.title,
      url: rawUrl.trim(),
      totalVideoCount: 3,
      totalSizeLabel: '285 MB',
      entries: [
        PlaylistEntry(
          id: 'e1-${DateTime.now().millisecondsSinceEpoch}',
          title: '${info.title} - Part 1',
          channel: info.channel,
          durationSeconds: 615,
          estimatedBytes: 85 * 1024 * 1024,
          url: rawUrl.trim(),
          thumbnailAsset: 'assets/images/nature_4k.jpg',
          thumbnailUrl: info.thumbnailUrl,
        ),
        PlaylistEntry(
          id: 'e2-${DateTime.now().millisecondsSinceEpoch}',
          title: '${info.title} - Part 2',
          channel: info.channel,
          durationSeconds: 740,
          estimatedBytes: 110 * 1024 * 1024,
          url: rawUrl.trim(),
          thumbnailAsset: 'assets/images/city_trailer.jpg',
        ),
        PlaylistEntry(
          id: 'e3-${DateTime.now().millisecondsSinceEpoch}',
          title: '${info.title} - Part 3',
          channel: info.channel,
          durationSeconds: 580,
          estimatedBytes: 90 * 1024 * 1024,
          url: rawUrl.trim(),
          thumbnailAsset: 'assets/images/movie_trailer.jpg',
        ),
      ],
    );
    _playlists.insert(0, pl);
    _persistPlaylists();
    notifyListeners();
    return pl;
  }

  // Settings
  void updateSettings(AppSettings updated) {
    _settings = updated;
    unawaited(_storage.saveSettings(updated));
    notifyListeners();
  }

  String exportBackupJson() {
    return _storage.exportBackupJson(
      downloads: _downloads,
      playlists: _playlists,
      settings: _settings,
    );
  }

  void _persistDownloads() {
    unawaited(_storage.saveDownloads(_downloads));
  }

  void _persistPlaylists() {
    unawaited(_storage.savePlaylists(_playlists));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _engine.cancelAll();
    super.dispose();
  }
}
