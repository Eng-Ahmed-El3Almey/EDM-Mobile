import 'package:dio/dio.dart';

enum UrlKind { directMedia, youtubeVideo, youtubePlaylist, unknown }

class ResolvedMediaInfo {
  const ResolvedMediaInfo({
    required this.kind,
    required this.title,
    required this.channel,
    required this.url,
    this.thumbnailUrl,
    this.playlistId,
  });

  final UrlKind kind;
  final String title;
  final String channel;
  final String url;
  final String? thumbnailUrl;
  final String? playlistId;
}

class MetadataService {
  MetadataService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 6),
                receiveTimeout: const Duration(seconds: 6),
              ),
            );

  final Dio _dio;

  static final RegExp _youtubeVideoRegex = RegExp(
    r'(?:youtube\.com\/watch\?v=|youtu\.be\/|youtube\.com\/shorts\/)([A-Za-z0-9_-]{11})',
    caseSensitive: false,
  );

  static final RegExp _youtubePlaylistRegex = RegExp(
    r'[?&]list=([A-Za-z0-9_-]+)',
    caseSensitive: false,
  );

  static const Set<String> _directExtensions = {
    'mp4',
    'mkv',
    'webm',
    'mov',
    'avi',
    'mp3',
    'm4a',
    'aac',
    'wav',
    'flac',
    'ogg',
  };

  UrlKind classifyUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return UrlKind.unknown;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return UrlKind.unknown;
    }

    final host = uri.host.toLowerCase();
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      if (_youtubePlaylistRegex.hasMatch(trimmed) &&
          (uri.path.contains('playlist') ||
              !_youtubeVideoRegex.hasMatch(trimmed))) {
        return UrlKind.youtubePlaylist;
      }
      if (_youtubeVideoRegex.hasMatch(trimmed)) {
        return UrlKind.youtubeVideo;
      }
      if (_youtubePlaylistRegex.hasMatch(trimmed)) {
        return UrlKind.youtubePlaylist;
      }
    }

    final pathLower = uri.path.toLowerCase();
    final dotIndex = pathLower.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < pathLower.length - 1) {
      final ext = pathLower.substring(dotIndex + 1);
      if (_directExtensions.contains(ext)) {
        return UrlKind.directMedia;
      }
    }

    return UrlKind.directMedia;
  }

  String? extractPlaylistId(String rawUrl) {
    final match = _youtubePlaylistRegex.firstMatch(rawUrl.trim());
    return match?.group(1);
  }

  String? extractVideoId(String rawUrl) {
    final match = _youtubeVideoRegex.firstMatch(rawUrl.trim());
    return match?.group(1);
  }

  /// Resolves public metadata using YouTube's official public oEmbed endpoint
  /// for YouTube URLs, or filename parsing for direct HTTP/HTTPS media links.
  Future<ResolvedMediaInfo> resolve(String rawUrl) async {
    final url = rawUrl.trim();
    final kind = classifyUrl(url);

    if (kind == UrlKind.youtubeVideo || kind == UrlKind.youtubePlaylist) {
      final playlistId = extractPlaylistId(url);
      final videoId = extractVideoId(url);

      try {
        final response = await _dio.get<Map<String, dynamic>>(
          'https://www.youtube.com/oembed',
          queryParameters: {
            'url': url,
            'format': 'json',
          },
        );
        final data = response.data;
        if (data != null) {
          return ResolvedMediaInfo(
            kind: kind,
            title: (data['title'] as String?)?.trim().isNotEmpty == true
                ? (data['title'] as String).trim()
                : (kind == UrlKind.youtubePlaylist
                    ? 'YouTube Playlist'
                    : 'YouTube Video'),
            channel: (data['author_name'] as String?)?.trim().isNotEmpty == true
                ? (data['author_name'] as String).trim()
                : 'YouTube Channel',
            url: url,
            thumbnailUrl: data['thumbnail_url'] as String? ??
                (videoId != null
                    ? 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg'
                    : null),
            playlistId: playlistId,
          );
        }
      } catch (_) {
        // Offline or oEmbed unavailable — fall back cleanly to ID-based preview.
      }

      return ResolvedMediaInfo(
        kind: kind,
        title: kind == UrlKind.youtubePlaylist
            ? 'YouTube Playlist (${playlistId ?? 'New'})'
            : 'YouTube Video (${videoId ?? 'Preview'})',
        channel: 'YouTube Channel',
        url: url,
        thumbnailUrl: videoId != null
            ? 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg'
            : null,
        playlistId: playlistId,
      );
    }

    final uri = Uri.tryParse(url);
    String derivedTitle = 'Media Download';
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last;
      if (last.isNotEmpty) {
        derivedTitle = Uri.decodeComponent(last)
            .replaceAll(RegExp(r'\.[A-Za-z0-9]{2,5}$'), '')
            .replaceAll(RegExp(r'[_-]+'), ' ')
            .trim();
      }
    }

    return ResolvedMediaInfo(
      kind: kind,
      title: derivedTitle.isEmpty ? 'Media Download' : derivedTitle,
      channel: uri?.host ?? 'Direct URL',
      url: url,
    );
  }
}
