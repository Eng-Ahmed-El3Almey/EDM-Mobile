import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../providers/download_provider.dart';
import '../services/metadata_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/quick_download_art.dart';
import 'playlists_screen.dart';

class QuickDownloadScreen extends StatefulWidget {
  const QuickDownloadScreen({super.key});

  @override
  State<QuickDownloadScreen> createState() => _QuickDownloadScreenState();
}

class _QuickDownloadScreenState extends State<QuickDownloadScreen> {
  final TextEditingController _urlController = TextEditingController();
  MediaType _mediaType = MediaType.video;
  late String _format;
  late String _quality;
  bool _advancedExpanded = false;
  bool _subtitlesEnabled = false;
  bool _embedThumbnail = true;
  bool _isSubmitting = false;
  ResolvedMediaInfo? _resolvedInfo;

  static const _videoFormats = ['MP4', 'MKV', 'WEBM'];
  static const _audioFormats = ['MP3', 'M4A', 'AAC', 'FLAC'];
  static const _videoQualities = [
    '2160p (4K)',
    '1080p (Full HD)',
    '720p (HD)',
    '480p (SD)',
    '360p',
  ];
  static const _audioQualities = ['320 kbps', '256 kbps', '192 kbps', '128 kbps'];

  @override
  void initState() {
    super.initState();
    final settings = context.read<DownloadProvider>().settings;
    _format = _videoFormats.contains(settings.defaultVideoFormat)
        ? settings.defaultVideoFormat
        : 'MP4';
    _quality = _videoQualities.firstWhere(
      (q) => q.startsWith(settings.defaultVideoQuality),
      orElse: () => '1080p (Full HD)',
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _switchMediaType(MediaType next) {
    if (_mediaType == next) return;
    setState(() {
      _mediaType = next;
      if (next == MediaType.video) {
        _format = _videoFormats.first;
        _quality = '1080p (Full HD)';
      } else {
        _format = _audioFormats.first;
        _quality = '320 kbps';
      }
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clipboard is empty.')),
      );
      return;
    }
    setState(() => _urlController.text = text);
  }

  Future<void> _getVideoInfo() async {
    final raw = _urlController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paste a video or playlist link first.')));
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final info = await context.read<DownloadProvider>().metadataService.resolve(raw);
      if (!mounted) return;
      setState(() => _resolvedInfo = info);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not retrieve video details. Check the link and try again.')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _startDownload() async {
    final raw = _urlController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste a video or media URL first.')),
      );
      return;
    }

    final provider = context.read<DownloadProvider>();
    final kind = provider.metadataService.classifyUrl(raw);
    if (kind == UrlKind.unknown) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid http/https URL.')),
      );
      return;
    }

    if (kind == UrlKind.youtubePlaylist) {
      await provider.addPlaylistFromUrl(raw);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playlist detected! Opening selector.')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const PlaylistsScreen()),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final item = await provider.addDownloadFromUrl(
        url: raw,
        mediaType: _mediaType,
        format: _format,
        quality: _quality.split(' ').first,
        subtitlesEnabled: _subtitlesEnabled,
      );
      if (!mounted) return;
      provider.openDownloadsWithFilter(DownloadFilter.active);
      Navigator.pop(context);

      final notice = kind == UrlKind.youtubeVideo
          ? 'Queued "${item.title}" preview (direct HTTP/HTTPS URLs stream to disk).'
          : 'Started downloading "${item.title}".';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(notice)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formats = _mediaType == MediaType.video ? _videoFormats : _audioFormats;
    final qualities =
        _mediaType == MediaType.video ? _videoQualities : _audioQualities;
    final urlKind = context
        .read<DownloadProvider>()
        .metadataService
        .classifyUrl(_urlController.text);

    return Scaffold(
      body: Container(
        decoration: context.scaffoldGradient,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back_rounded,
                          color: context.textPrimary),
                    ),
                    Expanded(
                      child: Text(
                        'Add video',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        context.read<DownloadProvider>().setTab(0);
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.home_rounded, color: context.textPrimary),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: Column(
                    children: [
                      // URL Input Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: context.inputBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: context.borderCol),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.link_rounded, color: context.textSecondary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _urlController,
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(
                                  color: context.textPrimary,
                                  fontSize: 14.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Paste a video or playlist link',
                                  hintStyle:
                                      TextStyle(color: context.textMuted),
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.url,
                              ),
                            ),
                            IconButton(
                              onPressed: _pasteFromClipboard,
                              tooltip: 'Paste URL',
                              icon: Icon(
                                Icons.content_paste_rounded,
                                color: context.textSecondary,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          onPressed: _isSubmitting ? null : _getVideoInfo,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                          ),
                          child: Text(_isSubmitting ? 'Getting video...' : 'Get video', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                      if (_resolvedInfo != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: context.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: context.borderCol)),
                          child: Row(children: [
                            const Icon(Icons.check_circle_rounded, color: AppColors.primaryBright),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(_resolvedInfo!.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w700)),
                              Text(_resolvedInfo!.channel, style: TextStyle(color: context.textSecondary, fontSize: 12)),
                            ])),
                          ]),
                        ),
                      ],
                      const SizedBox(height: 8),

                      // Friendly info badge when a YouTube link is pasted
                      if (urlKind == UrlKind.youtubeVideo ||
                          urlKind == UrlKind.youtubePlaylist) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primaryBright.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.primaryBright,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  urlKind == UrlKind.youtubePlaylist
                                      ? 'YouTube playlist detected — tapping Start will open the playlist selector.'
                                      : 'Public metadata fetched via YouTube oEmbed. Use direct media URLs for file streaming.',
                                  style: TextStyle(
                                    color: context.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Segmented Video / Audio Toggle
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: context.inputBg,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: context.borderCol),
                        ),
                        child: Row(
                          children: [
                            _segmentTab(
                              label: 'Video',
                              icon: Icons.download_rounded,
                              selected: _mediaType == MediaType.video,
                              onTap: () => _switchMediaType(MediaType.video),
                            ),
                            _segmentTab(
                              label: 'Audio',
                              icon: Icons.music_note_rounded,
                              selected: _mediaType == MediaType.audio,
                              onTap: () => _switchMediaType(MediaType.audio),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Format dropdown card
                      _dropdownCard(
                        icon: Icons.videocam_rounded,
                        label: 'Format',
                        value: _format,
                        items: formats,
                        onChanged: (v) {
                          if (v != null) setState(() => _format = v);
                        },
                      ),
                      const SizedBox(height: 12),

                      // Quality dropdown card
                      _dropdownCard(
                        icon: Icons.star_rounded,
                        label: 'Quality',
                        value: _quality,
                        items: qualities,
                        onChanged: (v) {
                          if (v != null) setState(() => _quality = v);
                        },
                      ),
                      const SizedBox(height: 12),

                      // Expandable Advanced Options card
                      Material(
                        color: context.cardBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: context.borderCol),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => setState(
                                () => _advancedExpanded = !_advancedExpanded,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 15,
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.settings_rounded,
                                        color: context.textSecondary, size: 22),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Advanced Options',
                                        style: TextStyle(
                                          color: context.textPrimary,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      _advancedExpanded
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: context.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_advancedExpanded) ...[
                              Divider(color: context.borderCol, height: 1),
                              SwitchListTile(
                                value: _subtitlesEnabled,
                                onChanged: (v) =>
                                    setState(() => _subtitlesEnabled = v),
                                title: Text(
                                  'Include Subtitles',
                                  style: TextStyle(
                                    color: context.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                                dense: true,
                              ),
                              SwitchListTile(
                                value: _embedThumbnail,
                                onChanged: (v) =>
                                    setState(() => _embedThumbnail = v),
                                title: Text(
                                  'Embed Thumbnail Art',
                                  style: TextStyle(
                                    color: context.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                                dense: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Start Download button
                      GradientButton(
                        label: _isSubmitting ? 'Resolving...' : 'Download now',
                        icon: _isSubmitting
                            ? Icons.hourglass_top_rounded
                            : Icons.play_arrow_rounded,
                        height: 48,
                        borderRadius: 14,
                        enabled: !_isSubmitting,
                        onPressed: _startDownload,
                      ),
                      const SizedBox(height: 26),

                      // Clapperboard & cloud download artwork
                      const QuickDownloadArt(size: 156),
                      const SizedBox(height: 12),
                      Text(
                        'Paste a link and start downloading\ninstantly',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segmentTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? Colors.white : context.textSecondary,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : context.textSecondary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdownCard({
    required IconData icon,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderCol),
      ),
      child: Row(
        children: [
          Icon(icon, color: context.textSecondary, size: 22),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: items.contains(value) ? value : items.first,
                dropdownColor: context.cardBgElevated,
                alignment: Alignment.centerRight,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: context.textSecondary,
                ),
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
                items: items
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        alignment: Alignment.centerRight,
                        child: Text(
                          item,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
