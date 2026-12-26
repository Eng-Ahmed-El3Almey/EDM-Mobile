class PlaylistEntry {
  PlaylistEntry({
    required this.id,
    required this.title,
    required this.channel,
    required this.durationSeconds,
    required this.estimatedBytes,
    required this.url,
    this.thumbnailAsset,
    this.thumbnailUrl,
    this.isSelected = true,
  });

  final String id;
  final String title;
  final String channel;
  final int durationSeconds;
  final int estimatedBytes;
  final String url;
  final String? thumbnailAsset;
  final String? thumbnailUrl;
  bool isSelected;

  String get formattedDuration {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get formattedSize {
    final mb = estimatedBytes / (1024 * 1024);
    if (mb >= 1024) return '${(mb / 1024).toStringAsFixed(1)} GB';
    return '${mb.toStringAsFixed(0)} MB';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channel': channel,
        'durationSeconds': durationSeconds,
        'estimatedBytes': estimatedBytes,
        'url': url,
        'thumbnailAsset': thumbnailAsset,
        'thumbnailUrl': thumbnailUrl,
        'isSelected': isSelected,
      };

  factory PlaylistEntry.fromJson(Map<String, dynamic> json) => PlaylistEntry(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Playlist Video',
        channel: json['channel'] as String? ?? 'YouTube Channel',
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 240,
        estimatedBytes:
            (json['estimatedBytes'] as num?)?.toInt() ?? 50 * 1024 * 1024,
        url: json['url'] as String? ?? '',
        thumbnailAsset: json['thumbnailAsset'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        isSelected: json['isSelected'] as bool? ?? true,
      );
}

class PlaylistModel {
  PlaylistModel({
    required this.id,
    required this.title,
    required this.url,
    required this.totalVideoCount,
    required this.totalSizeLabel,
    required this.entries,
  });

  final String id;
  final String title;
  final String url;
  final int totalVideoCount;
  final String totalSizeLabel;
  final List<PlaylistEntry> entries;

  int get selectedCount => entries.where((e) => e.isSelected).length;
  bool get allSelected =>
      entries.isNotEmpty && entries.every((e) => e.isSelected);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'url': url,
        'totalVideoCount': totalVideoCount,
        'totalSizeLabel': totalSizeLabel,
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  factory PlaylistModel.fromJson(Map<String, dynamic> json) => PlaylistModel(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'YouTube Playlist',
        url: json['url'] as String? ?? '',
        totalVideoCount: (json['totalVideoCount'] as num?)?.toInt() ?? 0,
        totalSizeLabel: json['totalSizeLabel'] as String? ?? '0 MB',
        entries: (json['entries'] as List<dynamic>? ?? [])
            .map((e) => PlaylistEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
