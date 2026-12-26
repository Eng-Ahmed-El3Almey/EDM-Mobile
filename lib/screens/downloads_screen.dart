import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../providers/download_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/media_thumbnail.dart';
import 'now_playing_screen.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final items = provider.filteredDownloads(_searchController.text);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 8, 8),
            child: Row(
              children: [
                if (_searching)
                  Expanded(
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.borderCol),
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(color: context.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search downloads...',
                          hintStyle: TextStyle(color: context.textMuted),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      'Downloads',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _searching = !_searching;
                      if (!_searching) _searchController.clear();
                    });
                  },
                  icon: Icon(
                    _searching ? Icons.close_rounded : Icons.search_rounded,
                    color: context.textPrimary,
                    size: 26,
                  ),
                  tooltip: 'Search',
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: context.textPrimary),
                  color: context.cardBgElevated,
                  onSelected: (value) {
                    if (value == 'pause_all') {
                      provider.pauseAll();
                    } else if (value == 'resume_all') {
                      provider.resumeAll();
                    } else if (value == 'clear_completed') {
                      provider.clearCompleted();
                    }
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'pause_all', child: Text('Pause All')),
                    PopupMenuItem(value: 'resume_all', child: Text('Resume All')),
                    PopupMenuItem(
                      value: 'clear_completed',
                      child: Text('Clear Completed'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter Chips Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip(context, provider, DownloadFilter.all, 'All'),
                  const SizedBox(width: 8),
                  _filterChip(context, provider, DownloadFilter.active, 'Active'),
                  const SizedBox(width: 8),
                  _filterChip(
                    context,
                    provider,
                    DownloadFilter.completed,
                    'Completed',
                  ),
                  const SizedBox(width: 8),
                  _filterChip(context, provider, DownloadFilter.failed, 'Failed'),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(children: [
              Expanded(child: OutlinedButton(onPressed: provider.pauseAll, child: const Text('Pause all'))),
              const SizedBox(width: 10),
              Expanded(child: FilledButton(onPressed: provider.resumeAll, child: const Text('Resume all'))),
            ]),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          color: context.textMuted,
                          size: 54,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No downloads in this filter',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) => _DownloadCard(
                      item: items[index],
                      playlist: items,
                      index: index,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    DownloadProvider provider,
    DownloadFilter filter,
    String label,
  ) {
    final selected = provider.activeFilter == filter;
    return GestureDetector(
      onTap: () => provider.setDownloadFilter(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : context.cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.primaryBright : context.borderCol,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : context.textSecondary,
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _DownloadCard extends StatelessWidget {
  const _DownloadCard({
    required this.item,
    required this.playlist,
    required this.index,
  });

  final DownloadItem item;
  final List<DownloadItem> playlist;
  final int index;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<DownloadProvider>();

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        provider.deleteDownload(item.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${item.title}"')),
        );
      },
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NowPlayingScreen(
                  item: item,
                  queue: playlist,
                  initialIndex: index,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.borderCol),
            ),
            child: Row(
              children: [
                MediaThumbnail(
                  mediaType: item.mediaType,
                  thumbnailAsset: item.thumbnailAsset,
                  thumbnailUrl: item.thumbnailUrl,
                  width: 62,
                  height: 58,
                  borderRadius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (item.status == DownloadStatus.downloading ||
                          item.status == DownloadStatus.paused) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: item.progress,
                            minHeight: 5,
                            backgroundColor: context.isDark
                                ? const Color(0xFF1A345C)
                                : const Color(0xFFD6E3F4),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              item.status == DownloadStatus.paused
                                  ? context.textMuted
                                  : AppColors.primaryBright,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      Text(
                        item.statusSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: item.status == DownloadStatus.failed
                              ? AppColors.danger
                              : context.textSecondary,
                          fontSize: 11.8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _buildActionButton(context, provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, DownloadProvider provider) {
    switch (item.status) {
      case DownloadStatus.downloading:
        return _circleBtn(
          color: const Color(0xFF284878),
          icon: Icons.pause_rounded,
          onTap: () => provider.togglePauseResume(item.id),
        );
      case DownloadStatus.paused:
      case DownloadStatus.queued:
        return _circleBtn(
          color: AppColors.primary,
          icon: Icons.play_arrow_rounded,
          onTap: () => provider.togglePauseResume(item.id),
        );
      case DownloadStatus.completed:
        return _circleBtn(
          color: AppColors.success,
          icon: Icons.check_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NowPlayingScreen(
                  item: item,
                  queue: playlist,
                  initialIndex: index,
                ),
              ),
            );
          },
        );
      case DownloadStatus.failed:
        return _circleBtn(
          color: AppColors.danger,
          icon: Icons.refresh_rounded,
          onTap: () => provider.togglePauseResume(item.id),
        );
    }
  }

  Widget _circleBtn({
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
