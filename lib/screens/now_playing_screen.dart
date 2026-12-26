import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/download_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/media_thumbnail.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({
    super.key,
    required this.item,
    this.queue = const [],
    this.initialIndex = 0,
  });

  final DownloadItem item;
  final List<DownloadItem> queue;
  final int initialIndex;

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  late int _currentIndex;
  late DownloadItem _current;
  bool _isPlaying = true;
  bool _shuffle = false;
  bool _repeat = false;
  double _speed = 1.0;
  double _positionSeconds = 45;
  Timer? _playTimer;

  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _current = widget.item;
    _positionSeconds =
        _current.durationSeconds > 45 ? 45.0 : _current.durationSeconds * 0.25;
    _startPlaybackTimer();
  }

  void _startPlaybackTimer() {
    _playTimer?.cancel();
    _playTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!_isPlaying || !mounted) return;
      setState(() {
        _positionSeconds += 0.5 * _speed;
        if (_positionSeconds >= _current.durationSeconds) {
          if (_repeat) {
            _positionSeconds = 0;
          } else {
            _positionSeconds = _current.durationSeconds.toDouble();
            _isPlaying = false;
          }
        }
      });
    });
  }

  void _skip(int delta) {
    if (widget.queue.isEmpty) return;
    setState(() {
      _currentIndex =
          (_currentIndex + delta + widget.queue.length) % widget.queue.length;
      _current = widget.queue[_currentIndex];
      _positionSeconds = 0;
      _isPlaying = true;
    });
  }

  String _formatTime(double totalSecs) {
    final s = totalSecs.round().clamp(0, 35999);
    final m = s ~/ 60;
    final rem = s % 60;
    return '${m.toString().padLeft(2, '0')}:${rem.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _playTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = _current.durationSeconds.toDouble().clamp(1.0, 36000.0);

    return Scaffold(
      body: Container(
        decoration: context.scaffoldGradient,
        child: SafeArea(
          child: Column(
            children: [
              // App bar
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
                        'Now Playing',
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
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Searching for nearby cast devices...'),
                          ),
                        );
                      },
                      icon: Icon(Icons.cast_rounded, color: context.textPrimary),
                      tooltip: 'Cast',
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Large Video Preview Stage
                      GestureDetector(
                        onTap: () => setState(() => _isPlaying = !_isPlaying),
                        child: AspectRatio(
                          aspectRatio: 16 / 13,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              MediaThumbnail(
                                mediaType: _current.mediaType,
                                thumbnailAsset: _current.thumbnailAsset,
                                thumbnailUrl: _current.thumbnailUrl,
                                width: double.infinity,
                                height: double.infinity,
                                borderRadius: 20,
                              ),
                              // Subtle dark scrim
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.12),
                                      Colors.black.withValues(alpha: 0.36),
                                    ],
                                  ),
                                ),
                              ),
                              // Fullscreen toggle icon top-right
                              Positioned(
                                top: 10,
                                right: 10,
                                child: IconButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Fullscreen preview active on device player.',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.open_in_full_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              // Center play/pause badge
                              Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.52),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.55),
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    _isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Progress Slider + timestamps
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.primaryBright,
                          inactiveTrackColor: context.isDark
                              ? const Color(0xFF1F3860)
                              : const Color(0xFFD2DEEF),
                          thumbColor: AppColors.primaryBright,
                          trackHeight: 5,
                          overlayColor:
                              AppColors.primaryBright.withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: _positionSeconds.clamp(0.0, duration),
                          max: duration,
                          onChanged: (v) =>
                              setState(() => _positionSeconds = v),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatTime(_positionSeconds),
                              style: TextStyle(
                                color: context.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                            Text(
                              _formatTime(duration),
                              style: TextStyle(
                                color: context.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title & Channel
                      Text(
                        _current.title,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _current.channel,
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 26),

                      // Transport controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            onPressed: () =>
                                setState(() => _shuffle = !_shuffle),
                            icon: Icon(
                              Icons.shuffle_rounded,
                              color: _shuffle
                                  ? AppColors.primaryBright
                                  : context.textSecondary,
                              size: 26,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _skip(-1),
                            icon: Icon(
                              Icons.skip_previous_rounded,
                              color: context.textPrimary,
                              size: 36,
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _isPlaying = !_isPlaying),
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryButtonGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.45),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _skip(1),
                            icon: Icon(
                              Icons.skip_next_rounded,
                              color: context.textPrimary,
                              size: 36,
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _repeat = !_repeat),
                            icon: Icon(
                              Icons.repeat_rounded,
                              color: _repeat
                                  ? AppColors.primaryBright
                                  : context.textSecondary,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // Playback Speed selector card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: context.borderCol),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.speed_rounded,
                              color: context.textSecondary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Speed',
                              style: TextStyle(
                                color: context.textPrimary,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<double>(
                                value: _speed,
                                dropdownColor: context.cardBgElevated,
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: context.textSecondary,
                                ),
                                style: TextStyle(
                                  color: context.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                                items: _speeds
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text('${s}x'),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _speed = v);
                                },
                              ),
                            ),
                          ],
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
}
