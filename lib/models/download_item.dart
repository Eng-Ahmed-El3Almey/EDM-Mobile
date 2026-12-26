enum MediaType { video, audio }

enum DownloadStatus { queued, downloading, paused, completed, failed }

enum DownloadFilter { all, active, paused, completed, failed }

class DownloadItem {
  DownloadItem({
    required this.id,
    required this.title,
    required this.channel,
    required this.url,
    required this.mediaType,
    required this.format,
    required this.quality,
    required this.status,
    required this.totalBytes,
    this.downloadedBytes = 0,
    this.speedBytesPerSec = 0,
    this.durationSeconds = 200,
    this.thumbnailAsset,
    this.thumbnailUrl,
    this.localPath,
    this.errorMessage,
    this.isDirectUrl = false,
    this.subtitlesEnabled = false,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String title;
  final String channel;
  final String url;
  final MediaType mediaType;
  final String format;
  final String quality;
  DownloadStatus status;
  int totalBytes;
  int downloadedBytes;
  double speedBytesPerSec;
  final int durationSeconds;
  final String? thumbnailAsset;
  final String? thumbnailUrl;
  String? localPath;
  String? errorMessage;
  final bool isDirectUrl;
  final bool subtitlesEnabled;
  final DateTime createdAt;
  DateTime? completedAt;

  double get progress {
    if (status == DownloadStatus.completed) return 1.0;
    if (totalBytes <= 0) return 0.0;
    return (downloadedBytes / totalBytes).clamp(0.0, 1.0);
  }

  bool get isActive =>
      status == DownloadStatus.downloading ||
      status == DownloadStatus.paused ||
      status == DownloadStatus.queued;

  String get formattedSize {
    final mb = totalBytes / (1024 * 1024);
    if (mb >= 1024) {
      return '${(mb / 1024).toStringAsFixed(1)} GB';
    }
    if (mb >= 10) {
      return '${mb.toStringAsFixed(0)} MB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get formattedDownloaded {
    final mb = downloadedBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get formattedSpeed {
    if (speedBytesPerSec <= 0) return '0 KB/s';
    final mbps = speedBytesPerSec / (1024 * 1024);
    if (mbps >= 1.0) {
      return '${mbps.toStringAsFixed(1)} MB/s';
    }
    final kbps = speedBytesPerSec / 1024;
    return '${kbps.toStringAsFixed(0)} KB/s';
  }

  String get formattedDate {
    final d = completedAt ?? createdAt;
    return '${d.month}/${d.day}/${d.year}';
  }

  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get statusSubtitle {
    switch (status) {
      case DownloadStatus.downloading:
        return '$formattedDownloaded / $formattedSize • $formattedSpeed';
      case DownloadStatus.paused:
        return 'Paused • $formattedSize';
      case DownloadStatus.queued:
        return 'Queued • $formattedSize';
      case DownloadStatus.completed:
        return 'Completed • $formattedSize';
      case DownloadStatus.failed:
        return errorMessage != null && errorMessage!.isNotEmpty
            ? 'Failed • $errorMessage'
            : 'Failed • Tap to retry';
    }
  }

  DownloadItem copyWith({
    DownloadStatus? status,
    int? totalBytes,
    int? downloadedBytes,
    double? speedBytesPerSec,
    String? localPath,
    String? errorMessage,
    DateTime? completedAt,
  }) {
    return DownloadItem(
      id: id,
      title: title,
      channel: channel,
      url: url,
      mediaType: mediaType,
      format: format,
      quality: quality,
      status: status ?? this.status,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      speedBytesPerSec: speedBytesPerSec ?? this.speedBytesPerSec,
      durationSeconds: durationSeconds,
      thumbnailAsset: thumbnailAsset,
      thumbnailUrl: thumbnailUrl,
      localPath: localPath ?? this.localPath,
      errorMessage: errorMessage ?? this.errorMessage,
      isDirectUrl: isDirectUrl,
      subtitlesEnabled: subtitlesEnabled,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channel': channel,
        'url': url,
        'mediaType': mediaType.name,
        'format': format,
        'quality': quality,
        'status': status.name,
        'totalBytes': totalBytes,
        'downloadedBytes': downloadedBytes,
        'speedBytesPerSec': speedBytesPerSec,
        'durationSeconds': durationSeconds,
        'thumbnailAsset': thumbnailAsset,
        'thumbnailUrl': thumbnailUrl,
        'localPath': localPath,
        'errorMessage': errorMessage,
        'isDirectUrl': isDirectUrl,
        'subtitlesEnabled': subtitlesEnabled,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory DownloadItem.fromJson(Map<String, dynamic> json) {
    return DownloadItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled Media',
      channel: json['channel'] as String? ?? 'El3Almey Source',
      url: json['url'] as String? ?? '',
      mediaType: MediaType.values.firstWhere(
        (e) => e.name == json['mediaType'],
        orElse: () => MediaType.video,
      ),
      format: json['format'] as String? ?? 'MP4',
      quality: json['quality'] as String? ?? '1080p',
      status: DownloadStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DownloadStatus.queued,
      ),
      totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 40 * 1024 * 1024,
      downloadedBytes: (json['downloadedBytes'] as num?)?.toInt() ?? 0,
      speedBytesPerSec: (json['speedBytesPerSec'] as num?)?.toDouble() ?? 0,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 180,
      thumbnailAsset: json['thumbnailAsset'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      localPath: json['localPath'] as String?,
      errorMessage: json['errorMessage'] as String?,
      isDirectUrl: json['isDirectUrl'] as bool? ?? false,
      subtitlesEnabled: json['subtitlesEnabled'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}
