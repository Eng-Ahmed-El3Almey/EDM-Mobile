import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

typedef DownloadProgressCallback = void Function(
  int receivedBytes,
  int totalBytes,
  double speedBytesPerSec,
);

/// Handles real HTTP/HTTPS direct media file downloads with cancel support.
class DownloadEngine {
  DownloadEngine({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(minutes: 10),
                followRedirects: true,
              ),
            );

  final Dio _dio;
  final Map<String, CancelToken> _cancelTokens = {};

  Future<Directory> resolveDownloadDirectory(String configuredFolder) async {
    Directory base;
    try {
      if (Platform.isAndroid) {
        base = (await getExternalStorageDirectory()) ??
            await getApplicationDocumentsDirectory();
      } else {
        base = await getApplicationDocumentsDirectory();
      }
    } catch (_) {
      base = Directory.systemTemp;
    }

    final cleanFolder = configuredFolder
        .replaceAll('\\', '/')
        .replaceAll('..', '')
        .split('/')
        .where((s) => s.isNotEmpty)
        .join('/');
    final dir = Directory(
      '${base.path}/${cleanFolder.isEmpty ? 'El3Almey' : cleanFolder}',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String sanitizeFileName(String title, String format) {
    final safe = title
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .trim();
    final trimmed = safe.isEmpty ? 'el3almey_media' : safe;
    final maxLen = trimmed.length > 60 ? trimmed.substring(0, 60) : trimmed;
    return '$maxLen.${format.toLowerCase()}';
  }

  Future<String> startDirectDownload({
    required String id,
    required String url,
    required String title,
    required String format,
    required String folder,
    required DownloadProgressCallback onProgress,
  }) async {
    final cancelToken = CancelToken();
    _cancelTokens[id] = cancelToken;

    final dir = await resolveDownloadDirectory(folder);
    final fileName = sanitizeFileName(title, format);
    final savePath = '${dir.path}/$fileName';

    var lastBytes = 0;
    var lastTime = DateTime.now();
    var smoothSpeed = 0.0;

    try {
      await _dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        deleteOnError: false,
        onReceiveProgress: (received, total) {
          final now = DateTime.now();
          final elapsedMs = now.difference(lastTime).inMilliseconds;
          if (elapsedMs >= 300) {
            final deltaBytes = received - lastBytes;
            if (deltaBytes > 0) {
              final instant = deltaBytes / (elapsedMs / 1000.0);
              smoothSpeed = smoothSpeed == 0
                  ? instant
                  : (smoothSpeed * 0.6) + (instant * 0.4);
            }
            lastBytes = received;
            lastTime = now;
            onProgress(received, total, smoothSpeed);
          } else if (total > 0 && received == total) {
            onProgress(received, total, smoothSpeed);
          }
        },
      );
      return savePath;
    } finally {
      _cancelTokens.remove(id);
    }
  }

  void cancel(String id) {
    final token = _cancelTokens.remove(id);
    if (token != null && !token.isCancelled) {
      token.cancel('Paused or cancelled by user');
    }
  }

  void cancelAll() {
    for (final token in _cancelTokens.values) {
      if (!token.isCancelled) {
        token.cancel('Cancelled all');
      }
    }
    _cancelTokens.clear();
  }
}
