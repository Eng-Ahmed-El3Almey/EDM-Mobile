class AppSettings {
  const AppSettings({
    this.downloadFolder = '/Download/El3Almey',
    this.maxConcurrentDownloads = 3,
    this.defaultVideoQuality = '1080p',
    this.defaultVideoFormat = 'MP4',
    this.defaultAudioFormat = 'MP3',
    this.showNotifications = true,
    this.darkTheme = true,
    this.wifiOnly = false,
    this.autoRetry = true,
    this.usedStorageGb = 24.6,
    this.totalStorageGb = 128.0,
  });

  final String downloadFolder;
  final int maxConcurrentDownloads;
  final String defaultVideoQuality;
  final String defaultVideoFormat;
  final String defaultAudioFormat;
  final bool showNotifications;
  final bool darkTheme;
  final bool wifiOnly;
  final bool autoRetry;
  final double usedStorageGb;
  final double totalStorageGb;

  AppSettings copyWith({
    String? downloadFolder,
    int? maxConcurrentDownloads,
    String? defaultVideoQuality,
    String? defaultVideoFormat,
    String? defaultAudioFormat,
    bool? showNotifications,
    bool? darkTheme,
    bool? wifiOnly,
    bool? autoRetry,
    double? usedStorageGb,
    double? totalStorageGb,
  }) {
    return AppSettings(
      downloadFolder: downloadFolder ?? this.downloadFolder,
      maxConcurrentDownloads:
          maxConcurrentDownloads ?? this.maxConcurrentDownloads,
      defaultVideoQuality: defaultVideoQuality ?? this.defaultVideoQuality,
      defaultVideoFormat: defaultVideoFormat ?? this.defaultVideoFormat,
      defaultAudioFormat: defaultAudioFormat ?? this.defaultAudioFormat,
      showNotifications: showNotifications ?? this.showNotifications,
      darkTheme: darkTheme ?? this.darkTheme,
      wifiOnly: wifiOnly ?? this.wifiOnly,
      autoRetry: autoRetry ?? this.autoRetry,
      usedStorageGb: usedStorageGb ?? this.usedStorageGb,
      totalStorageGb: totalStorageGb ?? this.totalStorageGb,
    );
  }

  Map<String, dynamic> toJson() => {
        'downloadFolder': downloadFolder,
        'maxConcurrentDownloads': maxConcurrentDownloads,
        'defaultVideoQuality': defaultVideoQuality,
        'defaultVideoFormat': defaultVideoFormat,
        'defaultAudioFormat': defaultAudioFormat,
        'showNotifications': showNotifications,
        'darkTheme': darkTheme,
        'wifiOnly': wifiOnly,
        'autoRetry': autoRetry,
        'usedStorageGb': usedStorageGb,
        'totalStorageGb': totalStorageGb,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        downloadFolder:
            json['downloadFolder'] as String? ?? '/Download/El3Almey',
        maxConcurrentDownloads:
            (json['maxConcurrentDownloads'] as num?)?.toInt() ?? 3,
        defaultVideoQuality: json['defaultVideoQuality'] as String? ?? '1080p',
        defaultVideoFormat: json['defaultVideoFormat'] as String? ?? 'MP4',
        defaultAudioFormat: json['defaultAudioFormat'] as String? ?? 'MP3',
        showNotifications: json['showNotifications'] as bool? ?? true,
        darkTheme: json['darkTheme'] as bool? ?? true,
        wifiOnly: json['wifiOnly'] as bool? ?? false,
        autoRetry: json['autoRetry'] as bool? ?? true,
        usedStorageGb: (json['usedStorageGb'] as num?)?.toDouble() ?? 24.6,
        totalStorageGb: (json['totalStorageGb'] as num?)?.toDouble() ?? 128.0,
      );
}
